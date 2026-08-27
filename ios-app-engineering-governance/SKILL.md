---
name: ios-app-engineering-governance
description: 治理 iOS 应用的架构与数据边界、SwiftUI 生命周期和交互、用户反馈与本地化、测试体系、能力接入及发布风险。用于新项目约束、复杂功能或重构评审、线上事故根因治理、TestFlight/App Store 审查；不用于无需治理判断的普通局部代码编辑。先识别 phase、capability 和 scope，再按需读取 references。
---

# iOS 应用工程治理

这是一个面向 iOS 项目的工程治理 skill。它不只是“上线前风险检查官”，也覆盖新项目约束、Agent 协作方式、Swift 工程质量、Clean Architecture 边界、版本兼容适配、发布验证和公开边界。

核心原则：**先判断阶段，再判断能力和治理范围，再按需读取 reference**。不要把所有检查都塞进上下文。

## 工作流

1. 判断当前阶段：
   - `new-project`：新项目启动、早期架构、第一版工程约束。
   - `new-capability`：接入 StoreKit、后端 API、analytics、push、remote config、cloud identity、公开分发等高风险能力。
   - `feature-review`：功能改动影响配置、身份、隐私、付费、API、analytics、发布行为或文档。
   - `release-review`：TestFlight、App Store、archive、build number、App Store Connect、release notes、最终验证。
   - `public-handoff`：开源、SDK 发布、公开 README、客户交付、demo repo、外部共享。
   - `incident-follow-up`：hotfix、线上问题、环境串用、secret 泄露、analytics/session 污染、rollback。
2. 判断项目能力，不要默认存在：
   - 是否有后端/API/remote config？
   - 是否有 StoreKit/IAP/subscription？
   - 是否有 analytics/crash reporting/event queue？
   - 是否有 push/APNs/notification？
   - 是否有 cloud identity/session/token/entitlement snapshot？
   - 是否涉及 public/open-source/source-available 边界？
3. 判断治理范围：
   - release risk：发布、App Store、环境、secrets、验证。
   - engineering practice：架构、Swift 质量、测试、并发、版本兼容、长期可维护性。
   - experience communication：用户可见文案、操作反馈、错误恢复、本地化/国际化、时间语义与辅助功能表达。
   - project bootstrap：AGENTS.md、项目事实、prelaunch 策略、可见性边界。
4. 判断项目可见性（visibility）：
   - `open-source`
   - `closed-source`
   - `mixed`
   - `public-demo`
   - `unknown`
5. 只读取匹配当前阶段、能力和治理范围的 reference。
6. 如果关键项目事实不明确，并且会影响判断，先问一个简短问题，或建议补一条最小 `AGENTS.md` 约束；项目事实放项目自己的 `AGENTS.md` 或私有文档，不写进通用 skill。
7. 输出 findings（发现的问题）时按风险分级，并写明最小验证方式。

## Reference 职责模型

- **阶段类**只回答“何时检查、按什么顺序加载”，不重复专项规则。
- **基础类**拥有跨功能稳定不变量，例如架构、数据准入、并发和迁移。
- **SwiftUI/体验类**拥有一个明确的交互、生命周期、渲染或表达问题域。
- **能力类**只负责一种可选系统能力；项目没有该能力时不要加载。
- **验证类**负责如何取得可信证据，不代替生产代码的领域规则。
- 每个 reference 只有一个 primary owner（主职责）；只有任务真正跨越边界时才组合读取。

## Reference 路由

### 1. 项目阶段与 Agent 协作

- 新项目启动与第一版工程边界：读 `references/phase-new-project.md`。
- 项目事实缺失或同类误判反复发生：读 `references/project-facts-and-agents.md`；需要生成结构时再读 `references/agents-template-ios.md`。
- 新增跨环境、账号、隐私或付费的高风险能力：先读 `references/phase-new-capability.md`，再读对应 capability reference。
- TestFlight、App Store、hotfix 或版本发布前总审查：先读 `references/phase-release-review.md`，再加载实际涉及的专项 reference。
- 尚未正式上线，需要清除临时兼容或过渡实现：读 `references/prelaunch-clean-implementation.md`。
- 中大型功能、跨层重构或多步 Agent 接力：读 `references/agent-feature-workflow.md`。
- 发布关键改动、线上事故修复、跨领域高风险治理，或用户明确要求独立评审、对抗审查、复审或裁决：读
  `references/agent-review-governance-orchestration.md`，按需组合 `$agent-review-governance`。普通局部改动只做常规
  自审，不默认启动完整评审链。
