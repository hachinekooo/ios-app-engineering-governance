# SwiftUI 展示与会话生命周期

## 转场与首帧

- 先区分挂载、入场完成和离场。需要避开转场的非必要工作，复用宿主的完成信号（如 UIKit 的 `viewDidAppear`），执行前复核可见性与任务有效性。不要用固定延时或 `onAppear` 猜动画结束。
- 分别判断资源就绪、首帧呈现与持续刷新。首次绘制等渲染目标可用，避免依赖只有绘制后才成立的条件。需要证明已显示时，检查实际呈现回调或画面。
- 持续刷新取决于场景活动、页面展示和实际可见范围。滚动内容优先在容器坐标系内核对裁切和遮挡。离场暂停昂贵更新，交互式转场取消后按当前状态恢复。

## 会话归属

`onDisappear`、`scenePhase` 和覆盖层状态只能反映可见性或环境。回调可能迟到，不能据此执行不可逆清理。

| 状态 | 推荐 owner | 示例 |
| --- | --- | --- |
| 瞬时交互状态 | 当前渲染/手势子树 | 拖动距离、未完成旋转、动画帧 |
| 单次查看/编辑会话状态 | 稳定 route session owner | 当前页、每页正反面、准备完成资源、一次性提示 |
| 跨会话持久状态 | Domain / Repository / persistence | 用户内容、草稿、最终阅读记录 |

route owner 是能够明确知道“何时插入 host、何时移除 host”的最外层协调者。叶子 View 可以登记
cleanup action 或上报 visibility，但不拥有不可逆销毁权。

- 进入时由协调者为每次路由创建稳定会话，只启动一次。跨 root 或 modifier 重建的状态放在其外层。
- 临时覆盖、失活或重挂载时保留会话。恢复时复用有效资源，避免重复读取、清空状态或重复启动。
- 明确移除路由后，由持有者幂等保存和清理。忽略迟到回调，重开时按产品契约初始化新会话。`deinit` 只兜底释放内存。

异步任务与资源回收见 `swift-concurrency-lifecycle-pitfalls.md`，交互验证见 `release-critical-interaction-testing.md`。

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
