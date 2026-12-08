---
name: ios-app-engineering-governance
description: iOS 工程决策与评审：架构边界、SwiftUI 交互与渲染调度、数据兼容、能力接入、事故和发布风险。适用于需要治理判断的改动或审查，不用于普通局部编辑。
---

# iOS 工程治理

按仓库事实确定阶段、能力和交付范围。只读影响决策的专项，证据缺口会改变方案时再提问。

## 决策与验收

- 改现有能力前，追踪入口、同类实现、状态和数据归属。先证明现有扩展点缺什么，再决定改哪一层。
- 兼容依据是已交付的契约、真实存量与最低系统版本。区分内部可重建输入和用户持有的数据；不凭版本号推断兼容义务。
- 按原操作复验最终版本。评审说明证据、影响和最小验证，区分未验证与失败。
- 测试环境不得回退生产；Debug 或 mock 不能证明发布行为。通用规则不携带项目私有事实。

## 按任务选读

### 1. 项目阶段与 Agent 协作

- 新项目启动与第一版工程边界 → `references/phase-new-project.md`。
- 项目事实缺失或同类误判反复发生 → `references/project-facts-and-agents.md`；需要生成结构时再读 `references/agents-template-ios.md`。
- 新增跨环境、账号、隐私或付费的高风险能力：先读 `references/phase-new-capability.md`，再读对应 capability reference。
- TestFlight、App Store、hotfix 或版本发布前总审查：先读 `references/phase-release-review.md`，再加载实际涉及的专项 reference。
- 尚未正式上线，需要清除临时兼容或过渡实现 → `references/prelaunch-clean-implementation.md`。
- 中大型功能、跨层重构或多步 Agent 接力 → `references/agent-feature-workflow.md`。
- 发布关键改动、事故修复、高风险跨域或明确要求独立评审 → `references/agent-review-governance-orchestration.md`，按需组合 `$agent-review-governance`。
- 创建、移动或整理项目文档 → `references/agent-documentation-hygiene.md`。

### 2. 架构、Swift 与持久数据

- Swift 文件和局部实现的质量基线 → `references/swift-code-quality-baseline.md`。
- 共享接口变更、业务归属与分层职责 → `references/clean-architecture-boundaries.md`。
- 类型、Protocol、外部/历史数据的 semantic admission，以及快照、fragment、identity、order 和 merge 契约 → `references/swift-type-protocol-persistence-boundaries.md`。
- 数据库 schema、文件路径、Keychain、UserDefaults 或格式版本升级 → `references/local-data-storage-migration.md`；不要用迁移规则代替数据准入。
- 并发、主线程占用、预热、取消与迟到发布 → `references/swift-concurrency-lifecycle-pitfalls.md`。

### 3. SwiftUI 生命周期、交互与性能

- 组件边界、设计系统、连续手势与布局恢复 → `references/swiftui-component-governance.md`。
- 仅明确要求 SwiftUI 专项第二意见 → `references/swiftui-specialist-review-orchestration.md`。
- 转场、首帧、可见性、前后台与会话重建 → `references/swiftui-presentation-session-lifecycle.md`；涉及异步任务时再读 concurrency reference。
- `List`、Lazy 容器、`ForEach` 绑定可变数组，或删除/重排后的下标与 Binding 崩溃 → `references/swiftui-mutable-collection-binding-lifetimes.md`。
- SwiftUI/UIKit 点击穿透、hit-testing、Responder Chain、键盘和焦点 → `references/swiftui-uikit-hit-testing-and-focus.md`。
- 画布元素移动、缩放、旋转、选中态和手势竞争 → `references/canvas-transform-gesture-governance.md`。
- NavigationStack、Tab、AttributeGraph、跨系统卡死或内存上涨 → `references/swiftui-navigation-performance-triage.md`。
- 大型 View、泛型树、`AnyView`、stored closure 或 metadata scan → `references/swiftui-type-erasure-and-large-view-boundaries.md`；支持旧 iOS 时同时加载 compatibility 与 interaction-testing reference。

### 4. 用户体验、本地化与长期渲染

- 标题、按钮、Toast、Alert、Sheet、错误恢复、反馈入口和辅助功能表达 → `references/user-facing-copy-and-feedback-governance.md`；若问题包含布局或交互，再读 component reference。
- App 语言、Locale、Calendar、TimeZone、数字、货币、单位、复数和日期时间格式化 → `references/localization-formatting-and-time-semantics.md`；系统版本差异再读 compatibility reference。
- 可保存或长期回放的视觉配置、renderer identity、终态资源 readiness、generation 发布和稳定降级 → `references/long-lived-rendering-effects-governance.md`。

### 5. 测试、验证、Debug 与系统兼容

- 测试分层、risk-based TDD、Test Plan、真实 XCUITest journey 和可信 oracle → `references/release-critical-interaction-testing.md`，并同时加载被测领域的 reference。
- Mock、fixture、依赖注入、并行测试和测试环境隔离 → `references/swift-test-isolation.md`。
- Simulator runtime、destination、最低系统和多系统验证矩阵 → `references/simulator-runtime-validation-matrix.md`。
- 新旧 iOS API、SwiftUI runtime 差异和 compatibility adapter → `references/ios-version-compatibility-adapters.md`。
- Debug 菜单、UI automation fixture、诊断 marker、mock 状态和 Release gate → `references/debug-and-release-gates.md`。
- 最终 build/test 证据、diff、staging、commit 和 Git 边界 → `references/validation-and-git.md`。

### 6. 可选能力、分发与公开边界

- Debug、TestFlight、App Store 安装来源及其服务环境映射 → `references/ios-distribution-environment.md`。
- Widget、Extension、App Group、Entitlements 和 PrivacyInfo → `references/ios-targets-extensions-privacy.md`。
- Backend API 或 remote config → `references/capability-backend-api.md`。
- StoreKit、IAP、subscription 或购买恢复 → `references/capability-storekit-iap.md`。
- Cloud identity、session、token 或 server entitlement → `references/capability-cloud-identity-session.md`。
- Analytics、crash reporting、privacy、consent 或 logs → `references/capability-analytics-privacy.md`。
- Push、APNs 或 notification extension → `references/capability-push-notifications.md`。
- App Store Connect、审核、权限文案、隐私问答或出口合规 → `references/capability-app-store-review.md`。
- 开源、外部交付或 visibility 不明确：先读 `references/project-visibility-and-boundary.md`；只有确认需要公开清理时再读 `references/public-release-and-secrets.md`。

## 维护

同一规则只在一个专项维护。优先修订现有条目；仅为可复用、有独立失败模式和验证方法的新问题新增 reference。项目约束留在项目中，历史缺陷优先沉淀为回归测试。
