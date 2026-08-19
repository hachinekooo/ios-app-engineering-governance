---
name: ios-app-engineering-governance
description: iOS 应用工程治理与生命周期风险检查。用于 Codex 处理 Swift/SwiftUI 架构与性能、用户可见文案与反馈、本地化/国际化、Locale/Calendar/TimeZone 与数字日期格式化、测试工程化/TDD/Test Plan、XCUITest、SwiftUI/UIKit 画布手势、hit-testing、键盘焦点、跨 iOS 版本事件传递、新项目启动、能力接入、功能开发、工程重构、TestFlight/App Store 发布、公开交付或线上问题复盘；尤其涉及 HIG、Toast/Alert/Sheet、错误恢复、Xcode 配置、StoreKit/IAP、APNs、后端 API、remote config、analytics、privacy、secrets、release validation 或 git policy 时使用。不要假设每个项目都有全部能力；先识别 phase、capability 和 governance scope，再按需读取 references。
---

# iOS App Engineering Governance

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

## Reference 路由

- 新项目启动：读 `references/phase-new-project.md`。
- 项目事实/AGENTS 约束缺失：读 `references/project-facts-and-agents.md`。
- 需要创建或修订项目根 `AGENTS.md`：读 `references/agents-template-ios.md`。
- 未正式上线前清理兼容/过渡口径：读 `references/prelaunch-clean-implementation.md`。
- 新功能需要多步 Agent 接力：读 `references/agent-feature-workflow.md`。
- 创建、移动或整理项目文档：读 `references/agent-documentation-hygiene.md`。
- Swift 基础代码质量检查：读 `references/swift-code-quality-baseline.md`。
- Swift 类型、Protocol、Persistence 显式边界：读 `references/swift-type-protocol-persistence-boundaries.md`。
- Clean Architecture / MVVM 边界检查：读 `references/clean-architecture-boundaries.md`。
- SwiftUI 组件治理、设计系统和交互一致性：读 `references/swiftui-component-governance.md`。
- SwiftUI `List` / `LazyVStack` / `ForEach` 绑定可变数组，出现 `$items[index]`、`Binding` collection subscript、删改/重排后的数组越界、AttributeGraph 或 prefetch 崩溃：读 `references/swiftui-mutable-collection-binding-lifetimes.md`；若属于线上问题或发布关键交互，再读 `references/release-critical-interaction-testing.md`。
- App 内标题、按钮、引导、空状态、Toast/Alert/Sheet、错误恢复、付费墙、辅助功能或本地化表达：读 `references/user-facing-copy-and-feedback-governance.md`；若同时改动组件交互，再读 `references/swiftui-component-governance.md`。
- App 语言、地区、Locale、Calendar、TimeZone、12/24 小时制、数字/货币/单位/复数、日期时间格式化或 SwiftUI Locale 注入：读 `references/localization-formatting-and-time-semantics.md`；若问题只在部分 iOS 版本出现，再同时读 `references/ios-version-compatibility-adapters.md`。
- 图片、贴纸、视频或其他画布元素的移动/缩放/旋转、选中态、手势竞争和交互性能：读 `references/canvas-transform-gesture-governance.md`。
- SwiftUI/UIKit 混合层级的点击穿透、hit-testing、Responder Chain、键盘焦点或跨系统事件差异：读 `references/swiftui-uikit-hit-testing-and-focus.md`。
- SwiftUI 导航 push、Tab 切换、AttributeGraph、跨系统卡死/内存上涨：读 `references/swiftui-navigation-performance-triage.md`。
- SwiftUI 大型 View、泛型树、`AnyView`、类型擦除、AttributeGraph metadata scan：读 `references/swiftui-type-erasure-and-large-view-boundaries.md`。
- SwiftUI `View` / `ObservableObject` 新增或调整 stored closure，尤其是 optional、async、throws、复杂参数或复杂返回类型：即使任务表面只是卡片、Sheet、详情层或按钮接线，也必须读 `references/swiftui-type-erasure-and-large-view-boundaries.md`；若项目支持旧 iOS，再同时读 `references/ios-version-compatibility-adapters.md` 和 `references/release-critical-interaction-testing.md`。
- 新能力接入：读 `references/phase-new-capability.md`，再读对应 capability reference。
- 发布前检查：读 `references/phase-release-review.md`，再读对应 capability reference。
- iOS 分发环境识别：读 `references/ios-distribution-environment.md`。
- iOS 版本兼容/API 适配层，或同一 API 在不同系统 runtime 上行为不同：读 `references/ios-version-compatibility-adapters.md`；若差异涉及 Locale、Foundation/ICU、数字日期或时间，再同时读 `references/localization-formatting-and-time-semantics.md`。
- iOS Simulator runtime、destination 和多系统验证矩阵：读 `references/simulator-runtime-validation-matrix.md`。
- 长期可回放渲染/特效治理：读 `references/long-lived-rendering-effects-governance.md`。
- 多 target/extension/PrivacyInfo：读 `references/ios-targets-extensions-privacy.md`。
- 本地数据/数据库/文件迁移：读 `references/local-data-storage-migration.md`。
- Swift 并发/生命周期风险：读 `references/swift-concurrency-lifecycle-pitfalls.md`。
- Swift 测试隔离/Mock 规则：读 `references/swift-test-isolation.md`。
- 测试工程分层、risk-based TDD、Test Plan、release-critical 矩阵或 UI 自动化：读 `references/release-critical-interaction-testing.md`；若涉及点击、焦点或手势，再同时读取对应交互 reference。
- 后端/API/remote config：读 `references/capability-backend-api.md`。
- StoreKit/IAP/subscription：读 `references/capability-storekit-iap.md`。
- App Store Connect/审核/合规：读 `references/capability-app-store-review.md`。
- Debug 工具/release gate：读 `references/debug-and-release-gates.md`。
- Analytics/privacy/crash/logs：读 `references/capability-analytics-privacy.md`。
- Push/APNs：读 `references/capability-push-notifications.md`。
- Cloud identity/session/token/entitlement：读 `references/capability-cloud-identity-session.md`。
- 开源/公开交付/项目可见性：先读 `references/project-visibility-and-boundary.md`；只有确实相关时再读 `references/public-release-and-secrets.md`。
- 任何影响发布的改动：读 `references/validation-and-git.md`。

