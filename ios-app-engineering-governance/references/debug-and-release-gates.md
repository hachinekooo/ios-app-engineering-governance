# Debug 工具与 Release Gate

用于项目存在 Debug 菜单、模拟支付、测试数据生成器、内部诊断页、payload inspector、verbose logs、mock service、全解锁开发状态时。

## 触发时机

- 改动涉及 Debug 目录、开发者菜单、mock provider、测试账号、模拟权益、payload 复制、内部日志、诊断导出。
- 发布前检查发现 Debug-only 代码路径、测试数据或本地便利状态。

## 检查内容

- Debug 工具是否只在 Debug build、内部账号、开发者开关或明确 feature flag 下可见。
- Release/TestFlight 是否会编译、展示或触发 Debug UI。
- 本地便利状态是否被误用：默认全解锁、mock purchase、测试信件生成、测试账号、模拟网络。
- Debug 日志是否可能进入 TestFlight、crash report、support export 或 analytics。
- Debug payload inspector 是否会展示 transaction、token、share URL、用户内容或内部 endpoint。
- 测试数据生成器是否会写入真实账号、真实云服务或 production analytics。
- UI automation fixture 是否按具体 scenario opt-in，并复用 production component/owner，而不是复制规则。
- 透明 overlay、隐藏 Button、environment override 或诊断 marker 是否会污染其他正常测试的
  hit-testing、布局、截图、资源选择或状态。

## 常见风险

- Debug 菜单被 release build 编译进去，只是入口隐藏。
- 开发环境默认全解锁，导致付费墙和 restore 没有真实验证。
- payload inspector 支持复制敏感 StoreKit 或 token 内容。
- mock provider 通过 UserDefaults 开关进入 TestFlight。
- 测试数据写进 production backend 或 analytics queue。
- 为某个 lifecycle/UI test 全局挂载透明可命中控件，导致其他 Debug journey 不再代表生产交互。
- fixture 暴露上游诊断 enum，测试据此假绿，但真实 renderer/route 根本没有消费该状态。

## 推荐修复

- 优先使用编译期 gate：`#if DEBUG`、debug-only target、debug-only scheme。
- 必须运行期 gate 时，要求多条件：内部账号、远程开关、环境限制、不可从用户 UI 打开。
- Debug 默认便利状态要在 docs 里写清楚：真代码/假环境/mock/本地全解锁分别是什么。
- 每个 automation scenario 显式 opt-in 所需控制；普通场景不创建无关 overlay 或环境 override。
- fixture 只负责提供 deterministic input 和 host，production component、session owner、gesture 和
  render policy 必须复用正式实现；需要观测时把 DEBUG marker 挂到真实消费分支。
- Release 前搜索 Debug 入口、mock provider、payload debug view、测试生成器、verbose log。

## 最小验证

- 构建 release-like 包，确认 Debug UI 不可见、不可路由、不可被 deep link 打开。
- 运行一个需要 fixture 的目标场景和一个普通 production journey，确认前者可观测、后者未被 fixture
  改变 hit-testing/layout；再检查 Release 不包含 marker、launch override 或 automation route。
- 搜索 release target 中是否引用 Debug-only 类型或资源。
- 手动验证付费、登录、analytics、API 不依赖 Debug 便利状态。

## 明确不接受

- “入口隐藏了”就认为 Debug 工具安全。
- 用 Debug 全解锁证明 IAP/权益链路已验证。
- TestFlight 包允许普通用户打开 mock purchase 或 payload inspector。
- 为测试复制 production 生命周期/渲染规则，或用默认启用的透明控件污染其他场景。
