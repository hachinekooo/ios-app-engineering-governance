# 能力：StoreKit / IAP / Entitlements

用于 app 使用 StoreKit、in-app purchases、subscription、paid unlock、restore purchases、App Store Connect products 或 entitlement snapshot 时。

## 触发时机

- 新增或修改内购、订阅、权益、恢复购买、StoreKit 配置、本地 purchase debug 工具。
- 用户提到 IAP、StoreKit、subscription、restore、App Store Connect product。

## 检查内容

- Bundle ID、product ID 前缀、StoreKit configuration file、scheme Run options、App Store Connect product status、subscription group。
- Debug/sandbox/TestFlight/App Store transaction path 和 receipt/transaction verification path。
- 明确 Debug 口径：可以是真 StoreKit 代码跑 Xcode 本地 `.storekit` 假环境，也可以是 mock；必须写清楚，不要混用概念。
- local StoreKit state、App Store transaction、backend verification、cloud entitlement snapshot 的权威边界。
- restore purchases 在重装、换设备、logout/login、环境切换时的行为。
- 本地 cache：Keychain/UserDefaults/SQLite 中的 entitlement state 必须按 user 和 environment 隔离。
- UI 文案不能承诺未上线付费能力或未来云能力。
- 日志不能打印 transaction payload、signed data、account token、完整 receipt-like artifact。

## 常见风险

- product list 为空，因为 bundle ID/product ID/storekit file/scheme selection 不一致。
- 本地 `.storekit` 能跑，但 App Store Connect product 没 ready。
- App 直接用本地 transaction 解锁云端权益，没有 server verification。
- Debug 默认全解锁、手动改本地权益或 mock purchase 被误当成真实购买验证。
- Sandbox restore 污染 production user state。
- Debug purchase payload 页面混进 release。

## 推荐修复

- 本地 StoreKit config 只负责开发；App Store Connect 和 server verification 是独立 release gate。
- 明确 entitlement truth：纯本地 app 可以用本地 transaction；有云身份/云权益时应消费后端验证后的 snapshot。
- purchase cache 和 restore state 按 environment/user 隔离。
- 如果 StoreKit 配置容易踩坑，在项目 docs 中补一个短 troubleshooting checklist。
- 对本地 `.storekit` 调试单独验证 Bundle ID、product ID、文件是否加入 Xcode project、scheme 是否重新选择、模拟器缓存是否需要清理。

## 最小验证

- Debug 下本地 StoreKit product fetch 成功。
- 如果发布依赖，必须测试 sandbox/TestFlight purchase 或 restore path。
- 云端付费必须测试 backend verification 和 entitlement refresh。
- Release build 不包含 debug purchase inspection UI，除非有严格 gate。
- TestFlight/Archive 不依赖 Xcode 本地 `.storekit`，要按 Apple sandbox/真实 App Store Connect 状态验证。

## 明确不接受

- 本地 purchase success 直接授予永久云端权益。
- sandbox 和 production 的 product identifier 或 entitlement cache 混用。
- 认为 `.storekit` 文件存在就代表已生效；必须确认 scheme selection。
