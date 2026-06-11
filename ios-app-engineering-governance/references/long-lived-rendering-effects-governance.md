# 长期可回放渲染 / 特效治理

用于 app 有动画、特效、导出、回放、用户生成内容、可保存视觉配置、长期打开历史内容、renderer registry 或自定义资源时。不要把具体粒子系统搬进通用项目，只沉淀治理原则。

## 触发时机

- 新增或修改动画/特效 renderer、导出格式、回放引擎、自定义资源、长期保存的视觉配置。
- 需要保证旧内容多年后仍能打开，或 release 后不能随意改参数语义。
- 出现多个 renderer：Core Animation、SpriteKit、Lottie、SwiftUI、视频、图片等。

## 检查内容

- 保存内容的真值是否来自 schema/manifest/resource catalog，而不是运行时对象或 UI 状态。
- renderer identity 是否显式：family、variant、scene role、renderer type、algorithm、version、compat policy。
- 参数真值和字节真值是否分开：procedural params、binary blob、external provenance 各有清楚职责。
- renderer 选择是否经过 registry/factory，不由业务层到处 switch。
- authoring preview 和 saved playback 是否走同一个 execution input/descriptor 边界。
- 单个特效/资源失败是否只跳过当前项，不阻断主体内容。
- 热路径是否避免日志、字符串拼接、频繁查找、重复创建 heavy object。
- 私有 API 或审核敏感 renderer 是否有 release-safe 替代路径。

## 常见风险

- 保存时只存 UI 选择 ID，回放时依赖当前代码默认参数，导致多年后效果变样。
- 运行时参数散在 renderer 内部，没有版本合同。
- renderer 失败导致整个内容打不开。
- 预览链路和正式回放链路分叉，发布前只测了预览。
- 高频 layout/render path 打日志，造成卡顿或非确定性渲染问题。
- 复用 renderer/layer 时污染旧状态。

## 推荐修复

- 建立 schema-first 的保存结构：身份、版本、参数、资源引用、字节载荷分层明确。
- 用 execution input / render plan / descriptor 作为 renderer 的唯一入口。
- registry 负责选择 renderer，definition 负责声明能力和版本，renderer 只执行。
- 对长期内容采用 strict 兼容策略；确需迁移时写版本迁移和验证样例。
- 热路径日志只保留可开关诊断，默认 release 关闭。

## 最小验证

- 保存一份旧版本样例，升级后验证能读取、校验、回放、导出。
- 分别测试 authoring preview 和 saved playback。
- 故意让一个特效/资源失败，确认主体内容仍可用且日志可诊断。
- 对高频渲染路径做一次日志/分配/重复创建扫描。

## 明确不接受

- 长期保存内容依赖当前默认参数或当前 UI 状态。
- 业务层绕开 execution input 直接拼 renderer descriptor。
- 单个 renderer 失败阻断主体内容。
- release 热路径保留高频 debug 日志。
