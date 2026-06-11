# Swift 并发与生命周期陷阱

用于改动 async/await、Task、Timer、MainActor、ServiceContainer、音频会话、文件/数据库异步读写、长生命周期服务时。

## 触发时机

- 新增 `Task {}`、`Timer.scheduledTimer`、`withCheckedContinuation`、锁、信号量、后台队列。
- View/ViewModel/Service 生命周期变化，或 release 前发现卡顿、死锁、内存泄漏、测试偶发失败。
- 代码在静态初始化、View init、全局变量里解析服务或启动异步任务。

## 检查内容

- async 上下文中不能直接阻塞线程；避免 `NSLock.lock()`、`Semaphore.wait()` 卡住协程。
- UI 更新必须在主线程或 `@MainActor` 边界内。
- `Task` 是否需要保存引用并在 `onDisappear`、deinit、stop、destroy 中取消。
- `Timer` 是否在主线程创建、是否 invalidate、是否避免 retain cycle。
- `withCheckedContinuation` 是否保证只 resume 一次，错误路径是否覆盖。
- 服务依赖是否通过 init 注入或延迟解析；避免静态初始化时访问未注册容器。
- 音频、数据库、文件、analytics provider 这类共享资源是否重复创建或反复配置。

## 常见风险

- View 出现后创建长任务，离开页面不取消。
- async 方法结束后不在主线程，却创建 Timer 或更新 UI。
- 静态属性解析依赖，测试环境还没注册就崩溃。
- 每次播放/请求都重复配置全局 session 或 provider。
- continuation 某个错误分支没有 resume，导致永久挂起。

## 推荐修复

- ViewModel 级状态和任务生命周期集中管理，View 只触发 intent。
- 长任务保存 `Task` 引用，生命周期结束时取消。
- 阻塞同步 API 用后台队列桥接到 async，并明确线程安全边界。
- 共享服务通过 DI 或 lazy 方式注入，避免静态初始化副作用。

## 最小验证

- 手动触发页面进入/退出、快速重复点击、取消、错误路径。
- 对长任务、Timer、continuation、共享服务初始化补 focused tests。
- release 前检查日志没有重复初始化、后台任务泄露或 UI thread warning。

## 明确不接受

- 在 async 上下文里阻塞等待。
- 长生命周期 `Task` 没有取消路径。
- 静态初始化中解析测试环境可能未注册的服务。
- 用“偶发不复现”跳过并发和生命周期问题。
