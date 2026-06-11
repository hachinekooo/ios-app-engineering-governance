# 能力：Backend API / Remote Config

仅当 iOS app 有后端 API、remote config、cloud service、hosted content 或 SDK endpoint 时读取。

## 触发时机

- 改动涉及 API base URL、endpoint 拼接、remote config、auth header、health check、SDK README 示例。
- iOS 项目依赖一个后端服务或后台管理系统。

## 检查内容

- 定位 API 配置：`.xcconfig`、Swift config、Info.plist、生成文件、package defaults、docs、tests。
- 确认 base URL 约定：root host 还是 `/api`、version prefix、path joining、trailing slash、SDK 是否自己拼接路径。
- 确认 Debug/TestFlight/App Store 是否按需使用独立 host、path、credential、data store、project ID。
- 检查 remote config 来源和 cache policy；除非有明确设计，否则 remote config 应从同一环境 API 派生。
- 如果 remote config 使用 Remote > Cache > Local 回退，确认 Cache/Local 仍属于同一环境；允许本环境内降级，不允许跨环境降级到 production。
- 检查 health endpoint 和 smoke-test 命令。
- 检查 client/server error mapping、auth headers、request ID、retry、mutating call 的 idempotency key。
- 检查 README/API 示例是否过期，或误写真实 production endpoint。

## 常见风险

- SDK 期待 service root，但 app 传入 `/api` root，导致路径重复或 version 丢失。
- remote config 指向 production，而 API 指向 staging。
- remote config cache 未按环境隔离，导致 TestFlight 读取 App Store/production 缓存。
- release build 静默 fallback 到 package 默认值。
- 后端旧 route 兼容无限期保留。
- public docs 出现真实私有服务地址。

## 推荐修复

- 建一个 endpoint contract table：environment、app build、base URL、API version、remote config URL、auth issuer、analytics/project。
- URL 拼接集中到一个 client 层，并加测试。
- package defaults 只做安全示例，不做 production truth。
- 为每个发布环境保留 health/smoke 检查。
- remote config 新增字段时，同步更新模型、本地默认值、远端 JSON 和版本号策略。

## 最小验证

- 单测覆盖代表性 endpoint 的 URL composition。
- 对目标环境调用 health/config smoke endpoint。
- 验证 remote config 缓存 key 或落盘路径包含环境维度，或有等价隔离机制。
- 检查 release-like build 配置，证明 test/staging 不会 fallback 到 production。

## 明确不接受

- 缺配置时 fallback 到 production。
- client 同时长期支持新旧 endpoint 风格。
- public example 出现真实内部服务 URL，除非项目明确闭源且策略允许。
