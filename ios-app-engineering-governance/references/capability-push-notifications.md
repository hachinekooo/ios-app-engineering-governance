# 能力：Push Notifications / APNs

用于 app 使用 APNs、通知权限、device token、server-side push、notification extension 或 App Groups 时。

## 触发时机

- 新增或修改 push、通知 extension、App Groups、device token 注册、通知 deep link。
- 用户提到 APNs、push token、notification、notification extension。

## 检查内容

- Entitlements、provisioning profile、bundle ID、APNs environment、topic、App Groups、notification extension target。
- Device token registration endpoint，以及 token storage 是否按 APNs sandbox/production 和 app environment 隔离。
- 用户授权流程、notification category、deep link、payload handling。
- 如果服务端发送 push，检查 backend credential separation。
- logs/analytics 不得暴露完整 APNs token 或外部联系方式。
- logout、账号切换、环境切换、重装时 token 如何失效或重新绑定。

## 常见风险

- sandbox token 发给 production sender，或 production token 发给 test backend。
- notification extension 的 entitlements/App Group 和主 app 不一致。
- 把 push token 当成稳定用户身份。
- token 或目标地址进入 logs、analytics、support export。

## 推荐修复

- 保存 token metadata：APNs environment、bundle ID/topic、app environment、user binding、update time。
- 诊断只保存 irreversible hash（不可逆摘要）和 masked display（脱敏展示）。
- 为每个使用 push 的环境加 registration smoke test。
- server push credentials 不放 iOS repo。

## 最小验证

- 检查 app 和 extension 的 entitlements/provisioning。
- 在 release-like build 注册 token，并检查 environment labels。
- 如果有 backend push，走一次目标环境测试通知。

## 明确不接受

- sandbox/production 复用 token。
- 打印完整 APNs token。
- 看到通知权限弹窗就认为 push 已 ready。
