# iOS 多 Target / Extension / PrivacyInfo

用于项目包含 Widget、Notification Extension、Share Extension、App Intent、Live Activity、Swift Package resource、多个 app target 或多个 `PrivacyInfo.xcprivacy` 时。

## 触发时机

- 仓库里存在 extension/widget target、`.entitlements`、多个 `Info.plist`、多个 `PrivacyInfo.xcprivacy`。
- 改动涉及 UserDefaults、App Group、Keychain、notification、Live Activity、package resource、隐私 API。
- 发布前检查或 App Store 隐私问答。

## 检查内容

- 主 app 和每个 extension 的 bundle ID、entitlements、App Group、capabilities、deployment target 是否一致或有明确差异。
- 每个 target 的 `Info.plist` 权限、`PrivacyInfo.xcprivacy`、NSExtension 配置是否完整。
- package 内如果访问 UserDefaults、file timestamp、disk space、system boot time 等隐私 API，是否提供 package resource 隐私清单。
- App Group storage、shared UserDefaults、shared file container 是否有环境隔离和数据保护策略。
- Widget/Extension 是否重复实现主 app 逻辑，导致展示、权限或隐私口径分叉。
- Extension 是否引用了主 app-only API、Debug-only code、私有资源或不可用 framework。

## 常见风险

- 主 app 的 privacy manifest 完整，但 Widget/Package 缺少对应声明。
- Extension entitlements 与主 app 不一致，TestFlight 才暴露问题。
- Shared container 没有 environment scope，TestFlight/App Store 数据互相污染。
- Live Activity/Widget 复制业务 UI，后续主 app 改了但 extension 没同步。
- Package 默认 UserDefaults 存储绕过主 app 注入的 storage provider。

## 推荐修复

- 发布检查时列出所有 targets 和 package resources，不只看主 app。
- Extension 只注册和展示必要入口，复杂业务逻辑尽量由共享 package 或主 app 单一实现维护。
- Shared storage key 加上 app environment 和 feature scope。
- 对每个 target 分别核对 PrivacyInfo、Info.plist、entitlements。

## 最小验证

- 构建包含 extension/widget 的 release-like scheme。
- 检查 archive 中每个 target 的 privacy manifest 和 entitlements。
- 启动 Widget/Extension 或运行最小预览路径，确认没有主 app-only 依赖崩溃。

## 明确不接受

- 只验证主 app 就宣称 App Store 隐私和 entitlements 已完成。
- Extension 直接依赖 Debug-only 或主 app-only 运行时状态。
- Shared container 不做环境隔离却存放 session、queue、entitlement 或用户内容。
