# SwiftUI Presentation / Route Session 生命周期

用于 SwiftUI 页面、Sheet、`fullScreenCover`、App 前后台切换、route host 重建，以及需要跨短暂
不可见继续存活的播放器、编辑器、导出、草稿或资源会话。目标是先确定业务会话 owner，再决定
启动、恢复、取消和清理；不要从单个 View 的可见性回调猜测业务生命周期。

## 职责边界

本 reference 只回答：

- 什么对象拥有一次 presentation / route session；
- `onAppear`、`onDisappear`、`scenePhase` 能证明什么；
- start、resume、finish 和 session-scoped state 应由谁管理；
- SwiftUI root 或 modifier identity 重建时如何保持业务会话。

Task 取消、continuation、Timer、actor 和 detached task mechanics 继续由
`swift-concurrency-lifecycle-pitfalls.md` 负责；真实 journey 和跨系统证明由
`release-critical-interaction-testing.md` 负责。

## 核心事实

`onDisappear` 只说明某个 View 暂时离开当前可见树。它可能来自：

- 自己展示的 Sheet、`fullScreenCover` 或系统分享界面；
- App / Scene 进入后台或失活；
- Navigation、Tab、overlay 或 presentation host 重新装配；
- SwiftUI root、modifier 或渲染子树 identity 重建；
- route 真正被移除；
- 更早发生、但延迟到恢复前台后才送达的回调。

因此，visibility event（可见性事件）不是 route/session termination proof（结束证明）。
`scenePhase` 和 `UIApplication` 状态只能补充当前环境事实，也不能证明某个 route 已经结束。

## 所有权模型

先把状态按生命周期分层：

| 状态 | 推荐 owner | 示例 |
| --- | --- | --- |
| 瞬时交互状态 | 当前渲染/手势子树 | 拖动距离、未完成旋转、动画帧 |
| 单次查看/编辑会话状态 | 稳定 route session owner | 当前页、每页正反面、准备完成资源、一次性提示 |
| 跨会话持久状态 | Domain / Repository / persistence | 用户内容、草稿、最终阅读记录 |

route owner 是能够明确知道“何时插入 host、何时移除 host”的最外层协调者。叶子 View 可以登记
cleanup action 或上报 visibility，但不拥有不可逆销毁权。

一次会话至少要区分：

```text
new route -> start once -> temporarily hidden/resume any times -> finish once
```

- `start`：只允许稳定 session 首次授予，不能由会重建的 `@State` / modifier 决定。
- `resume`：恢复同一 session，不重新加载持久内容，不重置 session-scoped state。
- `finish`：只由 route owner 在明确移除 host 时调用，并且必须幂等。
- `ignore`：已 finish 后迟到的 appearance/callback 不得重新启动工作。

## 架构规则

- 让 route request、coordinator 或父级 session 持有稳定 reference identity；View 只观察和发送 intent。
- 同一 route 内 root View 被重建时，必须继续使用同一个 session object；不要在 root View 自己创建
  需要跨重建存活的 `@StateObject`。
- 把完整 cleanup 集中到 session termination boundary；重复结束信号只执行一次。
- App 后台或自有 presentation 覆盖通常只做 pause/suspend，不做持久内容释放或会话 reset。
- 明确退出后创建新 session；新会话是否恢复默认 UI 由产品契约决定，不靠旧 View 是否复用。
- `deinit` 可以做内存级兜底，但不能承担保存、导航、数据库写入等业务终止语义。
- 确定 session owner 后，再让该 owner 持有 Task、Timer、资源句柄和取消动作；不要反过来用
  Task 存放位置推测 owner。
- 会跨 session 返回的异步结果要带 generation/session token，发布前再次确认 owner 仍有效。

## 高风险反模式

- 在叶子 View 的 `onDisappear` 中直接保存最终状态、清空播放器、关闭数据库或取消整个会话。
- 枚举“当前是否显示某几个 Sheet”来猜这次 disappear 是否安全清理；新 presentation 一加入就遗漏。
- 用 `scenePhase == .active` 推断 route 已被移除；迟到回调仍可能发生在 active 状态。
- 把 `hasStarted` 放进 ViewModifier 的 `@State`；modifier 重建后会再次 start。
- 把 session-scoped UI 状态放在可能重建的 renderer/root View，导致前后台返回后重置。
- 为避免重复清理只增加布尔 guard，却没有把 finish authority 提升到真实 route owner。
- 把 background/foreground 当作退出再重开，靠重载数据掩盖 session ownership 缺失。

## 与异步资源的配合

页面恢复时出现空白、闪烁或先正常后清空，通常要同时检查：

1. session 是否被误 finish 或重复 start；
2. 同一 session 的 presentation state 是否由稳定 owner 持有；
3. readiness/resource snapshot 是否被 cleanup；
4. 旧 generation 的迟到结果是否覆盖新状态；
5. View remount 是否重新读取、解码或请求资源。

route 生命周期只负责“谁能结束”。资源何时算 ready、如何形成终态 render input，由对应 renderer /
resource reference 负责；不要把二者混成一个 `isVisible` 布尔值。

## 最小测试矩阵

对 release-critical session 至少覆盖：

1. 首次进入只 start 一次。
2. 展示并关闭自有 Sheet / `fullScreenCover`，session 不 finish、不重新 start。
3. Home / activate 或 Scene inactive / active 后，session state 与已准备资源保持。
4. 在同一 route 下重建 renderer 子树和 root host，仍复用同一 session owner。
5. 暂时离开后等待异步回调和动画稳定，确认不会“先正常、稍后被清空”。
6. 显式移除 route 只 finish 一次，保存和 cleanup 只执行一次。
7. 再次打开创建新 session，并按产品契约重置会话级状态。
8. 旧 session 的迟到 Task/callback 不能发布到新 session。

unit test 负责 start/resume/finish 状态机和幂等；integration test 要挂载真实 owner 与 production root；
XCUITest 使用真实 background/foreground、presentation 和用户事件。只直接调用状态对象不能证明接线。

## 明确不接受

- 把 `onDisappear`、`scenePhase` 或 presentation 白名单当作 route 结束证明。
- 由叶子 View、renderer 或 modifier 决定不可逆业务清理。
- 同一 session 因 root identity 重建重复加载持久内容。
- App 返回前台后通过重建全新 session“恢复”，却丢失本应保留的会话状态。
- 只测切回 App 的第一帧，不观察迟到 cleanup、异步发布或资源闪变。
