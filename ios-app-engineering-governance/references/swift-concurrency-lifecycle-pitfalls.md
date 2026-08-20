# Swift 并发任务与资源生命周期陷阱

用于改动 async/await、Task、Timer、MainActor、ServiceContainer、音频会话、文件/数据库异步读写、长生命周期服务时。

本 reference 负责 concurrency mechanics（并发执行机制）和资源取消。SwiftUI 页面、Sheet、
前后台、route host 或 root identity 的业务会话 owner 由
`swiftui-presentation-session-lifecycle.md` 负责；必须先确定 owner，再把 Task 和资源绑定给它。

## 触发时机

- 新增 `Task {}`、`Timer.scheduledTimer`、`withCheckedContinuation`、锁、信号量、后台队列。
- ViewModel/Service/session 生命周期变化，或 release 前发现卡顿、死锁、内存泄漏、测试偶发失败。
- 代码在静态初始化、View init、全局变量里解析服务或启动异步任务。
- 旧请求迟到覆盖新状态、取消后仍发布、前后台后重复读取或重复初始化资源。

## 检查内容

- async 上下文中不能直接阻塞线程；避免 `NSLock.lock()`、`Semaphore.wait()` 卡住协程。
- UI 更新必须在主线程或 `@MainActor` 边界内。
- 每个 `Task` 的 owner 和终止信号是否明确；View-scoped、route-scoped、service-scoped 不得混用。
- 取消是否发生在真实 owner 的 `finish` / stop / destroy，而不是未经证明的叶子 `onDisappear`。
- `Task.detached` 是否显式转发取消，并在返回后再次检查 cancellation。
- 会跨请求返回的工作是否带 generation/session token，发布前是否确认仍属于当前 owner。
- 多项 readiness 是否先在局部完成，再以单一快照原子发布，避免 UI 观察到半完成状态。
- `Timer` 是否在主线程创建、是否 invalidate、是否避免 retain cycle。
- `withCheckedContinuation` 是否保证只 resume 一次，错误路径是否覆盖。
- 服务依赖是否通过 init 注入或延迟解析；避免静态初始化时访问未注册容器。
- 音频、数据库、文件、analytics provider 这类共享资源是否重复创建或反复配置。

## 常见风险

- Task 实际属于 route session，却因临时 `onDisappear` 被取消；恢复后重复加载或出现空白。
- Task 已被新请求取代，但旧结果迟到后仍覆盖当前 UI、资源或数据库状态。
- 多个相关资源逐项发布，View 在中间状态挂载并触发 fatal、闪烁或二次读取。
- async 方法结束后不在主线程，却创建 Timer 或更新 UI。
- 静态属性解析依赖，测试环境还没注册就崩溃。
- 每次播放/请求都重复配置全局 session 或 provider。
- continuation 某个错误分支没有 resume，导致永久挂起。

## 推荐修复

- 把 Task、Timer 和资源句柄放到能证明其 lifetime 的 session/ViewModel/service owner；View 只触发 intent。
- 长任务保存引用，在 owner 明确终止时取消；短暂不可见只在产品需要时 pause。
- 以 generation/token 拒绝旧任务迟到发布；取消检查要同时放在昂贵工作前后和状态提交前。
- 相关资源先形成 immutable candidate，再在 MainActor 或明确同步边界一次性发布。
- 阻塞同步 API 用后台队列桥接到 async，并明确线程安全边界。
- 共享服务通过 DI 或 lazy 方式注入，避免静态初始化副作用。

## 最小验证

- 测试 start/cancel/restart、快速替换请求、旧结果迟到、错误路径和 owner finish。
- 对 detached task 验证父任务取消能传递，并且取消后没有状态发布。
- 对原子 readiness 验证观察者不会读到跨 generation 或半完成快照。
- 涉及 SwiftUI route 时，按 `swiftui-presentation-session-lifecycle.md` 覆盖临时不可见与明确退出。
- release 前检查日志没有重复初始化、后台任务泄露或 UI thread warning。

## 明确不接受

- 在 async 上下文里阻塞等待。
- 长生命周期 `Task` 没有取消路径。
- 未确定 owner 就机械地在 `onDisappear` 取消 route/session 工作。
- 只依赖 `Task.cancel()`，但 detached/legacy 工作仍能迟到发布。
- 同一业务 readiness 的相关资源跨多次可见发布，允许消费者读到不一致组合。
- 静态初始化中解析测试环境可能未注册的服务。
- 用“偶发不复现”跳过并发和生命周期问题。
