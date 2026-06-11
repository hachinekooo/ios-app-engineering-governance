# SwiftUI 类型擦除与大型 View 边界

用于处理 SwiftUI 大型 `View`、复杂 sheet/modal、泛型树过深、`AnyView` 使用、AttributeGraph metadata scan。它不是通用组件治理，也不替代 navigation triage；只回答“类型边界怎么收窄”。

## 判断原则

- 行数不是架构健康的唯一标准；它主要提示 cognitive load（认知负担）、状态耦合、泛型树复杂度和误改风险。
- 行数要和职责一起看：一个 1200 行但边界清晰的专用 renderer，可能比一个 700 行但混合 View/Service/loader/gesture 的文件更健康。
- 旧系统 SwiftUI 可能对大型泛型树、复杂 `body`、根 View stored fields 的 metadata scan 更敏感；最新 target runtime 正常不代表旧系统正常。
- `AnyView` 是类型擦除边界，不是性能或 crash 的万能解法；如果根 View stored fields 仍暴露重型类型，AttributeGraph 仍可能扫描到。

## 推荐行数范围

这些不是硬性阈值，用于判断是否需要进一步拆职责：

- `0-250` 行：理想组件范围。适合普通 View、Row、Toolbar、Panel、Modifier、Builder。
- `250-500` 行：可接受的复杂组件范围。需要明确 MARK、职责单一、公开 API 简洁。
- `500-900` 行：需要审查。通常应确认是否能拆出子 View、StateStore、Builder、Renderer、GestureBridge。
- `900-1500` 行：高风险。除非是单一职责的专用 renderer/parser，否则应计划拆分。
- `1500+` 行：架构警报。优先检查是否混合了布局、状态机、数据加载、domain conversion、手势和导出逻辑。
- `3000+` 行 SwiftUI View：不应长期存在。即便功能正常，也会显著增加旧系统 SwiftUI/AttributeGraph 风险和维护成本。

## AnyView 使用规范

可以使用：

- 在大型 sheet/modal 的根部建立稳定边界，阻止首帧解析整棵泛型 view tree。
- 在路由层返回少量互斥页面，且每个页面已经拆成独立 `View` 类型。
- 用于临时隔离已确认的 SwiftUI type metadata 问题，但后续仍要拆职责。

避免使用：

- 用 `AnyView` 包住所有子 View 来掩盖职责混乱。
- 在列表大量 row 中高频创建 `AnyView`，导致 diff identity 和性能变差。
- 以为 `AnyView` 可以替代状态下沉、懒加载或组件拆分。
- 在不理解 crash stack 的情况下盲目套 `AnyView`。

## Root View 边界

大型 SwiftUI root View 应尽量只做 orchestration（编排）：

- 持有用户选择、生命周期、导航或 sheet 状态。
- 把 intent 转发给子组件、Store、Service。
- 不直接持有重型 preview payload、domain object graph、manager 或返回重型 domain type 的 loader closure。

应下沉到独立类型：

- preview payload：放进引用型 `ObservableObject` store，root 只观察 loading/error/summary。
- loader closure：包进 loader box，避免 root stored field 暴露复杂返回类型。
- renderer/builder：例如 envelope preview、thumbnail、export config resolution。
- gesture bridge：UIKit 手势桥接、复杂 drag/scale/rotation session。
- advanced editor surface：预览画布、timeline、overlay、toolbar panel。

## 抽取顺序

优先抽天然职责边界，避免机械按行数切块：

1. 首屏 landing、top bar、bottom bar。
2. preview surface / canvas / renderer。
3. `StateStore`：把重型数据和 async lifecycle 从 root View 移走。
4. `Builder`：把 domain data 到 UI config 的转换移走。
5. gesture bridge/session：把 UIKit/SwiftUI 手势竞技场细节移走。
6. timeline/range editor 等状态机密集区域：风险较高，单独做一轮并充分验证。

每次抽取后都要 build；如果是 crash 修复，抽取后还要在项目支持范围内的受影响 runtime 实测。

## Crash Stack 线索

看到这些栈时，优先怀疑大型 SwiftUI 类型树或 metadata scan：

- `swift_getTypeByMangledName`
- `__swift_instantiateConcreteTypeFromMangledName`
- `swift_conformsToProtocol`
- `AG::LayoutDescriptor`
- `AG::Graph::update_attribute`
- crash thread 或 register 中出现大型 domain preview type。

处理路径：

1. 等待 `.ips` 延迟落盘，再比较新旧 crash 时间戳。
2. 找出 stack/register 中出现的第一个业务类型。
3. 检查该类型是否出现在 root `@State`、`@StateObject`、stored closure、`body` 泛型树。
4. 用 store/box/builder/component 收窄 root 暴露面。
5. 在受影响 runtime 或项目支持范围内的旧 runtime 复测，不用最新 target runtime 结果替代。

## 不接受

- 只为降低行数而切出无语义文件。
- 用 `AnyView` 代替架构治理。
- 把重型 domain payload 直接塞进 SwiftUI root `@State`。
- 在 root View 的 stored property 中持有返回大型 domain type 的 closure。
- 只在最新 target runtime 验证 SwiftUI 导航、sheet、AttributeGraph 问题。