- 创建、移动或整理项目文档：读 `references/agent-documentation-hygiene.md`。

### 2. 架构、Swift 与持久数据

- Swift 文件和局部实现的质量基线：读 `references/swift-code-quality-baseline.md`。
- View、ViewModel、Service、Repository、Domain 的分层职责：读 `references/clean-architecture-boundaries.md`。
- 类型、Protocol、外部/历史数据的 semantic admission，以及快照、fragment、identity、order 和 merge 契约：读 `references/swift-type-protocol-persistence-boundaries.md`。
- 数据库 schema、文件路径、Keychain、UserDefaults 或格式版本升级：读 `references/local-data-storage-migration.md`；不要用迁移规则代替数据准入。
- Task、Timer、continuation、actor、取消、迟到发布和异步资源 owner：读 `references/swift-concurrency-lifecycle-pitfalls.md`。

### 3. SwiftUI 生命周期、交互与性能

- 普通组件职责、状态位置、设计系统和复用边界：读 `references/swiftui-component-governance.md`。
- 用户明确要求同时使用 SwiftUI Pro，或明确要求由外部 SwiftUI 专项规则提供第二意见：先读
  `references/swiftui-specialist-review-orchestration.md`。SwiftUI Pro 只提供专项建议，不自动取代本
  skill 的项目事实、治理不变量、兼容范围或验证要求。
- `onAppear` / `onDisappear`、Sheet、`fullScreenCover`、前后台、route session、root identity 或会话状态：读 `references/swiftui-presentation-session-lifecycle.md`；涉及异步任务时再读 concurrency reference。
- `List`、Lazy 容器、`ForEach` 绑定可变数组，或删除/重排后的下标与 Binding 崩溃：读 `references/swiftui-mutable-collection-binding-lifetimes.md`。
- SwiftUI/UIKit 点击穿透、hit-testing、Responder Chain、键盘和焦点：读 `references/swiftui-uikit-hit-testing-and-focus.md`。
- 画布元素移动、缩放、旋转、选中态和手势竞争：读 `references/canvas-transform-gesture-governance.md`。
- NavigationStack、Tab、AttributeGraph、跨系统卡死或内存上涨：读 `references/swiftui-navigation-performance-triage.md`。
- 大型 View、泛型树、`AnyView`、stored closure 或 metadata scan：读 `references/swiftui-type-erasure-and-large-view-boundaries.md`；支持旧 iOS 时同时加载 compatibility 与 interaction-testing reference。

### 4. 用户体验、本地化与长期渲染

- 标题、按钮、Toast、Alert、Sheet、错误恢复、反馈入口和辅助功能表达：读 `references/user-facing-copy-and-feedback-governance.md`；若问题包含布局或交互，再读 component reference。
- App 语言、Locale、Calendar、TimeZone、数字、货币、单位、复数和日期时间格式化：读 `references/localization-formatting-and-time-semantics.md`；系统版本差异再读 compatibility reference。
- 可保存或长期回放的视觉配置、renderer identity、终态资源 readiness、generation 发布和稳定降级：读 `references/long-lived-rendering-effects-governance.md`。

### 5. 测试、验证、Debug 与系统兼容

- 测试分层、risk-based TDD、Test Plan、真实 XCUITest journey 和可信 oracle：读 `references/release-critical-interaction-testing.md`，并同时加载被测领域的 reference。
- Mock、fixture、依赖注入、并行测试和测试环境隔离：读 `references/swift-test-isolation.md`。
- Simulator runtime、destination、最低系统和多系统验证矩阵：读 `references/simulator-runtime-validation-matrix.md`。
- 新旧 iOS API、SwiftUI runtime 差异和 compatibility adapter：读 `references/ios-version-compatibility-adapters.md`。
- Debug 菜单、UI automation fixture、诊断 marker、mock 状态和 Release gate：读 `references/debug-and-release-gates.md`。
- 最终 build/test 证据、diff、staging、commit 和 Git 边界：读 `references/validation-and-git.md`。

### 6. 可选能力、分发与公开边界

