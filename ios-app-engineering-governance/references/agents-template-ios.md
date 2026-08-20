# iOS 项目 AGENTS.md 模板

用于新项目初期创建项目根 `AGENTS.md`，或现有项目缺少关键硬约束时。它负责提供结构，不负责替项目推断事实；事实选择与核实先读 `project-facts-and-agents.md`。模板要短，只写稳定事实和 Agent 必须遵守的方向。

## 使用方式

- 只填项目真实事实，不确定就写 `unknown`，并要求 Agent 先问。
- 不写真实 secret、临时 token、个人路径、不可公开运维细节。
- 不把详细架构教程塞进 `AGENTS.md`；长文档放 `docs/` 或私有文档。

## 模板

```markdown
# AGENTS.md

## Language

- 项目协作以中文为主，必要技术词保留英文。
- 代码注释使用中文，密度适中，解释边界和原因，不复述代码。

## Project Facts

- Project type: iOS app / Swift package / SDK / demo / unknown
- Visibility: closed-source / open-source / mixed / public-demo / unknown
- Release status: prelaunch / TestFlight-only / App Store released / maintenance / unknown
- Minimum iOS version:
- Design language by OS version:
- Main app targets:
- Extension/widget targets:

## Capabilities

- Backend/API: yes / no / unknown
- Remote config: yes / no / unknown
- StoreKit/IAP: yes / no / unknown
- Analytics/crash reporting: yes / no / unknown
- Push/APNs: yes / no / unknown
- Cloud identity/session/token: yes / no / unknown
- Public release or SDK handoff: yes / no / unknown

## Environment Policy

- Debug maps to:
- TestFlight maps to:
- App Store maps to:
- Missing test/staging config must not fallback to production.
- Keychain/UserDefaults/SQLite/cache/analytics queue must use environment scope when storing cloud-bound state.

## Implementation Policy

- Prelaunch projects should prefer clean best-practice implementation over legacy compatibility.
- Do not keep temporary fallback, workaround, or transition code unless there is a dated removal plan.
- Respect supported iOS version compatibility even during clean refactors.
- Use type system and protocols for boundaries; avoid stringly typed agreements.
- Keep state in containers and behavior in submodules.
- User-facing strings must be localized.

## Validation

- Build command:
- Test command:
- Simulator strategy:
  - Primary runtime:
  - Secondary runtime:
  - Required device families:
  - If a runtime is missing:
  - When latest-only validation is acceptable:
  - When lowest-supported validation is required:
- Release-like validation:
- StoreKit validation:
- App Store Connect / privacy validation:

## Git Commit Policy

- Commit message format: `【领域-动作】具体说明`
- Use Chinese wording. Keep the message short and concrete.
- Allowed fields:
  - `工程`：工程结构、构建、依赖、通用基础设施。
  - `功能`：新增或完善用户可见能力。
  - `修复`：bug fix、异常行为、崩溃、错位、状态错误。
  - `配置`：环境、endpoint、scheme、build settings、remote config。
  - `架构`：分层、Protocol、DI、模块边界、长期结构调整。
  - `UI`：界面布局、组件、视觉、交互。
  - `数据`：数据库、迁移、缓存、文件、导入导出。
  - `隐私`：隐私声明、日志脱敏、用户数据边界。
  - `合规`：App Store 审核、版权、权限说明、法务风险。
  - `购买`：StoreKit、IAP、订阅、权益。
  - `权限`：系统权限、账号权限、访问控制。
  - `体验`：提示文案、流程顺滑度、错误提示、空态。
  - `测试`：测试、mock、fixture、验证脚本。
  - `文档`：README、AGENTS、运维/发布说明。
- Allowed actions: `新增`、`修复`、`优化`、`调整`、`统一`、`补充`、`移除`、`隔离`、`对齐`、`收口`、`验证`。
- Examples:
  - `【配置-环境隔离】隔离 TestFlight 与 App Store 会话`
  - `【购买-修复】修复订阅权益刷新时机`
  - `【隐私-补充】补充用户内容数据声明`
  - `【UI-优化】优化 iPad 表单布局`
- Prefer the allowed field/action words above.
- If the scope is genuinely not covered, Agent may add a new field/action to this `AGENTS.md` policy first, then use it.
- New field/action words must be stable project vocabulary, not one-off wording for a single commit.
- Do not casually return to English Conventional Commit style such as `feat/fix/refactor/polish`.

## Sensitive Boundaries

- Real endpoints, tokens, project IDs, server paths, App Store Connect private details, and production operation notes must not be added to public docs.
- Private operational facts live in:
```

## 最小验证

- 新会话读取该文件后，能判断项目可见性、上线状态、能力清单、环境映射和验证命令。
- 所有 `unknown` 项都有“先问再做”的约束。
- Agent 能根据 Git Commit Policy 生成稳定中文提交消息，不临时发明新前缀。
- 模板没有包含真实敏感信息。

## 明确不接受

- 把 `AGENTS.md` 写成长教程。
- 用模板默认值假装项目事实。
- 缺少 visibility、release status、iOS version、capability、environment policy 这些基础约束。
- 没有先更新 `AGENTS.md` 白名单，就临时创造新的 commit 前缀。
- 回退到英文 Conventional Commit 风格，除非项目明确要求。
