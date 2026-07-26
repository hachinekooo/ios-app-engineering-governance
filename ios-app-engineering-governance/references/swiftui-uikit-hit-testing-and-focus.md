# SwiftUI/UIKit 命中测试与焦点治理

用于 SwiftUI 与 UIKit 混合层级中的点击穿透、透明覆盖层、`UIViewRepresentable`、Responder Chain、文本输入焦点、键盘和跨 iOS 版本事件差异。目标是验证用户实际点击到谁，而不是只验证某个内部 View 的配置。

## 目录

- 触发时机
- 先建立正确事件模型
- 设计规则
- 文本输入与键盘
- 跨系统兼容
- Modal、ScrollView 与系统手势
- 诊断顺序
- 回归测试契约
- 明确不接受
- Apple 官方依据

## 触发时机

- 透明 overlay、手势安装层、选中层或装饰层覆盖可点击内容。
- `UIViewRepresentable` 上层或下层包含 `UITextView`、`UITextField`、按钮、ScrollView 或 UIKit 控件。
- 点击在某个 iOS 版本有效、另一个版本失效。
- `becomeFirstResponder()` 失败、键盘不出现或焦点被手势立即取消。
- 为修复手势命中而修改 `.allowsHitTesting`、`.contentShape`、`isUserInteractionEnabled`、`point(inside:)` 或 `hitTest`.

## 先建立正确事件模型

- UIKit 使用 `hitTest(_:with:)` 在 View 层级中寻找包含触摸的最深 View。
- Gesture recognizer 会在所属 View 接收触摸前观察事件，并可能延迟或取消 View 的触摸处理。
- Responder Chain 负责未处理事件继续向上转发；文本输入还依赖 first responder 状态。
- SwiftUI modifier、SwiftUI 生成的 platform wrapper 和内部 UIKit View 是不同边界。只关闭内部 `UIView.isUserInteractionEnabled`，不能推导外层 SwiftUI 表示一定退出命中链。
- 不依赖 `PlatformViewHost` 等私有类型名称、层级或版本实现；只依赖公开语义和可观察的命中结果。

## 设计规则

- 每个全屏或全画布 overlay 必须声明自身角色：
  - interactive surface：负责点击或拖动；
  - visual-only overlay：只展示，必须穿透；
  - gesture installer/anchor：只安装或定位 recognizer，本身不命中；
  - control overlay：只有明确控件槽位命中，其余区域穿透。
- 对 visual-only SwiftUI 层，在该可复用组件边界封装 `.allowsHitTesting(false)`；不要要求每个调用方记住补 modifier。
- 对 UIKit 安装 View 同时收窄 `isUserInteractionEnabled`、`point(inside:)` 或自定义 `hitTest`，形成 SwiftUI 与 UIKit 两层防护。
- recognizer 可以安装到共同祖先或 window 并用 source frame 限域；安装锚点不需要成为 hit-test target。
- `.contentShape` 只定义 SwiftUI 交互形状，不是解决任意 UIKit wrapper 穿透问题的通用开关。
- 不要用高层透明 `onTapGesture` 同时承担空白取消、手势代理和键盘聚焦；把这些 intent 交给拥有明确命中规则的容器协调。

## 文本输入与键盘

- 用户点击可编辑文本控件后，预期链路是：

```text
window hit-test
  -> UITextView / UITextField
  -> become first responder
  -> key window presents input view
```

- `becomeFirstResponder()` 返回值、`isFirstResponder` 和键盘展示是不同验证层级，不能只检查 binding 或 focus state。
- 文本控件必须位于 active view hierarchy，且软件键盘依赖所属 `UIWindowScene` 的 key window。
- 选中图片或贴纸时主动收起键盘属于画布容器 intent；不能通过永久覆盖文本输入面实现。
- 取消选中后，底层文本区域应重新参与命中，不要求重建页面或切换模式才能恢复。
- SwiftUI `FocusState` 与 UIKit first responder 桥接时，明确唯一 source of truth，防止状态更新反复抢焦点。

## 跨系统兼容

