# 能力：App Store Connect / 审核 / 合规

用于 App Store 提审、TestFlight 外测、App Store Connect 元数据、权限文案、隐私问答、IAP 关联、出口合规或审核备注相关任务。它负责 App Store Connect 与审核合规事实；发布总编排读 `phase-release-review.md`，本地验证与 Git 证据读 `validation-and-git.md`。

## 触发时机

- 用户提到 App Store Connect、提审、review notes、privacy answers、Info.plist 权限文案、出口合规、销售地区、最低系统版本。
- 改动涉及相册、定位、Face ID、运动传感器、加密、IAP、analytics、登录、云服务或私有 API 风险。

## 检查内容

- `Info.plist` 权限文案是否覆盖实际用途，且与隐私政策和审核备注一致。
- App Store 隐私问答是否与实际 SDK、后端、analytics、账号、购买校验、导出/删除请求一致。
- 端侧使用的数据如果不离开设备，要在审核口径中说清楚；不要误填成服务端收集。
- IAP/subscription product 是否已关联当前版本，product count 和代码请求列表一致。
- 最低 iOS 版本、销售地区、价格、订阅说明、退款/恢复购买文案是否与代码和产品事实一致。
- 使用系统加密或本地加密时，检查出口合规回答和 `ITSAppUsesNonExemptEncryption` 口径。
- 使用可能触发审核风险的技术时，检查是否有降级方案，例如私有 API、动态下载代码、过度后台能力。
- App Store 文案、截图、release notes 不承诺未上线或仅 planning 的能力。

## 常见风险

- 权限文案说得太宽或太窄，和实际功能不一致。
- 有云账号、购买校验、analytics，却把隐私问答写成完全匿名。
- 定位只在端侧判断，但 App Store 隐私标签误填为收集 Location，导致审核误解。
- 代码请求多个 IAP product，但 App Store Connect 当前版本没有关联完整。
- 文案承诺 iOS 旧版本支持，但工程 deployment target 不支持。
- 使用私有 API 或审核敏感能力，没有 release-safe fallback。

## 推荐修复

- 以代码事实为准，反向校准 Info.plist、隐私政策、App Store Connect 和审核备注。
- 对每个权限写清：为什么请求、是否上传、是否只处理用户主动选择的数据。
- 对 IAP 建立“代码 product 列表 ↔ App Store Connect 当前版本关联”的核对表。
- 对审核敏感实现准备降级路径，并确保 release build 默认使用安全路径。

## 最小验证

- 人工核对 `Info.plist` 权限键、隐私政策、App Store Connect privacy answers。
- 核对 IAP product 列表和当前版本关联状态。
- 检查 release build 中不包含私有 API 默认路径或无 gate 的审核敏感路径。

## 明确不接受

- 为了省事把 App Store 隐私问答填得比实际采集更少。
- 在文案里承诺 planned 功能、未支持系统版本或未上架地区。
- 使用审核敏感能力但没有 release-safe fallback。
