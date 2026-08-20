# SwiftUI 导航性能排查

用于排查 SwiftUI `NavigationStack` push、Tab 切换、AttributeGraph、跨 iOS 版本卡死、CPU/内存持续上涨。

本 reference 只负责 navigation/AttributeGraph performance triage。若问题是 Sheet 覆盖、前后台、
`onDisappear` 清理、route start/resume/finish 或 root 重建后的会话状态，转读
`swiftui-presentation-session-lifecycle.md`。

## 判断规则

- 不要让多个重量级 Tab 页面常驻在同一个全局 `NavigationStack` + 隐藏 `ZStack` 中；push 一个二级页时，隐藏页面也可能进入 AttributeGraph 更新。
- 每个顶级 Tab 应独立持有 navigation path；路由所有权放在容器层，子 View 只发 intent。
- TabBar/selection indicator 需要稳定 identity；如果依赖 `matchedGeometryEffect`，不要把 TabBar 放进会随 `selectedTab` 重建的 `switch` 分支。
- 二级页是否隐藏 TabBar 要显式由当前 Tab path 判断，不要依赖偶然的层级遮挡。
- 大型 sheet/modal 也可能触发同类问题：即使首屏只展示一个轻量分支，根 View 的 stored fields、closure 签名和 `body` 泛型树仍可能被 AttributeGraph 扫描。
- 如果 crash/sample 指向 `swift_getTypeByMangledName`、`__swift_instantiateConcreteTypeFromMangledName`、`AG::LayoutDescriptor` 或某个大型 domain preview type，不要只改局部 UI；优先收窄根 View 的类型暴露面。
- 需要判断 `AnyView`、类型擦除、推荐行数范围或大型 View 拆分边界时，转读 `swiftui-type-erasure-and-large-view-boundaries.md`；本文件只保留 triage 流程。
- SwiftUI body、View init、row render 中不要同步读 UserDefaults、数据库、entitlement、JSON decode；改为状态变化时刷新 snapshot。
- 版本差异按项目声明的支持范围验证：至少覆盖最新目标系统和最低可用支持系统；不把最新系统表现当作全量结论。
- 先用官方文档、WWDC、Instruments/sample 证据定位；不要只靠猜测改结构。

## 修复优先级

1. 先拆导航所有权：per-tab `NavigationStack(path:)`，当前只挂载可见 Tab 内容。
2. 再保留交互 identity：把 TabBar 放到稳定父容器，避免 matched geometry 失效。
3. 再补显式状态：用当前 path 是否为空控制 TabBar root-only 展示。
4. 如果定位到大型 sheet/modal 或泛型树问题，按 `swiftui-type-erasure-and-large-view-boundaries.md` 收窄根 View 类型暴露面。
5. 最后清理热路径：把同步读取改成缓存/snapshot，并写清楚线程和生命周期边界。

## AttributeGraph / 泛型树排查

- 对旧系统发生、最新系统不发生的问题，先怀疑旧版 SwiftUI/AttributeGraph 对大型泛型树和 metadata scan 更敏感。
- 先用 crash stack 或 sample 找到业务类型线索，再决定是导航所有权问题、热路径问题，还是大型 View 类型边界问题。
- 如果问题落在大型 View 类型边界，转读 `swiftui-type-erasure-and-large-view-boundaries.md`，不要在本 triage 中展开重构细节。
- 复测 crash report 要等延迟落盘；手动触发后至少等 10-20 秒再查新的 `.ips`，不要只看当下没闪退。

## 最小验证

- 按项目声明的支持范围实测；不要只用最新 target runtime 代替旧系统覆盖。
- 验证 push/back、Tab 切换动画、二级页 TabBar 隐藏、CPU/内存不持续上涨。
- 用 `sample` 或 Instruments 确认主线程不再卡在渲染/数据热路径。
- 对 crash 修复，比较修复前后 `.ips` 时间戳和 stack；确认没有新的同名 crash report 延迟生成。