- 相同源码在不同 iOS/SwiftUI runtime 中可能生成不同 platform hierarchy；不要把最新系统 smoke 当作低版本证据。
- 修复应放进 compatibility component、representable wrapper 或统一交互组件，不在各业务调用点散写版本判断。
- 优先依赖语义修复，例如让非交互组件整体退出命中链；只有公开 API 行为确实不同且无法统一时才使用 `#available` 分支。
- 变更任何全屏 overlay、ZStack 顺序、gesture bridge 或 representable 后，把点击、滚动、控件和文本焦点视为 release-critical regression surface。

## Modal、ScrollView 与系统手势

- Sheet interactive dismissal、ScrollView pan、系统边缘返回和画布 pan 会进入同一事件竞争，需要明确 owner 和 failure policy。
- 禁用下拉关闭时提供稳定的完成/取消操作，避免形成无法退出的 modal。
- 控件内手势默认不应被画布 recognizer 抢占；通过 delegate 检查 touch view/control ancestry，而不是维护脆弱的坐标白名单。
- 同类 sheet 和配置工作流应共享 dismiss policy，降低用户心智差异。

## 诊断顺序

1. 在目标系统打印或检查实际 View/window 层级，不先假设 SwiftUI body 等于 UIKit hierarchy。
2. 从 key window 对目标坐标执行 `hitTest`，确认真实命中 View。
3. 检查覆盖层的 SwiftUI hit-testing modifier 与内部 UIKit 交互属性。
4. 检查 window/ancestor 上所有 recognizer、delegate、`cancelsTouchesInView`、`delaysTouchesBegan/Ended` 和 simultaneous/failure policy。
5. 检查文本控件是否在 active key window、是否可编辑/可选择、能否成为 first responder。
6. 检查状态更新是否在触摸后立即清焦点或重建输入控件。
7. 在最低和最新可用支持系统复现同一路径。

## 回归测试契约

对 release-critical 点击或键盘问题，优先建立真实 integration test：

- 使用目标 SwiftUI 层级创建 `UIHostingController`。
- 把 fixture 挂到测试 App 当前 `UIWindowScene` 的 key window；不要只使用未激活的临时 window。
- 下层使用真实 `UIButton`、`UITextView` 或对应 UIKit 控件，不用颜色块代替。
- 调用 `window.hitTest(point, with: nil)`，断言结果就是预期控件或其明确允许的内部子 View。
- 对文本输入继续断言：
  - `becomeFirstResponder()` 返回 `true`；
  - `isFirstResponder == true`；
  - 测试结束后 resign 并移除 fixture，避免污染其他测试。
- 同时保留 architecture test 锁定可复用组件边界，但不要只靠搜索 `.allowsHitTesting(false)` 的源码字符串证明行为。
- 在最低与最新可用支持 runtime 执行同一 focused suite；记录 scheme、device、runtime 和结果。
- 如果项目已有 UI test target，再补一次用户级 tap → 输入验证；没有 UI test target 时，不为了单个 bug 引入脆弱的大型 UI 测试基础设施。

## 明确不接受

- 只关闭内部 UIKit View，却未验证 SwiftUI 表示层的真实命中。
- 在每个调用点手工补 `.allowsHitTesting(false)`。
- 依赖私有 wrapper 类名或固定 subview 层级实施修复。
- 用 source inspection test 代替真实 `UIWindow.hitTest`。
- 在非 key window 上声称已验证软件键盘行为。
- 只跑最新系统就宣布跨版本点击问题解决。
- 为恢复正文点击而破坏画布 recognizer 的共同祖先范围。

## Apple 官方依据

- [Using responders and the responder chain to handle events](https://developer.apple.com/documentation/uikit/using-responders-and-the-responder-chain-to-handle-events)
- [UIViewRepresentable](https://developer.apple.com/documentation/swiftui/uiviewrepresentable)
- [becomeFirstResponder()](https://developer.apple.com/documentation/uikit/uiresponder/becomefirstresponder())
- [UITextView](https://developer.apple.com/documentation/uikit/uitextview)
