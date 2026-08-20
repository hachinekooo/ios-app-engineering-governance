# 项目可见性与边界

用于开源、公开交付、SDK/demo 发布、README 清理、敏感边界判断，或 visibility 不明确且会影响检查结论时。它只负责分类与确定边界；确认需要公开清理后，再读 `public-release-and-secrets.md` 执行检查。

## 分类

- `open-source`：准备公开源码。
- `closed-source`：闭源业务代码；public cleanup 只在用户要求时做。
- `mixed`：部分代码/文档公开，运维、后端、生产事实、私有文档闭源。
- `public-demo`：demo/sample 公开，生产系统仍私有。
- `unknown`：证据不足。不要猜。

## 证据来源

- 用户明确说明。
- `AGENTS.md`、`README`、`LICENSE`、`CONTRIBUTING`、`SECURITY`、package metadata。
- Git remote 形态和公开文档意图。
- 文档词汇：open-source、SDK、demo、public、client handoff、internal、private、operations。
- 是否出现私有部署文档、真实服务地址、内部项目名、服务器路径。

## AGENTS.md 最小补充

如果 visibility 不明确且影响工作，问一个简短问题，或建议补一条。

闭源项目：

```markdown
## Project Visibility

This repository is closed-source unless explicitly stated otherwise. Do not prepare public README content, public examples, or open-source cleanup unless requested. Still check for hardcoded secrets, unsafe production config, and release-package leaks.
```

开源项目：

```markdown
## Project Visibility

This repository is intended for public open-source release. Do not include private server addresses, real tokens, internal project names, private deployment paths, non-public App Store Connect details, or private operational procedures.
```

混合项目：

```markdown
## Project Visibility

This repository has public client-facing code or docs, while backend deployment, production operations, credentials, and internal service topology remain private. Public docs must use placeholders for URLs, tokens, project IDs, database names, and infrastructure paths.
```

## 常见风险

- 把闭源 app 当成开源项目，过度替换内部文档。
- 把 unknown repo 当成可以发布。
- 因为 open-source cleanup 过度删除私有 repo 中有用的运维事实。
- public README 带真实 endpoint、project ID、截图、App Store Connect 细节。

## 最小验证

- 输出 visibility classification、confidence 和 evidence。
- unknown 时说明缺少哪个项目事实。
- 只有 open-source、mixed、public-demo、external delivery 或用户明确要求时，才加载 public cleanup reference。

## 明确不接受

- 因为有 README 就假设 public。
- 因为没有 LICENSE 就假设 private。
- 因为项目 closed-source 就跳过所有 secret 检查。
