# SwiftUI 组件治理

用于新增或重构 SwiftUI View、组件库、复杂交互、设计系统样式、ViewModel 注入、跨页面复用 UI 时。目标是让界面代码保持可组合、可测试、可演进。

## 触发时机

- 新增页面、复杂面板、列表项、工具栏、弹窗、卡片、编辑器或复合组件。
- 一个 View 同时承担布局、业务决策、服务调用、状态管理、样式定义。
- 同类交互或样式在多个页面重复实现。
- 接入新系统设计能力，例如新材质、新导航、新手势、新控件。
- UI 改动属于 release-critical，可能影响付费、登录、数据编辑、导出、审核或可访问性。
- 错误/恢复页在长文案、Dynamic Type、小屏、安全区或父级 toolbar/overlay 下被截断或遮挡。

## 检查内容

- 组件职责单一：View 只渲染状态和发送事件，不直接做网络、数据库、付费、analytics 或复杂业务编排。
- 复杂界面通过小组件组合，不堆成一个大 View；组件名能说明职责。
- 可复用组件不依赖具体业务实体；通过参数、binding、closure 或 `@ViewBuilder` 注入内容和行为。
- 状态 owner 清楚：页面级状态在 ViewModel 或容器，子组件只持有局部 UI 状态。
- 样式来自 design system、asset、token、modifier 或组件封装，不在业务 View 里散写颜色、字体、间距、圆角。
- 相同操作使用一致手势、图标、文案和反馈；不要每个页面自己定义删除、保存、取消、选择等交互。
- 复杂依赖通过 Protocol、ViewModel 或环境注入，预览和测试可以替换。
- 新系统视觉/API 差异通过版本兼容适配层封装，不在多个业务 View 中散写 `#available`。
- 可访问性、动态字体、深浅色、横竖屏、iPad 尺寸和键盘遮挡按风险检查。
- 终止型 error/loading/empty surface 是否拥有完整布局边界：safe area、scroll、chrome visibility、
  content priority 和 action reachability 不能散落给每个业务页面猜测。
- 需要跨 SwiftUI root 重建存活的状态是否误放在子 View；相关 session ownership 转读
  `swiftui-presentation-session-lifecycle.md`。

## 常见风险

- 一个 View 过大，后续 Agent 难以判断状态、行为和样式边界。
- 文件行数不是硬指标，但过大通常意味着 cognitive load、状态耦合和误改风险上升；需要具体行数范围或 `AnyView`/泛型树判断时，读 `swiftui-type-erasure-and-large-view-boundaries.md`。
- 组件“可复用”但硬依赖某个业务模型，换场景就复制粘贴。
- 每个页面都有自己的 padding、font、color、toolbar 行为，视觉和交互逐渐漂移。
- 子组件自己请求数据或持久化，导致预览、测试和状态同步不稳定。
- 新系统 UI 分支散落，旧系统兼容变成大量局部 fallback。
- 只在单一设备和浅色模式看过，没有验证文字截断、键盘、动态字体。
- 抽出一段“错误文案组件”，但 safe area、ScrollView 和遮挡它的 toolbar 仍留给不同父页面，
  复用后继续出现省略、按钮不可达或状态栏覆盖。

## 推荐修复

- 先拆职责：Container/ViewModel 管状态和行为，View 负责渲染，子组件负责局部展示。
- 对复杂 SwiftUI 页面，优先抽出有业务语义的子组件；涉及类型擦除、泛型树或大型 sheet/modal 时，按 `swiftui-type-erasure-and-large-view-boundaries.md` 判断边界。
- 把重复样式提到 design system modifier 或基础组件。
- 对通用组件使用泛型、`@ViewBuilder`、参数默认值和闭包回调，而不是硬编码业务类型。
- 对高风险交互建立统一组件或 helper，例如确认删除、保存状态、空态、错误态、加载态。
- 当产品契约是“完整可读并可执行恢复动作”时，共享整个 error surface composition，而不只是共享
  一段 Text/VStack；容器负责滚动与安全区，业务层只注入 message、details 和 actions。
- 父级 editing/playback chrome 应按状态 policy 显式显示；终止错误页不能继承只为内容画布设置的
  `ignoresSafeArea`、固定高度或交互 overlay。
- 新旧系统 UI 能力交给 compatibility adapter；业务 View 调用语义化 API。
- 为复杂组件补 preview 或 focused test，覆盖主要状态和边界尺寸。

## 最小验证

- 读 View 的公开 API 和 body 结构，能说清它负责什么、不负责什么。
- 搜索重复 hardcoded color/font/spacing、散落 `#available`、View 中 service/repository 调用。
- 用至少一个小屏、一个大屏、深色模式、动态字体或键盘场景做 smoke check。
- 对终止错误页挂载真实父容器，覆盖窄屏、最大合理 Dynamic Type、safe area、滚动到恢复动作和
  VoiceOver 阅读顺序；只测内部 Text 的 intrinsic size 不足以证明页面可用。
- 对可复用组件确认它不依赖具体业务实体，并能在 preview 中用 mock 数据渲染。

## 明确不接受

- UI 组件直接访问数据库、网络、StoreKit、analytics 或全局服务。
- 为了赶进度把多个职责塞进一个 View。
- 在业务 View 中复制粘贴设计系统样式。
- 每个页面自定义同一类核心交互。
- 旧系统分支只为了编译通过，实际不可用或视觉破碎。
- recovery/error 文案通过 `lineLimit`、压缩或省略号适配固定容器，导致关键动作或后果不可读。
