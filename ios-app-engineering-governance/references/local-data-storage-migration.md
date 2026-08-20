# 本地数据 / 数据库 / 文件迁移

用于改动 GRDB/SQLite schema、Keychain、UserDefaults、文件路径、缓存、导入导出格式、加密参数、用户内容存储或备份策略时。

本 reference 负责 schema/path/version 的演进、兼容读取和搬迁。数据 decode 后是否满足当前 Domain
不变量、完整快照/增量片段如何校验与 merge，由 `swift-type-protocol-persistence-boundaries.md` 负责；
普通损坏数据准入不应被误写成 migration。

## 触发时机

- 新增/删除/重命名数据库表、列、索引、枚举值或本地模型字段。
- 改动用户内容文件路径、自定义文档/导出格式、附件存储、缓存目录、临时目录。
- 改动 Keychain device ID、session、entitlement cache、analytics queue、remote config cache。
- 发布前检查，尤其是已有 TestFlight 或 App Store 用户后。

## 检查内容

- 当前 app 是否已经有外部用户；未上线可重建，已上线必须迁移或兼容读取。
- 数据库 schema 与 Swift model、CodingKeys、Columns、NOT NULL/optional 是否一致。
- 迁移是否幂等、可重复运行、可从旧版本升级到当前版本。
- 文件路径变化是否保留旧路径读取、搬迁、清理和失败恢复。
- 用户生成内容是否被 iCloud backup、Documents、Caches、tmp、Application Support 正确承载。
- 敏感文件是否设置合适 data protection，不该备份的缓存/临时文件是否排除备份。
- 失败日志不能包含用户内容、密钥、完整路径或 token。

## 常见风险

- Swift 模型是 camelCase，数据库列是 snake_case，但缺少显式映射。
- Debug 重装能跑，升级安装崩溃，因为没有 migration。
- 文件移动后只支持新路径，旧用户内容丢失。
- 大文件、缓存或导出临时文件被 iCloud 备份。
- Keychain/device ID/session 迁移没有按环境隔离。

## 推荐修复

- 已上线后所有 schema 改动都写迁移，不靠删库。
- 把 schema version、migration plan、兼容读取和 cleanup 写清楚。
- 对用户内容使用明确目录策略：长期内容、缓存、临时导出分开。
- 对 release-critical 迁移加升级测试，而不是只测 fresh install。

## 最小验证

- 用旧版本数据升级到当前版本，验证启动、读取、写入、导入导出。
- 跑数据库 schema/model 映射测试，覆盖 optional/NOT NULL 和 snake_case。
- 检查文件备份属性、data protection、缓存清理和失败恢复。

## 明确不接受

- 已有外部用户后用“重装即可”代替迁移。
- 只验证 fresh install，不验证 upgrade path。
- 用户内容、权益、session、analytics queue 的本地数据跨环境混用。
