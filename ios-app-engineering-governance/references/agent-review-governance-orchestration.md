# Agent 独立评审组合编排

用于 iOS 发布关键改动、线上事故修复、跨领域高风险治理，或用户明确要求独立评审、复审与裁决时。
本 reference 只负责 iOS 治理 skill 与 `$agent-review-governance` 的职责、优先级和组合边界，不复制通用评审链正文。

## 职责分工

- 本治理 skill 负责项目事实、业务契约、iOS 架构、Swift/SwiftUI 生命周期、持久化兼容、Apple 平台规则、
  StoreKit、隐私、环境、测试和发布风险。
- `$agent-review-governance` 负责选择评审强度、保持评审者独立、闭环 finding、组织 fresh review 和证据裁决。
- 项目自己的 `AGENTS.md`、测试说明和领域文档继续提供真实范围、发布状态、用户体量和验证命令。

通用评审 skill 未安装或不可读取时，继续完成本治理 skill 的领域检查并明确说明缺少独立编排能力；不要复制一份
可能漂移的临时评审规则，也不要把外部 skill 变成普通局部修改的隐藏依赖。

## 决策优先级

1. 已确认的项目事实、业务口径和用户可观察不变量；
2. 本治理 skill 与当前专项 reference 的 iOS 领域规则；
3. Apple 官方 API contract、availability 和 HIG 等平台事实；
4. 项目 build、test、兼容与真实 journey 证据；
5. 通用评审 skill 的流程建议和评审者推断。

`$agent-review-governance` 可以裁决相互冲突的评审主张，但不能用投票改变业务事实、降低 iOS 验证要求，或授权
原任务范围之外的写入、发布和外部操作。

## 使用方式

1. 先由本治理 skill 判断 phase、capability、scope、最低系统、发布状态和需要加载的专项 reference。
2. 将业务目标、不变量、原始 diff 和必要项目事实交给 `$agent-review-governance`；首轮独立评审不附带主线程的
   期望结论、怀疑位置或既有 reviewer 意见。
3. 评审 finding 先回到对应 iOS 领域规则核实。确认问题后由主实施线程修复，再按通用 skill 的 closure 与
   fresh-review 规则闭环。
4. 涉及页面、按钮、手势、系统弹窗、辅助功能或 Apple API 时，同时启用通用 skill 的 UX / platform specialist
   lane，并加载本治理 skill 对应的 SwiftUI、交互、兼容或 capability reference。
5. 最终完成标准同时受两侧约束：评审链满足停止条件，且项目要求的 build、test、最低系统、迁移兼容和真实
   journey 证据成立。

## 明确不接受

- 在本仓库复制通用 skill 的完整评审链，形成两个 source of truth。
- 因通用 reviewer 不熟悉 iOS 业务而机械实施其 finding。
- 以两轮“无问题”替代编译、测试、持久数据兼容或 Apple 平台验证。
- 普通文案、样式或机械修改无条件启动多 Agent 完整链。