## 输出格式

使用这个紧凑格式：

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

## 硬规则

- 不要假设项目一定有后端、analytics、IAP、push、remote config 或开源发布。
- 不要把闭源项目当成开源项目做 public cleanup，除非用户明确要求。
- 不要因为项目闭源就跳过 secrets 检查。
- 不允许 test/staging/debug 配置缺失时 fallback（回退）到 production。
- 不要只用 `#if DEBUG` 判断全部环境；TestFlight 与 App Store 需要独立 distribution environment 识别。
- 不允许仅凭本地 StoreKit 成功就认定云端权益成立。
- 不允许把 Debug 便利状态、mock 状态或本地 `.storekit` 状态当成 TestFlight/App Store 事实。
- 不要只检查主 app target；widget、extension、package resource、PrivacyInfo、entitlements 也要按发布包一起检查。
- 不允许无限期保留旧 endpoint、旧 token 行为或临时兼容逻辑；除非有明确迁移和下线日期。
- 未正式上线前，优先采用最佳实践和原地重构，不为了旧实现保留兼容口径；但仍必须遵守目标 iOS 版本兼容要求。
- 新旧系统 API 差异应收敛到版本兼容适配层，不要在业务 View/Service 到处散写 `#available`。
- 复杂画布手势必须有唯一的 recognizer/session owner；不得让元素内、元素外或不同业务页面各自复制变换状态机。
- release-critical 的点击、文本输入和画布交互改动必须用真实命中/焦点断言验证，并覆盖最低与最新可用支持系统。
- release-critical 用户交互不能只靠 source guard、直接 responder 调用或手工触发 recognizer 证明；跨进程风险必须有真实 XCUITest 事件链，手感和逐帧性能仍由目标真机补充。
- release-critical 改动必须检查 async、Timer、Task 生命周期、测试隔离和依赖注入风险。
- SwiftUI lazy/cached child 不得长期持有可变数组下标或 `Binding<Array.Element>`；跨刷新只保存稳定 identity，写入时重新解析当前元素，元素已删除则拒绝迟到写入。
- 支持旧 iOS 的 SwiftUI `View` / `ObservableObject` 不得未经专项评审直接新增复杂 stored async closure；优先改为同步 intent + Store/ViewModel 状态，或由不参与 SwiftUI/Observation 反射的具体引用边界封装，并在最低支持系统真实挂载触发该条件分支。
- 用户可见提示必须对应真实控件、真实手势和实际状态结果；不得直接暴露内部模型术语或底层错误原文，并应按 Toast、Alert、Sheet 等容器的信息预算选择展示层级。
- 不得把 App 语言、展示 Locale、格式化 Locale、Calendar、TimeZone、Storefront 或服务区域当成同一个概念相互推断；SwiftUI 展示环境与显式 formatter 必须保持职责分离。
- 新功能不要直接让 Agent 写完整实现；复杂功能先定边界和骨架，再实施，再补测试。
- 不要把真实域名、token、数据库名、project ID、服务器路径、内部 repo 名写进通用 skill。
