# 阶段：TestFlight / App Store 发布前检查

用于 archive、TestFlight 上传、App Store 提审、灰度发布、紧急 hotfix、版本 tag 之前。它负责发布总审查与专项路由，不替代 App Store 合规、具体能力或 build/test 证据 reference。

## 触发时机

- 用户提到 TestFlight、App Store、App Store Connect、archive、build number、release notes、review。
- 改动涉及发布配置、付费、登录、后端、analytics、push、隐私、secrets 或公开文档。

## 检查内容

- Build 配置：scheme、archive action、bundle ID、version、build number、signing、provisioning、capabilities、entitlements。
- 分发环境：Debug、TestFlight、App Store 的识别方式清楚；TestFlight 不应被当成普通 Release 或 production。
- 多 target：widget、extension、package resource、PrivacyInfo、entitlements、App Group 与主 app 的发布口径一致。
- 本地数据：数据库 schema、迁移、文件路径、Keychain、UserDefaults、cache、备份排除和数据保护策略已检查。
- 稳定性：async/await、Timer、Task 生命周期、DI 初始化、测试隔离没有已知高风险写法。
- App Store Connect：元数据、隐私问答、IAP product 状态、subscription、定价、review notes、截图、出口合规。
- TestFlight：安装包是否连到预期 test/staging 服务；App Store 包是否只连 production。
- StoreKit：sandbox 与 production transaction 处理是否分离；restore purchases 和 entitlement refresh 是否验证。
- Debug 工具：本地解锁、mock purchase、payload debug view、verbose log、内部菜单不能进入 release，除非有明确编译/权限 gate。
- App Store 审核：权限文案、隐私问答、加密出口合规、支持系统版本、销售地区、IAP 关联和审核备注必须与代码事实一致。
- 有后端时：release client 是否使用正确 base URL、API version、remote config、health endpoint、error mapping。
- 有 analytics/crash 时：project ID、queue namespace、privacy manifest、opt-out/consent、redaction 是否正确。
- 有 push 时：APNs environment、topic、entitlement、token registration endpoint、credential separation。
- 文档：README、AGENTS、release notes、support docs 不承诺未上线能力。
- Git：diff 已 review，debug/generated 文件未混入，验证命令已记录，version/tag 策略一致。

## 常见风险

- TestFlight 包误写 production。
- 只用 `#if DEBUG` 区分环境，导致 TestFlight 和 App Store 走同一套业务槽位。
- 只检查主 app，漏掉 Widget/Extension 的隐私清单、entitlement 或 package resource。
- 数据库/文件结构已改，但没有迁移、兼容读取或清理策略。
- 测试只覆盖 happy path，没有覆盖并发、取消、错误、边界和环境切换。
- App Store 包带 sandbox StoreKit config、debug endpoint 或 verbose logs。
- Debug 默认全解锁或 mock 状态被误认为真实付费能力已验证。
- 代码里有 IAP，但 App Store Connect product 未 ready。
- privacy manifest 与实际 SDK 行为不一致。
- release notes 提到二进制里没有的未来功能。

## 推荐修复

- release 配置必须可检查，但不能输出 secret。
- 把安装来源 distribution environment 与后端 API environment 分开建模，再明确映射关系。
- 对 IAP、analytics、push、backend、remote config 设 release gate。
- 对所有 Debug-only UI、测试账号、模拟权益、payload inspector 设编译期或运行期 gate。
- 删除临时兼容路径；确需保留时写清迁移和下线日期。
- 在 PR 或 commit summary 中记录发布验证证据。

## 最小验证

- 执行项目约定的 build/test 命令。
- 启动 release-like build，按需验证 environment、API host、IAP、analytics project、push registration、privacy-critical logs。
- 确认 `git status`、release notes、版本号和实际发布意图一致。

## 明确不接受

- “Debug 能跑”当作 release 验证。
- App Store 包误用 TestFlight/staging credential，或 TestFlight 误用 production。
- App Store Connect product/capability 不匹配仍提交。
