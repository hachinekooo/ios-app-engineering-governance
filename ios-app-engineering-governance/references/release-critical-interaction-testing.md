# Release-Critical 交互测试工程

用于建设或评审 iOS 测试体系、TDD、Test Plan、XCUITest，以及点击、焦点、键盘、手势、
sheet 和跨系统事件传递的发布关键回归。

## 触发时机

- 曾出现“按钮点不动、正文无法聚焦、键盘打不开、手势被父容器抢走”等事故。
- 修改 SwiftUI/UIKit bridge、hit-testing、Responder Chain、gesture recognizer 或 sheet。
- 建设测试目录、Tag、Test Plan、CI/release matrix 或项目 `AGENTS.md` 测试规则。
- 用户要求采用 TDD、补生产级回归或建立发布前必跑交互集。

## 先确定测试要证明什么

不要先选框架，先写出 product contract（产品契约）：

- 用户发出什么事件：tap、long press、drag、pinch、rotation、type、dismiss？
- 事件必须到达哪个 production component（生产组件）？
- 哪些 overlay、recognizer、sheet 或系统版本可能截断事件？
- 成功结果是状态变化、first responder、键盘输入、持久化，还是连续帧响应？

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
- 测试场景和启动参数必须被 Debug/test compilation gate 隔离；错误参数不能激活 Release 行为。
- 点击聚焦用 `tap()` + `typeText()` 证明。断言产品承诺，不要把系统合法的光标落点、
  键盘动画时长或设备坐标误写成契约。

完整业务 journey 与最小 UI smoke 职责不同：前者验证业务闭环，后者稳定锁定系统事件边界。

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
- 离散交互关注用户输入到可见反馈的延迟；连续手势关注每帧预算、hitch（卡帧）和主线程占用。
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
- Release build 成功，Debug 测试场景无法进入 Release 行为。
- 检查 `.xcresult`、新增 warning、工作区 diff 和测试资源隔离。

## 明确不接受

- 只测 fresh install 或只测最新 iOS。
- 用 source-text assertion 代替真实点击/焦点/持久化行为。
- 用直接 responder 调用宣称用户点击链路已验证。
- XCUITest 依赖中文/英文文案、绝对坐标、固定 `sleep`、真实账号或测试顺序。
- 为通过测试复制一套生产交互逻辑，或让 Debug harness 泄漏到 Release。
- 仅凭模拟器动画观感宣称 60/120Hz 真机手感稳定。

## 官方依据

- [Apple Testing](https://developer.apple.com/documentation/xcode/testing)
- [Organizing tests with test plans](https://developer.apple.com/documentation/xcode/organizing-tests-to-improve-feedback)
- [UI automation](https://developer.apple.com/documentation/xcuiautomation)
- [Improving app responsiveness](https://developer.apple.com/documentation/xcode/improving-app-responsiveness)
- [XCTest performance tests](https://developer.apple.com/documentation/xctest/performance-tests)
