# 阶段：接入新的高风险能力

用于接入 StoreKit/IAP、后端 API、analytics、push、remote config、cloud identity、crash reporting、公开分发等能力之前。它负责接入顺序和跨领域边界，不替代对应 capability reference 的专项实现与验证规则。

## 触发时机

- 新增会跨环境、跨账号、跨服务或涉及隐私/付费的能力。
- 新增本地持久化状态，例如 Keychain、UserDefaults、SQLite、file cache、analytics queue。
- 新增 App Store Connect、Apple Developer、server-side verification 或 CI 配置依赖。

## 检查内容

- 识别能力会触达哪些环境，以及每个环境是否有独立 config、credentials、storage、test data。
- 识别实现前需要的 App Store Connect、Apple Developer、后端、CI、文档工作。
- 检查是否会写入持久状态：Keychain、UserDefaults、SQLite、文件缓存、analytics queue、URL cache。
- 检查是否引入 user identifier、token、purchase fact、device token、privacy disclosure。
- 检查该能力在 Debug/TestFlight/App Store 中是启用、禁用、mock，还是单独配置。
- 检查文档是否区分 current release promise（当前承诺）和 future planning（未来规划）。

## 常见风险

- 功能代码先写完，环境边界后补。
- 先接 production-only 服务，承诺以后再拆 test/staging。
- debug credentials 或 sandbox product 泄漏到 release build。
- 接入 analytics/crash 但没有隐私和日志审查。
- 项目 visibility 不明确就开始写 public README。

## 推荐修复

- 如果边界会影响未来开发，在 `AGENTS.md` 或项目 docs 中写一条短 decision note。
- 先加 typed config 和测试，再接真实 credential。
- 按环境隔离本地 storage key、queue key、session key。
- cloud-facing identity、purchase、entitlement snapshot 以服务端验证结果为事实来源。

## 最小验证

- 能展示 Debug 和目标 release 环境的关键配置。
- 至少跑通一个 local/mock smoke path，且不依赖 production credential。
- 文档明确该能力是 active、planned 还是 private。

## 明确不接受

- test/staging 配置缺失时 fallback 到 production。
- 用本地 purchase state 当永久云端权益。
- 新增 identifier/token 流程但没有 storage 和 log 规则。
