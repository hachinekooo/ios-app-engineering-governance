# Release-Critical 交互测试工程

用于建设或评审 iOS 测试体系、TDD、Test Plan、XCUITest，以及点击、焦点、键盘、手势、
sheet 和跨系统事件传递的发布关键回归。

## 触发时机

- 曾出现“按钮点不动、正文无法聚焦、键盘打不开、手势被父容器抢走”等事故。
- 修改 SwiftUI/UIKit bridge、hit-testing、Responder Chain、gesture recognizer 或 sheet。
- 修改 `onAppear` / `onDisappear`、scenePhase、route/session owner、前后台恢复或异步资源 readiness。
- 建设测试目录、Tag、Test Plan、CI/release matrix 或项目 `AGENTS.md` 测试规则。
- 用户要求采用 TDD、补生产级回归或建立发布前必跑交互集。

## 先确定测试要证明什么

不要先选框架，先写出 product contract（产品契约）：

- 用户发出什么事件：tap、long press、drag、pinch、rotation、type、dismiss？
- 事件必须到达哪个 production component（生产组件）？
- 哪些 overlay、recognizer、sheet 或系统版本可能截断事件？
- 成功结果是状态变化、first responder、键盘输入、持久化，还是连续帧响应？
- 哪个 production owner 应该存活，经过 temporarily hidden、root remount 或异步迟到后何时才算稳定？
- 对单选画布，oracle 必须同时说明“完整 selected ID 集合”和“实际 transform target”；只读取第一个
  selected 元素会把多选错误伪装成正确结果。

调用 `becomeFirstResponder()` 只能证明 API 可用，不能证明用户 tap 能到达输入组件；
直接调用 recognizer callback 也不能证明系统手势仲裁正常。

## 测试分层

按最小失败层级选择，不把所有风险塞进脆弱的 UI test：

1. Unit/behavior：规则、状态机、边界和错误映射。
2. Contract：schema、序列化、协议、identity 和 adapter。
3. Integration journey：真实数据库、文件、workspace、reader/writer 等多个生产边界。
4. Interaction integration：hosting 真实 SwiftUI/UIKit 组件，断言 hit-test target、
   recognizer delegate、`cancelsTouchesInView`、共同祖先和 responder 状态。
5. UI smoke：XCUITest 从 App 进程外发送 tap/type/swipe，证明系统事件到生产组件的完整链路。
6. Manual/device：真机判断手感、GPU、60/120Hz、输入法、触觉、声音和动画视觉。

相邻层应互补。Architecture/source guard 可以防止旧接线回归，但不能冒充行为或 UI 证明。

## Risk-Based TDD

适合先 Red → Green → Refactor：

- 新的持久化、并发、容量、迁移和版本兼容规则；
- 每个已确认的线上/真机缺陷；
- release-critical 的点击、焦点、手势和生命周期边界。

纯颜色、间距、动画曲线可使用 preview、snapshot、视觉检查和真机，不机械要求单元 TDD。
修复前先让最低可行真实性层稳定复现红灯；修复后还要移除测试专用旁路、更新触发矩阵，
并在最低支持与最新可用支持系统上复跑。

## XCUITest 场景设计

- 通过 stable accessibility identifier 查询；不要依赖本地化文案或绝对坐标。
- 使用 `waitForExistence`/predicate 等条件等待；不要固定 `sleep`。
- 每个测试独立启动 App，不依赖执行顺序、真实账号、网络或用户数据。
- deterministic scenario（确定性场景）可以绕开首启、账号和远程状态，但只能装配真实生产组件，
  不能复制被测 hit-testing、焦点、手势或业务实现。
- 向明确的目标 element 发送 gesture；不要用 app-level swipe/tap 模糊证明某个 ScrollView 或 surface。
- 测试场景和启动参数必须被 Debug/test compilation gate 隔离；错误参数不能激活 Release 行为。
- 点击聚焦用 `tap()` + `typeText()` 证明。断言产品承诺，不要把系统合法的光标落点、
  键盘动画时长或设备坐标误写成契约。

完整业务 journey 与最小 UI smoke 职责不同：前者验证业务闭环，后者稳定锁定系统事件边界。

## Lifecycle、异步资源与测试 Oracle

生命周期回归不能只直接调用状态对象，也不能只检查切回 App 的第一帧。至少组合以下证明：

- unit：start/resume/finish、幂等、generation 和 merge policy；
- integration：真实 route/session owner 装配 production root，覆盖 root/subtree remount；
- XCUITest：真实 presentation、Home/activate、tap/swipe 和显式退出/重开 journey；
- observation window：返回后继续等待条件或采样稳定状态，捕获迟到 cleanup、旧 Task 发布和资源闪变。

同一 session 应断言：只 start 一次、临时不可见不 finish、会话状态保持；显式 route 移除只 finish
一次；新 route 得到新 session。具体所有权规则见 `swiftui-presentation-session-lifecycle.md`。

