# 长期可回放渲染 / 特效治理

用于 app 有动画、特效、导出、回放、用户生成内容、可保存视觉配置、长期打开历史内容、renderer registry 或自定义资源时。不要把具体粒子系统搬进通用项目，只沉淀治理原则。

## 触发时机

- 新增或修改动画/特效 renderer、导出格式、回放引擎、自定义资源、长期保存的视觉配置。
- 需要保证旧内容多年后仍能打开，或 release 后不能随意改参数语义。
- 出现多个 renderer：Core Animation、SpriteKit、Lottie、SwiftUI、视频、图片等。
- 完成态/回放态在 View remount、前后台恢复或分享导出时出现闪白、重复读取、错图或资源未准备 fatal。

## 检查内容

- 保存内容的真值是否来自 schema/manifest/resource catalog，而不是运行时对象或 UI 状态。
- renderer identity 是否显式：family、variant、scene role、renderer type、algorithm、version、compat policy。
- 参数真值和字节真值是否分开：procedural params、binary blob、external provenance 各有清楚职责。
- renderer 选择是否经过 registry/factory，不由业务层到处 switch。
- authoring preview 和 saved playback 是否走同一个 execution input/descriptor 边界。
- 是否区分 semantic/interaction-critical content（缺失后主体不可理解或不可操作）、visually
  substitutable resource（可用明确替代视觉）和 optional enhancement（可跳过装饰）；三类失败策略要显式。
- saved/completed surface 挂载前，mount-critical render input 是否已经形成明确终态，而不是 View 自己继续读文件。
- 同一 loading generation 的相关资源是否先局部准备，再以 immutable snapshot 原子发布。
- parent degradation、child renderer、离屏导出和 live surface 是否消费同一个 readiness/render truth。
- 热路径是否避免日志、字符串拼接、频繁查找、重复创建 heavy object。
- 私有 API 或审核敏感 renderer 是否有 release-safe 替代路径。

## 常见风险

- 保存时只存 UI 选择 ID，回放时依赖当前代码默认参数，导致多年后效果变样。
- 运行时参数散在 renderer 内部，没有版本合同。
- renderer 失败导致整个内容打不开。
- 不区分语义必需、可替代视觉和可选装饰，一律 fatal 或一律“跳过即可”，导致不必要阻断或静默缺失。
- 预览链路和正式回放链路分叉，发布前只测了预览。
- 上游 phase 已进入 completed/playback，关键 preview/texture/config 仍为 nil，getter 用 fatal 等待异步时序。
- readiness 已准备图片，但父级完整性检查或 child remount 又从 store 读取、解码或采样一次。
- 多个资源逐项 `@Published`，View 在半完成组合中挂载；旧 generation 迟到后覆盖当前内容。
- 测试只观察 `prepared` enum，没有证明真实 renderer branch/surface 已挂载。
- 高频 layout/render path 打日志，造成卡顿或非确定性渲染问题。
- 复用 renderer/layer 时污染旧状态。

## 推荐修复

- 建立 schema-first 的保存结构：身份、版本、参数、资源引用、字节载荷分层明确。
- 用 execution input / render plan / descriptor 作为 renderer 的唯一入口。
- registry 负责选择 renderer，definition 负责声明能力和版本，renderer 只执行。
- 为 authoring 与 saved playback 明确区分 resource policy：authoring 可以随选择变化异步解析；
  saved/completed playback 的 mount-critical resource 只消费 `.prepared / .notRequired / .unavailable`
  等终态输入；流式媒体等非首屏资源按自身生命周期管理。
- 由单一 preparation owner 读取、解码和派生资源；View remount 不得重新回源，terminal failure 使用稳定
  fallback 或 typed error，不能循环重试造成闪烁。
- semantic/interaction-critical 资源不可用时进入 typed terminal outcome；visually substitutable 资源使用
  能保持主体可读/可操作的稳定 fallback；optional enhancement 才可以局部跳过。
- generation 内所有关键 candidates 准备完成后一次发布；提交前再次验证 cancellation 和 owner token。
- parent capability/degradation check 必须承认同一 prepared input，不能在 child renderer 之前重新探测旧 I/O。
- 对长期内容采用 strict 兼容策略；确需迁移时写版本迁移和验证样例。
- 热路径日志只保留可开关诊断，默认 release 关闭。

## 最小验证

- 保存一份旧版本样例，升级后验证能读取、校验、回放、导出。
- 分别测试 authoring preview 和 saved playback。
- 分别让 semantic-critical、visually substitutable 和 optional enhancement 失败，验证 typed terminal、
  stable fallback 和局部跳过符合各自声明的产品契约。
- 用 counting store/provider 覆盖 opening preparation、live surface、View remount、前后台和离屏导出，
  证明同一 prepared bytes 不被重复读取/解码。
- 让旧 generation 在新内容开始后迟到返回，确认无法发布；观察者不能看到半完成资源组合。
- 测试实际 renderer 决策或 surface marker，而不是只断言上游 readiness enum。
- 对高频渲染路径做一次日志/分配/重复创建扫描。

## 明确不接受

- 长期保存内容依赖当前默认参数或当前 UI 状态。
- 业务层绕开 execution input 直接拼 renderer descriptor。
- 不区分语义必需、可替代视觉与可选装饰，统一 fatal 或统一静默跳过。
- 以 `preconditionFailure` 表达异步关键资源“应该已经准备好”。
- completed/saved View 在 mount、body 或父级 degradation check 中重新读取持久资源。
- 测试只证明 preparation state，没有证明 production renderer 实际消费该 state。
- release 热路径保留高频 debug 日志。
