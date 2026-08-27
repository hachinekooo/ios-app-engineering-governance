# iOS 应用工程治理 Skill

[English README](README.md)

这是一个面向 Codex 的 iOS 工程治理 skill，用于辅助检查 iOS 项目的工程质量、用户可见文案与反馈、发布风险、SwiftUI 性能问题、隐私边界、能力接入和公开交付风险。

它不是某个具体 App 的项目文档，而是一组可复用的 Agent 工作规则和 reference。Codex 会先读取 `SKILL.md`，再按任务需要加载对应 reference，避免一次性把所有上下文塞满。

## 覆盖范围

- iOS 项目启动、`AGENTS.md` 项目事实、工程约束
- Clean Architecture、MVVM、Swift 类型边界、Protocol、Persistence 模型
- SwiftUI 组件治理、导航性能排查、AttributeGraph、大型 View、`AnyView`、类型擦除
- 用户可见文案、本地化/国际化、Locale/格式化边界、时间与时区语义、错误恢复和辅助功能表达
- 画布元素变换手势、识别器协调、命中测试、响应链和跨 iOS 版本文本输入焦点
- 基于风险的 TDD、测试分层、Swift Testing 标签、共享 Test Plan、XCUITest 冒烟和发布关键交互矩阵
- iOS 版本兼容适配层、Simulator runtime 验证策略
- StoreKit、后端 API、analytics、push、cloud identity、privacy、release gate
- TestFlight / App Store 发布前检查
- 开源、公开交付、secrets 和敏感边界检查

## 安装

克隆仓库后，把 skill 包复制到 Codex skills 目录：

```bash
git clone git@github.com:hachinekooo/ios-app-engineering-governance.git
mkdir -p ~/.codex/skills
cp -R ios-app-engineering-governance/ios-app-engineering-governance ~/.codex/skills/
```

也可以使用同步脚本：

```bash
./scripts/sync-to-local.sh
```

脚本默认使用 `${CODEX_HOME:-$HOME/.codex}`。它适用于 macOS、Linux、WSL 或 Git Bash。Windows 原生 PowerShell 用户可以使用 WSL/Git Bash，或手动复制到 `%USERPROFILE%\.codex\skills\ios-app-engineering-governance`。

## 使用方式

可以这样要求 Codex 使用这个 skill：

```text
Use $ios-app-engineering-governance to review this iOS app before release.
```

```text
Use $ios-app-engineering-governance to check SwiftUI navigation performance and simulator validation risk.
```

```text
Use $ios-app-engineering-governance to prepare this iOS repository for public handoff.
```

## 目录结构

```text
ios-app-engineering-governance/
├── SKILL.md
├── agents/openai.yaml
└── references/*.md
```

`SKILL.md` 保持精简，只负责工作流和 reference 路由。具体治理规则放在 `references/` 中，Codex 按任务需要读取。

## 可选的 SwiftUI Pro 专项评审

用户明确要求外部 SwiftUI 专项规则提供第二意见时，本 skill 可以与
[SwiftUI Pro](https://github.com/twostraws/SwiftUI-Agent-Skill) 组合使用。本治理 skill 继续负责项目事实、
业务契约、架构、兼容、持久化、测试和发布风险；SwiftUI Pro 只补充 API、View、状态流、性能和辅助功能建议。

在 Codex 中，应修改已安装 SwiftUI Pro 的运行时配置
`${CODEX_HOME:-$HOME/.codex}/skills/swiftui-pro/agents/openai.yaml`，将它设为仅显式调用：

```yaml
policy:
  allow_implicit_invocation: false
```

安装或升级后，还要确认 Codex 只注册了一个 `swiftui-pro`，它的 `SKILL.md` 版本与已评估版本一致，
声明的 reference 是真实可读文件，而不是嵌套的旧版占位入口。当前已评估的上游基线是 SwiftUI Pro
`1.1.0`。优先级、适用性过滤和升级检查见
[`swiftui-specialist-review-orchestration.md`](ios-app-engineering-governance/references/swiftui-specialist-review-orchestration.md)。

## 可选的独立评审治理

发布关键改动、生产事故、跨领域治理，或用户明确要求多 Agent 评审链时，本 skill 可以与
[`agent-review-governance`](https://github.com/hachinekooo/agent-review-governance) 组合。外部 skill 负责评审者独立性、
finding 闭环、全新评审者复查和证据裁决；本 iOS skill 继续负责项目事实、业务契约、Apple 平台规则、持久化兼容、
测试和发布证据。组合边界见
[`agent-review-governance-orchestration.md`](ios-app-engineering-governance/references/agent-review-governance-orchestration.md)。

## 维护流程

这个仓库是长期 source of truth（权威来源）。

如果先在仓库里修改 skill，改完后同步到本地 Codex runtime：

```bash
./scripts/sync-to-local.sh
```

如果 Codex 先改了本地 runtime 目录，需要先同步回仓库，再提交推送：

```bash
./scripts/sync-from-local.sh
git status
git add .
git commit -m "Update skill"
git push
```

详细维护规则见 [AGENTS.md](AGENTS.md)。

## 公开安全

这个 skill 应保持通用、可复用，不应包含真实 endpoint、token、project ID、内部 repo 名、App Store Connect 私有信息或某个项目的一次性事故细节。

发布前可以用下面的命令做一次基础扫描：

```bash
rg -n "token|secret|password|private key|endpoint|project ID|App Store Connect|internal repo" .
```

## License

MIT License. See [LICENSE](LICENSE).

## 支持维护

如果这个 skill 对你的 iOS 工程治理、发布检查或 SwiftUI 排查工作有帮助，可以支持它的持续维护。

### 海外

- PayPal: [paypal.me/hachinekooo](https://paypal.me/hachinekooo)
- Email: [hachineko@yeah.net](mailto:hachineko@yeah.net)

### 中国大陆

可以通过微信或支付宝支持维护，也可以扫码添加微信联系。

<table>
  <tr>
    <td align="center">
      <img src="img/wechat-pay.jpg" width="220" alt="微信支付二维码"><br>
      微信支付
    </td>
    <td align="center">
      <img src="img/alipay.jpg" width="220" alt="支付宝二维码"><br>
      支付宝
    </td>
    <td align="center">
      <img src="img/wechat-qr.jpg" width="220" alt="微信联系二维码"><br>
      微信联系
    </td>
  </tr>
</table>