test oracle（测试判定依据）要尽量靠近用户最终看到或实际消费的结果：

- `resourceState == prepared` 不能证明 renderer 真正挂载了 prepared image/layer；应观察实际 renderer
  branch、可控 surface marker、像素结果或 production render policy。
- preparation service 的 read count 不能证明 live parent/child 没有二次回源；计数范围要覆盖完整 opening、
  live mount、remount 和相关导出路径。
- 调用 `app.swipeUp()` 不能证明目标 ScrollView 可滚；手势应发给稳定 ID 定位的目标 element。
- “没有崩”不足以证明集合写入正确；还要断言 identity、内容和相邻元素没有污染。

Debug harness 必须按单一场景 opt-in，只装配 production component/owner，不复制被测规则；透明按钮、
overlay、环境变量或诊断 marker 不能影响其他测试的 hit-testing、布局、资源选择或截图。
若 scenario 需要暴露诊断状态，marker 必须来自 production consumer 的真实结果，并能观察集合基数或
目标 identity，不能仅输出 `first(where:)` 一类会掩盖非法状态的派生值。

## Test Plan、Suite 与 Tag

- Suite 表达源码结构和 ownership。
- Tag 表达跨目录的稳定语义，例如 `releaseCritical`、`interaction`、`integration`。
- Test Plan 表达运行配置、target、环境、诊断和发布阶段；不复制测试实现。
- 项目文档维护“改动范围 → 必跑 suite”触发矩阵；同时命中多行时取并集。
- UI target 与 unit/integration target 可以进入同一共享 Test Plan，但开发中仍应支持
  `-only-testing` 的 focused feedback。

## 跨系统与性能

- release-critical 交互至少覆盖最低支持 iOS 与最新可用支持 iOS；只在最新系统通过不算完成。
- 跨版本差异集中到 compatibility adapter，不在每个 View 散写例外。
- 离散操作测输入到可见反馈的延迟。连续手势与转场观察全过程的帧耗时、卡顿和主线程占用，覆盖中途打断与恢复。单张截图或控件存在无法证明动画流畅。
- 使用 XCTest metrics、signpost、Instruments 定位可量化性能；最终手感必须由目标真机确认。
- 模拟器基础设施异常、批量 `0.000s` 失败或 clone launch denial 不能直接归类为代码失败；
  应检查 `.xcresult` 并在稳定 destination 上复跑。

## 项目治理落点

项目自身（不是通用 skill）应维护：

- 最低系统、主/测试/UI target、共享 scheme/Test Plan；
- release-critical 定义、Tag 和触发矩阵；
- XCUITest 查询与 deterministic scenario 规则；
- iOS 最低/最新运行命令、Release build 和手工 smoke 清单；
- AI 在根 `AGENTS.md` 中如何路由到详细测试文档。

通用 skill 不记录具体项目名、内部 target、私有路径、事故日志或机器 UUID。

## 最小验证

- Test Plan 能被 Xcode 和 `xcodebuild` 解析。
- 目标 unit/interaction suite 在最低与最新系统通过。
- UI smoke 在两个系统都真实执行，不是 `0 tests`。
- lifecycle journey 在返回后经过稳定观察窗口，且显式退出/重开契约也被验证。
- renderer/resource 测试观察实际消费路径，并覆盖 remount 后的 read/decode 次数。
- Release build 成功，Debug 测试场景无法进入 Release 行为。
- 检查 `.xcresult`、新增 warning、工作区 diff 和测试资源隔离。

## 明确不接受

- 只测 fresh install 或只测最新 iOS。
- 用 source-text assertion 代替真实点击/焦点/持久化行为。
- 用直接 responder 调用宣称用户点击链路已验证。
- XCUITest 依赖中文/英文文案、绝对坐标、固定 `sleep`、真实账号或测试顺序。
- 为通过测试复制一套生产交互逻辑，或让 Debug harness 泄漏到 Release。
- 只测试 isolated state object，却宣称 production route owner 接线正确。
- 用只显示第一个匹配元素的 fixture marker 断言单选或 transform 正确。
- 用上游 enum/diagnostic value 代替实际 renderer、目标 ScrollView 或最终用户结果。
- Debug fixture 默认注入透明可命中 overlay 或环境 override，污染其他正常 journey。
- 仅凭模拟器动画观感宣称 60/120Hz 真机手感稳定。

## 官方依据

- [Apple Testing](https://developer.apple.com/documentation/xcode/testing)
- [Organizing tests with test plans](https://developer.apple.com/documentation/xcode/organizing-tests-to-improve-feedback)
- [UI automation](https://developer.apple.com/documentation/xcuiautomation)
- [Improving app responsiveness](https://developer.apple.com/documentation/xcode/improving-app-responsiveness)
- [XCTest performance tests](https://developer.apple.com/documentation/xctest/performance-tests)
