# 能力：Cloud Identity / Session / Entitlements

用于 app 有 cloud user、login、session token、refresh token、device identity、server entitlement、share token 或 cloud access control 时。

## 触发时机

- 新增或修改登录、账号、token、cloudUserId、deviceId、权益快照、分享 token、云端访问控制。
- 用户提到 session、token、identity、entitlement、restore、cloud user。

## 检查内容

- 身份模型：local user、cloud user、device identity、anonymous identity、third-party identity，以及绑定关系。
- Token 存储范围：Keychain、UserDefaults、SQLite、memory-only、file cache、URL cache。
- issuer、audience、API host、cloud user ID、session ID、refresh token、entitlement snapshot、analytics identity 的环境隔离。
- TestFlight 与 App Store 如果共用 bundle id，Keychain/UserDefaults/SQLite 可能共享；所有云端绑定状态必须显式带 storage scope。
- logout、账号切换、环境切换时的 cleanup。
- token/share URL 在 logs、analytics、crash reports、pasteboard、screenshots、support exports 中的处理。
- 云端访问、购买、权益 snapshot 是否以 server-side source of truth 为准。
- 创建云资源的操作是否有 idempotency 和 conflict 规则。

## 常见风险

- test cloud user ID 被 production 服务复用。
- TestFlight 登录态、refresh token、entitlement cache 被 App Store 包复用。
- 环境切换后旧 refresh token 还在。
- entitlement snapshot cache 没有 environment/user 绑定。
- share token 或完整 share URL 出现在 logs/analytics。
- device identity 变成了意外的账号身份。

## 推荐修复

- 所有持久 identity/session key 按 environment 和 user namespace。
- 对 TestFlight/App Store 使用独立 storage scope，即使它们的 bundle id 相同。
- 集中实现 session cleanup，并在 logout、账号切换、环境切换时调用。
- 服务端只存 token hash 或安全引用；日志只输出 masked value 或 request ID。
- cloud entitlement 只认 backend-verified snapshot，不认本地推断。

## 最小验证

- 在 test 环境 login/logout 后切 production-like config，确认没有复用 test token、cloud user ID、queue、entitlement。
- 检查本地存储 key 是否有 environment scope。
- 验证 TestFlight 和 App Store 的 storage scope 不相同，或有等价隔离方案。
- 跑一次 expired/invalid token path，并确认 cleanup 生效。

## 明确不接受

- token/session 跨环境 fallback。
- 打印完整 token、share URL 或敏感用户标识。
- local restore/cache state 覆盖 backend entitlement truth。
