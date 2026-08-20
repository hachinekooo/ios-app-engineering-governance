# 项目事实与 AGENTS.md 约束

用于项目事实缺失、Agent 需要判断环境、能力、可见性或验证方式，或多次出现同类误判时。它负责决定哪些事实需要核实和沉淀，不负责提供完整文件模板；需要生成结构时再读 `agents-template-ios.md`。目标是补最小事实，不写长文档。

## 触发时机

- `AGENTS.md` 不存在，或没有写清 visibility、build/test 命令、环境策略、能力边界。
- 新项目启动时需要建立第一版硬约束和大方向约束。
- Agent 无法判断项目是否有后端、IAP、analytics、push、remote config、开源/闭源边界。
- 同一项目反复出现环境串用、Debug/Release 误判、验证命令猜错、文档承诺不一致。

## 建议写入的最小事实

- 项目类型：iOS app、Swift package、SDK、widget/extension、demo。
- 项目可见性：closed-source、open-source、mixed、public-demo 或 unknown。
- 上线状态：prelaunch、TestFlight-only、App Store released、maintenance。
- 目标系统版本：最低 iOS 版本、最高/当前设计语言版本、各版本 UI fallback 口径。
- 能力清单：backend/API、remote config、StoreKit/IAP、analytics/crash、push、cloud identity 是否存在。
- 环境映射：Debug、TestFlight、App Store 分别对应哪个 backend/API environment。
- 本地存储隔离：Keychain/UserDefaults/SQLite/cache/analytics queue 是否需要 environment scope。
- 构建/测试命令：权威 scheme、destination、package test、release-like build 命令。
- 敏感信息边界：真实 endpoint、token、project ID、服务器路径、App Store Connect 细节放哪里，哪些不能公开。
- 文档权威层级：代码、产品文档、运维文档、AGENTS 发生冲突时谁优先。
- prelaunch clean implementation policy：未上线前是否允许删除旧实现、是否拒绝兼容旧口径。

## 常见风险

- 通用 skill 写入项目真实事实，导致后续复用泄露或误导。
- `AGENTS.md` 写成教程，太长导致 Agent 不读重点。
- 项目事实只存在聊天记录里，新会话无法继承。
- 构建/测试命令过期，release 前验证失真。

## 推荐修复

- 在项目根 `AGENTS.md` 写短小事实；把详细设计、运营口径、部署细节放项目 docs 或私有 docs。
- 对 unknown 事实明确标注 unknown，并要求 Agent 先问，不要猜。
- 每次修正重大边界误判后，回补一条稳定规则。

## 最小验证

- 新会话只读 `AGENTS.md` 和相关 docs 后，能判断 phase、capability、visibility 和验证命令。
- `AGENTS.md` 不包含真实 secret、临时 token、个人路径或不可公开运维细节。
- 项目事实与代码配置、README、CI、release docs 没有明显冲突。

## 明确不接受

- 把项目真实 endpoint、token、App Store Connect 私有细节写进通用 skill。
- `AGENTS.md` 缺失关键事实时继续按经验猜。
- 用长篇项目教程替代短小硬约束。
