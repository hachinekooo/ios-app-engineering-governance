# iOS 版本兼容与 API 适配层

用于项目需要同时支持多个 iOS 版本、处理 deprecated API、新系统 API、设计语言差异、SwiftUI availability，或大量 `#available` 判断时。

## 触发时机

- 改动涉及 `#available`、`@available`、deprecated warning、新旧 SwiftUI API、设计语言差异。
- 支持版本跨度较大，例如旧版本使用传统材质，新版本使用新视觉系统。
- 业务 View/Service 中开始散落多个版本判断。
- AGENTS.md 声明了明确的最低 iOS 版本和不同系统版本设计口径。

## 检查内容

- 目标 iOS 版本范围是否来自项目事实，而不是 Agent 猜测。
- 本机可用 Simulator runtime 是否已识别；不要假设所有目标 iOS 版本都可跑。
- AGENTS.md 是否声明验证策略：主跑最新系统、低版本 smoke、缺失 runtime 时如何处理。
- 版本判断是否集中在 design system、compatibility adapter、service adapter 或 extension wrapper。
- 调用方是否使用语义 API，例如 `onChangeCompat`、`glassCapsule`、`navigationDestinationCompat`，而不是直接写系统 API 分支。
- 新版本走完整能力，旧版本走明确、可接受、可测试的降级体验。
- 适配方法命名是否见名知意：包含版本、能力或语义，不用模糊 `applyFix`、`legacyMode`。
- deprecated API 是否只出现在适配层里；业务代码不应到处压 warning。
- 新系统视觉能力是否通过设计系统统一封装，而不是每个页面自己拼。

## 常见风险

- 把“未上线前不兼容旧实现”误解成“不需要兼容低 iOS 版本”。
- `#available` 散落在业务 View 里，后续升级要全项目搜索。
- 旧版本降级只是为了编译通过，实际交互不可用或视觉破碎。
- 适配层命名太技术化，调用方看不出业务语义。
- 新视觉系统和旧视觉系统各自实现一套组件，职责分叉。

## 推荐修复

- 建立一层统一 compatibility adapter：View modifier、design system component、service wrapper 或 protocol adapter。
- 适配层内部可以使用 `#available`；适配层外部只调用稳定语义 API。
- 对每个新系统 API 写清旧版本行为：无动画、传统材质、替代 layout、禁用特性或提示不可用。
- 用项目 AGENTS.md 固化最低 iOS 版本、目标设计语言和不可破坏的兼容范围。

## 最小验证

- 先用 `xcrun simctl list runtimes` 和 `xcrun simctl list devices available` 确认可用系统版本和设备。
- 搜索 `#available` 和 deprecated API，确认主要集中在适配层。
- 在可用 runtime 中优先跑最新目标系统；如果有项目支持范围内的旧 runtime 或项目指定 secondary runtime，再跑关键 UI/功能 smoke test。
- 如果本机缺少中间系统版本，在结果里明确写“未跑，因为 runtime 不存在”，不要伪造覆盖。
- 对适配层补 focused tests 或 preview/manual checks，覆盖新旧版本行为。

## 明确不接受

- 为了干净重构删除目标系统版本仍需要的兼容分支。
- 在业务代码里散写同一种版本判断。
- 旧版本分支只返回空视图或无功能，却没有产品/设计确认。
- 兼容层长期保留已不在目标版本范围内的死分支。
- 声称已验证 iOS 版本兼容，但没有列出实际 runtime 和 destination。
