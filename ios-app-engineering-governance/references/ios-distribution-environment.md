# iOS 分发环境识别

用于区分 Debug、TestFlight、App Store，以及把安装来源映射到后端 API 环境、本地存储隔离域、analytics 项目和 release gate。

## 触发时机

- 用户提到 TestFlight、App Store、Release build、Archive、receipt、sandboxReceipt、环境隔离。
- 代码只用 `#if DEBUG`、scheme 或 build configuration 判断所有环境。
- 项目有后端、analytics、IAP、cloud identity、push 或 remote config。

## 检查内容

- 区分两个概念：distribution environment（安装来源）和 backend/API environment（业务服务槽位）。
- Debug 通常来自 Xcode；TestFlight 可通过 sandbox receipt 或等价机制识别；App Store 是正式分发。
- 建立明确映射：Debug -> development，TestFlight -> test/staging，App Store -> production。
- 检查 TestFlight 和 App Store 是否共用 bundle id；如果共用，Keychain/UserDefaults/SQLite/cache 可能共享。
- 检查所有持久化状态是否带 storage scope：session、refresh token、cloud user ID、entitlement snapshot、analytics queue、push token、remote config cache。
- 检查 release build 中是否仍允许 Debug override、mock provider 或本地 endpoint override。

## 常见风险

- 只用 `#if DEBUG`，导致 TestFlight 和 App Store 都被当成 production。
- TestFlight 包连接 production 后端或 production analytics project。
- TestFlight 登录态被 App Store 包复用。
- remote config cache、analytics queue、entitlement snapshot 没有环境隔离。
- Debug override 在 Archive/TestFlight 中仍可生效。

## 推荐修复

- 建立独立的 distribution environment service，不让业务层直接读 receipt 路径。
- 建立 backend/API environment enum，并集中维护 distribution -> backend 的映射。
- 所有持久化 key 加入 storage scope，至少覆盖 development/test/production。
- Debug override 只在 `#if DEBUG` 内编译，Release/TestFlight 不应保留可用户触发的 override。

## 最小验证

- 在 Debug、TestFlight-like、App Store-like 三种场景打印或检查 environment report，不包含 secret。
- 验证 TestFlight 和 App Store 的 API host、analytics project、storage scope 不串。
- 检查本地存储 key 和 queue key 是否包含环境维度。

## 明确不接受

- 用 `#if DEBUG else production` 覆盖全部发布场景。
- TestFlight 缺配置时直接走 production。
- TestFlight/App Store 共用云身份、token、analytics queue 或权益缓存。
