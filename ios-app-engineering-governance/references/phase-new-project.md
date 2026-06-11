# 阶段：新 iOS 项目启动

用于新项目刚开始、工程约束还没固化、或准备建立第一版架构边界时。目标不是做完整上线审计，而是提前把风险边界定清楚。

## 触发时机

- 新建 iOS app、Swift package、示例工程或 SDK repo。
- 第一次设计环境、bundle ID、能力开关、发布路径。
- 项目还没有 `AGENTS.md`，或 `AGENTS.md` 没写清项目事实。

## 检查内容

- 确认目标平台、bundle ID 规划、App Groups、Keychain Groups、push/IAP capabilities、隐私需求和分发路径。
- 提前命名环境：Debug、local、staging/test、TestFlight、App Store、production。
- 明确是否会有后端/API、remote config、cloud identity、IAP、analytics、crash reporting、push、公开仓库。
- 检查 `AGENTS.md` 是否记录项目可见性、构建/测试命令、环境策略、敏感文档位置。
- 如果 `AGENTS.md` 不存在，建议补最小项目事实，而不是把事实塞进通用 skill。
- 选择配置归属：`.xcconfig`、build settings、生成配置、或 typed Swift config。避免散落常量。
- 明确 secrets 放哪里：本地 ignored files、CI secrets、Xcode build settings，或按环境注入。
- 如果计划使用 StoreKit，尽早规划 product ID 和 bundle ID 的命名关系。
- 如果可能公开发布，尽早拆开 public docs 和 private ops docs。

## 常见风险

- 把 release readiness 拖到上线前最后一周才做。
- 暂时写入 production endpoint，后来忘记拆。
- README 示例变成真实配置来源。
- bundle/product ID 命名模糊，后面卡住 StoreKit 或 App Store Connect。
- 没写清 repo 是 public、private、mixed 还是 unknown。
- 缺少 build/test/release 命令，导致后续 Agent 每次临时猜。

## 推荐修复

- 缺少项目事实时，补一小段 `AGENTS.md`。
- `AGENTS.md` 只写稳定事实和硬约束，不写长教程；详细设计仍放项目 docs。
- 建立单一环境枚举或配置源，让 API、analytics、push、IAP、logging、feature flags 都从这里派生。
- 公开示例使用 placeholder；私有部署事实放私有文档。
- 项目还小时就建立最小 build/smoke 命令。

## 最小验证

- fresh checkout 能在没有 production secrets 的情况下构建 Debug。
- 阅读项目文档能判断 visibility 和主要 capability。
- Debug 与 Release/TestFlight 的关键配置可以被检查或打印，且不含 secret。

## 明确不接受

- “先用 production，后面再补 test。”
- “开不开源以后再说”，但没有任何 `AGENTS.md` 说明。
- 在 SDK 默认值或示例配置里硬编码 production。