- Debug、TestFlight、App Store 安装来源及其服务环境映射：读 `references/ios-distribution-environment.md`。
- Widget、Extension、App Group、Entitlements 和 PrivacyInfo：读 `references/ios-targets-extensions-privacy.md`。
- Backend API 或 remote config：读 `references/capability-backend-api.md`。
- StoreKit、IAP、subscription 或购买恢复：读 `references/capability-storekit-iap.md`。
- Cloud identity、session、token 或 server entitlement：读 `references/capability-cloud-identity-session.md`。
- Analytics、crash reporting、privacy、consent 或 logs：读 `references/capability-analytics-privacy.md`。
- Push、APNs 或 notification extension：读 `references/capability-push-notifications.md`。
- App Store Connect、审核、权限文案、隐私问答或出口合规：读 `references/capability-app-store-review.md`。
- 开源、外部交付或 visibility 不明确：先读 `references/project-visibility-and-boundary.md`；只有确认需要公开清理时再读 `references/public-release-and-secrets.md`。

## Reference 维护规则

只有同时满足以下条件，才新增独立 reference：

- 能跨多个功能或项目复用，并会实质改变实现、评审或验证决策。
- 拥有稳定且非显而易见的不变量、失败域或合规边界。
- 有清楚触发条件、独立 primary owner 和可执行的最小验证。
- 无法自然归入现有 reference；能补充现有 owner 时不得另建文件。

命名和内容遵循以下约束：

- 文件名使用 lowercase kebab-case；优先使用稳定前缀：`phase-`、`capability-`、`swiftui-`、`swift-`、`ios-`、`agent-`、`project-`。
- 名称描述治理对象或失败域，不使用具体产品、类名、版本、设备、单次事故或临时方案命名。
- 标题和首段必须说明“何时读取、负责什么”；容易混淆时同时写明“不负责什么”。
- 每个 reference 在本路由中只保留一个 primary entry；组合读取写在边界处，不复制另一文件的规则正文。
- 项目事实进入项目 `AGENTS.md` 或 docs；事故细节进入 issue/复盘；可执行不变量优先进入代码和测试。
- 不因文件较长就拆分；只有触发条件和职责真正分离时才拆分。

## 审查输出（按需）

仅在用户请求审查、审计、发布检查或风险报告时使用这个紧凑格式；实现类任务按结果自然汇报，不强制套模板：

```text
Scope:
- Phase:
- Governance scope:
- Capabilities detected:
- Visibility:
- References loaded:
- Files inspected:

Findings:
- [Blocker] ...
- [Warning] ...
- [Needs decision] ...
- [Verified] ...

Required fixes:
- ...

Minimum validation:
- ...

Explicitly not accepted:
- ...
```

## 共享硬规则

- 不假设项目拥有任何可选能力，也不因项目闭源而跳过 secrets 和发布包泄漏检查。
- test、staging 或 Debug 配置缺失时不得 fallback 到 production；distribution environment 与 backend environment 必须分别建模。
- Debug、mock、本地 StoreKit 和诊断状态不能作为 TestFlight/App Store 的真实业务证据。
- 发布检查覆盖整个产品包，包括 app、Widget、Extension、package resources、entitlements 和 PrivacyInfo。
- 临时兼容、旧 endpoint 或过渡行为必须有必要性与退出条件；系统版本差异收敛到 compatibility boundary。
- 外部、历史和持久数据 decode 成功不等于业务合法；进入 Domain/runtime 前必须进行可失败的语义准入，不得用 fatal、强制解包或 duplicate-key trap 处理数据错误。
- 快照、fragment、batch 和 merge 必须声明各自拥有的事实与重叠策略，避免 UI、runtime 和 persistence 各自形成不同真值。
- 页面显隐、App 前后台和 SwiftUI root 重建不等于 route session 结束；不可逆 cleanup 由稳定的 session owner 幂等触发。
- Lazy/cached child 跨刷新只保存稳定 identity，不长期持有可变数组下标；completed renderer 只消费已发布的同代终态输入，不因 remount 再次回源。
- 用户提示必须对应真实结果和可执行恢复动作；语言、Locale、Calendar、TimeZone、Storefront 与服务区域不得互相推断。
- release-critical 行为必须用匹配风险的真实 journey、可信 oracle 和实际可用 runtime 验证；source guard 只能作为辅助证据。
- 通用 skill 不保存项目真实 endpoint、token、数据库名、project ID、服务器路径、内部 repo 名或单次事故细节。
