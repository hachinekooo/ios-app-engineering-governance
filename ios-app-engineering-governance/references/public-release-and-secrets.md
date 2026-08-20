# 公开发布与 Secrets

仅当 visibility 已确认是 `open-source`、`mixed`、`public-demo`、external delivery、SDK/sample release，或用户明确要求 public cleanup 时读取。它负责分类后的公开清理，不负责推断项目 visibility。闭源项目仍做通用 secrets 检查，但不默认改写 public docs。

## 触发时机

- 用户要求开源、发布 SDK、整理公开 README、客户交付、demo repo、外部共享。
- 项目被判断为 open-source、mixed 或 public-demo。

## 检查内容

- Secrets：token、API key、signing credential、password、private key、webhook URL、DSN、certificate、provisioning material。
- iOS 文件：`.xcconfig`、`Info.plist`、entitlements、`GoogleService-Info.plist`、StoreKit config、sample config、build scripts、CI files。
- 文档：README、AGENTS、screenshots、support docs、deployment docs、examples、复制出来的 logs、test accounts。
- 代码：hardcoded domain、project ID、database name、bucket name、internal repo name、private server path。
- Git hygiene：ignored local files、generated debug payloads、local logs、export archives。
- App Store Connect：不要暴露非公开 team ID、账号细节、私有 product plan、review notes。

## 常见风险

- example config 使用真实 production value。
- public README 解释私有部署拓扑。
- 截图暴露内部 URL、账号邮箱、build number、analytics dashboard。
- StoreKit 或 analytics 示例包含真实 product/project ID，但项目期望公开。
- 旧 logs 或 test exports 留在 repo。

## 推荐修复

- 公开示例替换为 placeholder，并说明格式。
- 私有运维事实移动到明确标记 private 的文档。
- 提供不含真实 secret 的 `.env.example` 或 sample `.xcconfig`。
- 结合 secret scanner 和项目专属 `rg` 关键词搜索。

## 最小验证

- 搜索已知敏感名称和通用 secret pattern。
- 人工检查 public-facing docs 和 screenshots。
- fresh checkout 仍能用 placeholder/sample config 构建，或有清楚本地设置说明。

## 明确不接受

- “这个 token 已经过期了”所以可以公开。
- “真实域名有权限保护”所以可以公开；除非项目 policy 明确允许。
- public examples 可能误打 production。
