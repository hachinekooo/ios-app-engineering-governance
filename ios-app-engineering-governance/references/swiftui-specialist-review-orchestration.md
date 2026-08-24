# SwiftUI 外部专项评审编排

用于用户明确要求同时使用本治理 skill 与 SwiftUI Pro，或明确需要外部 SwiftUI 专项规则提供第二意见时。
本 reference 只负责两套规则如何协作和解决冲突，不复制 SwiftUI Pro 的规则正文，也不使其自动触发。

## 职责分工

- 本治理 skill 继续负责项目事实、业务契约、架构与数据边界、最低系统、兼容策略、持久化、测试和发布风险。
- SwiftUI Pro 只补充现代 SwiftUI API、View 结构、状态流、导航、性能和辅助功能方面的专项检查。
- Apple 官方文档用于确认 API availability、系统行为、HIG 和 framework contract 等平台事实。
- SwiftUI Pro 未安装、不可读取或用户未明确要求时，正常完成治理任务，不把外部 skill 变成隐藏依赖。

## 决策优先级

对实现和产品决策按以下顺序裁决：

1. 项目事实与业务契约；
2. 本治理 skill 的稳定不变量；
3. Apple 官方文档；
4. SwiftUI Pro 的通用建议。

这个顺序不允许本地偏好篡改平台事实。API availability、系统公开行为和 framework contract 以 Apple
官方文档为事实来源；项目可以在此基础上选择更严格的兼容、架构或体验要求。

## 使用场景

适合组合评审：

- 新增或重构复杂 SwiftUI 页面、组件、导航、Sheet 或状态流；
- 专门检查 deprecated API、Dynamic Type、VoiceOver、Reduce Motion 或只靠颜色表达状态；
- 排查 View invalidation、结构 identity、`body` 热路径、列表或滚动性能；
- 用户明确要求 `$swiftui-pro` 与本治理 skill 一起评审。

通常不需要组合：

- 只涉及 MBX、数据库 schema、文件格式、StoreKit、analytics、后端、环境隔离或发布配置；
- 无需治理判断的普通局部编辑；
- 外部专项规则不能改变决策的任务。

## 执行方式

1. 先由本治理 skill 确认 phase、capability、scope、最低系统和项目事实。
2. 只加载 SwiftUI Pro 自己的相关 reference，不默认执行其全量 checklist；本治理 skill 仍按主路由读取自己的
   reference。最终评审记录实际加载的外部 reference 文件，便于复核来源和升级影响。
3. 将外部 finding 逐项归类为：适用、需按项目事实改写、不适用。
4. 只有能证明 correctness、可访问性、性能、维护性或 API 生命周期风险的问题才进入最终 findings。
5. 验证仍由本治理 skill 和项目测试规则决定；外部风格建议不能降低最低系统、真实 journey 或多 target 验证。

## 必须过滤的通用假设

遇到以下建议时必须先核对项目事实，不得机械执行：

- 默认 iOS 26、Swift 6.2 或更新版本；
- 无条件用新 API 替换仍需支持 iOS 17/18 的实现；
- 原则性排斥 UIKit、Core Graphics、兼容适配层或既有 Observation 架构；
- 强制每个类型单独文件、禁止所有 `GeometryReader`、`onTapGesture`、GCD 或 UIKit renderer；
- 用纯风格统一替代已经通过业务语义和测试证明的实现；
- 用 unit test 取代必须由真实交互、最低系统、Extension 或完成态 renderer 证明的行为。

## 来源与维护

SwiftUI Pro 来源：`twostraws/SwiftUI-Agent-Skill`，MIT License。本 reference 已评估的基线是 `1.1.0`；
更新到其他版本前，重新检查其 `SKILL.md`、references、默认平台假设和 `agents/openai.yaml`。外部 skill
应保持显式调用；是否允许隐式触发由安装它的 Codex 客户端配置决定，不由本治理 skill 暗中改变。

在 Codex 中，显式调用策略属于 SwiftUI Pro 自己的运行时 manifest：
`${CODEX_HOME:-$HOME/.codex}/skills/swiftui-pro/agents/openai.yaml`。安装或升级后必须确认：

- `policy.allow_implicit_invocation` 为 `false`；
- 实际注册的 `swiftui-pro` 只有一个，且它的 `SKILL.md` 版本与已评估基线一致；
- 所有声明的 `references/*.md` 都能从该 `SKILL.md` 所在目录读取；
- 上游安装包如果携带嵌套、旧版或占位 skill，不得让它与根 skill 同名注册。
