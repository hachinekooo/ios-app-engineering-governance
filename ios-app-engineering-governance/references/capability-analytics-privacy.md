# 能力：Analytics / Privacy / Logs

用于 app 使用 analytics、crash reporting、event queue、diagnostics、privacy manifest、user tracking 或敏感日志时。

## 触发时机

- 新增或修改埋点、crash SDK、日志、诊断导出、隐私声明、事件队列、用户标识。
- 用户提到 analytics、event queue、privacy、ATT、crash、log redaction。

## 检查内容

- 定位 analytics config、project ID、endpoint、region routing、debug mode、offline queue key、provider setup timing。
- 确保 event queue 按 environment 和 project 隔离；TestFlight 和 App Store 数据不能误混。
- 检查 user/session/device identifier 在 logout、环境切换、重装、账号切换时如何重置。
- 检查 logs 和 analytics payload 是否包含 token、share URL、email、phone、push token、transaction payload、精确文件路径、消息内容。
- 检查 `PrivacyInfo.xcprivacy`、App Store privacy answers、ATT/consent 需求和 SDK 行为是否一致。
- 检查 crash/diagnostic export 路径，以及用户是否主动同意上传。
- 修复泄露后，要检查旧 logs 和旧 persisted queue。

## 常见风险

- offline queue key 没包含 environment/project，导致 test/prod 事件混合。
- provider setup 太早，在 consent/config 未确定前就 identify 或注册设备。
- app log 脱敏了，但 access log 或 analytics 里仍有完整 tokenized URL。
- privacy manifest 写得比 SDK 实际采集少。
- 修复后旧队列继续上传泄露 identifier。

## 推荐修复

- 在 logging boundary 做结构化 redaction，不靠每个调用点自觉。
- queue/storage key 按 region、project、environment、user 隔离。
- provider setup 等 config 和 consent 明确后再执行。
- 改隐私行为时补旧 queue/log cleanup 或 migration。

## 最小验证

- 制造一条敏感测试事件/请求，检查 app logs、analytics payload、crash metadata、persisted queue。
- 验证 queued/uploaded event 里有正确 environment/project 标记。
- 确认 privacy manifest 和 App Store privacy answers 与实际 SDK/payload 匹配。

## 明确不接受

- “只是 debug log 泄露”，如果 debug log 可能进入 TestFlight 或被导出。
- 只修未来日志，旧泄露 queue/log 不处理。
- analytics test 配置缺失时 fallback 到 production project。
