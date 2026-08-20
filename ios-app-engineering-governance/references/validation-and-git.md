# 验证与 Git 策略

用于 release-impacting changes、新能力接入、公开交付、hotfix、最终 review。它负责可复核的 build/test/diff 证据与 Git 边界，不替代被改领域的生产规则或 App Store 合规判断。

## 触发时机

- 改动会影响发布、配置、登录、付费、API、analytics、push、隐私或 secrets。
- 用户要求提交、发布、上线前检查、PR review、hotfix。

## 检查内容

- 从 `AGENTS.md`、README、scripts、package files、Xcode schemes、CI 中找到权威 build/test 命令。
- iOS 项目优先使用适合当前 scheme/destination 的 `xcodebuild build` 或 `xcodebuild test`。
- 跑 iOS 验证前先识别本机可用 Simulator runtime 和 devices；destination 不能靠记忆或猜测。
- 按 AGENTS.md 的 simulator strategy 选择 primary/secondary runtime；缺失 runtime 要记录为未覆盖，不要降级成“已验证”。
- Swift Package 改动优先跑 package-local tests。
- 后端/API 依赖改动至少跑能证明 iOS contract 的最小 smoke test。
- docs/config-only 改动用匹配风险的验证：secret scan、endpoint grep、config inspection。
- staging/commit 前查看 `git status` 和 `git diff`；不要 revert 用户无关改动。
- release-critical commit message 应说明修复的风险和验证方式。
- 若项目 `AGENTS.md` 没有另行规定，提交消息使用 `【领域-动作】具体说明`；领域和动作优先从 `agents-template-ios.md` 的 Git Commit Policy 白名单选择。
- 白名单不够用且确有必要时，先把新的领域/动作补进项目 `AGENTS.md` 的 Git Commit Policy，再使用。

## 常见风险

- Debug build 通过，但 release config 错。
- 验证命令没有覆盖实际改动的 target/package。
- 本机只有少数 runtime，却在总结中声称覆盖了全部支持 iOS 版本。
- 只在最新 target runtime 跑过，却没有说明旧系统兼容验证被推迟或不可跑。
- generated files、local logs、debug screenshots、临时脚本混入 commit。
- hotfix 混入无关重构。
- 文档说已验证，但没有命令或证据支撑。
- Agent 不更新 `AGENTS.md` 白名单就临时发明 commit 前缀，导致同一类改动出现多种命名。

## 推荐修复

- 验证深度按风险定：release/auth/payment/privacy 要深，docs-only 可聚焦。
- final report 或 PR summary 记录准确命令和结果。
- 可行时拆开无关改动。
- App Store Connect/TestFlight 无法自动覆盖时，写明 manual smoke steps。
- commit message 优先使用中文短句；新增分类必须先进入项目 `AGENTS.md` 白名单。
- 不要为了“专业”回退到 English Conventional Commit 或混用英文动词。

## 最小验证

- 执行相关 build/test/smoke 命令，或明确说明无法执行的原因。
- iOS 验证报告列出实际 scheme、destination、iOS runtime、设备名和结果。
- 检查 `git status`。
- 提交前检查 commit message 是否匹配项目约定；没有约定时使用 `【领域-动作】具体说明`。
- 若使用了新增领域/动作，确认项目 `AGENTS.md` 已先记录该词。
- 完成已加载 capability reference 中的风险专项验证。

## 明确不接受

- release-critical code 只说 “looks fine”。
- staging 与 skill 输出无关的文件。
- 未经用户明确要求，用 reset/rewrite history 清理工作区。
- 没有项目约定时随意使用 `feat/fix/refactor/polish` 等英文格式。
- 不更新 `AGENTS.md` 就直接使用白名单外的新领域/动作。
