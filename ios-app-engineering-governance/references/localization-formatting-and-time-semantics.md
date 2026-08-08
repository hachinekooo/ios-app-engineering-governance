# iOS 本地化、格式化与时间语义治理

用于 App 语言切换、国际化、复数、数字/货币/单位、日期时间、时区、12/24 小时制、
SwiftUI `Locale` 环境或跨 iOS 版本格式化异常。目标是先定义语义，再选择 formatter；
不要让一个 `Locale` 同时承担文案解析、地区展示、时间解释和服务区域判断。

## 内容导航

- [先拆分概念](#先拆分概念)
- [建立两条 Locale 边界](#建立两条-locale-边界)
- [数字、复数与本地化模板](#数字复数与本地化模板)
- [隔离 C 格式化边界](#隔离-c-格式化边界)
- [时间与时区语义](#时间与时区语义)
- [跨 iOS 版本差异](#跨-ios-版本差异)
- [建议测试矩阵](#建议测试矩阵)
- [明确不接受](#明确不接受)

## 先拆分概念

| 概念 | 负责什么 | 不应被用来推断什么 |
| --- | --- | --- |
| App language | 文案资源与语言变体 | 用户所在地区、时区、商店或服务区域 |
| Presentation locale | SwiftUI 文案解析所需的语言、书写系统、地区 | 完整数值、日历和小时制偏好 |
| Formatting locale | 数字、货币、百分比、单位、日期的展示规则 | 文案 bundle、Storefront 或后端区域 |
| Calendar | 民用日期的年月日解释 | 绝对时间点 |
| Time zone | 绝对时间投影到当地钟表时间 | App language 或地区 |
| Hour cycle | 12/24 小时展示偏好 | 时区或语言 |
| Storefront | 商品、价格和商店可用性 | App language 或后端部署区域 |
| Service region | 服务端路由、合规与数据区域 | 用户界面语言或设备地区 |

先判断值的领域语义：它是绝对时间点、当地民用时间、仅日期、持续时长、原始计数，
还是已经格式化的展示字符串。语义未确定前，不要选 formatter 或存储类型。

## 建立两条 Locale 边界

- SwiftUI View tree 只注入最小的 presentation locale，通常由语言、书写系统和地区组成。
- 完整 formatting locale 留在显式 `FormatStyle`、`NumberFormatter`、`DateFormatter` 或项目 formatter 服务中。
- 不要把携带 calendar、hour cycle、numbering system 等 Unicode 扩展的完整 Locale 注入整个 View tree。
- `ImageRenderer`、widget、extension 或其他离屏树不会自动继承全部环境；按内容需要显式注入 presentation locale、color scheme、calendar 和 time zone。
- 不要把 `Locale.current`、`autoupdatingCurrent` 和用户在 App 内选择的语言混为一个全局真值。

这条分离既是职责边界，也是兼容性边界。复杂 Locale 进入 SwiftUI 插值、Foundation/ICU
或 Objective-C/C varargs 后，旧系统可能暴露新系统未出现的重算与桥接问题。

## 数字、复数与本地化模板

1. 用原始 count 选择 plural branch（复数分支）。
2. 用 formatting locale 把数字格式化为展示字符串。
3. 用 `%@` 或类型安全的本地化插值把展示字符串放进文案。

不要让复数选择同时承担数字展示，也不要先格式化 count 再据此判断单复数。
自然语言中的 `1 page` / `2 pages` 应由 String Catalog 或明确复数资源管理；
纯索引 `1/3`、协议字段、标识符和固定技术记号不是自然语言复数，不必为了“国际化”强行套格式化，
但它们的 VoiceOver label 仍应是自然、可本地化的完整表达。

优先使用 Swift `FormatStyle`。若项目需要集中缓存、兼容旧接口或统一产品策略，可使用专用
formatter service。不要在 View 中散落格式模板、locale 选择和单位拼接。

## 隔离 C 格式化边界

- 本地化资源中的占位符必须与传入类型严格匹配；预格式化的数字、日期、货币和单位使用 `%@`。
- 避免让本地化模板持有 `%f`、`%g` 等浮点格式职责；先用安全 formatter 生成字符串。
- 不要把复杂 formatting locale 传给 `String(format:locale:arguments:)` 来完成用户可见数字格式化。
- 不要依赖 `[CVarArg]`、泛型数值、Binding 包装值或桥接对象在不同 runtime 上具有相同 ABI/ICU 行为。
- `String(format:)` 可保留给经过类型检查的固定技术格式，但它不是国际化数字、复数或日期 API。

出现 `EXC_BAD_ACCESS`、`CFNumberFormatter`、`ICU`、SwiftUI 重算期间随机崩溃时，不能因为栈停在
`Text` 或字符串构造行就把问题归因于 View。先检查 Locale 扩展、占位符类型、C varargs、
环境注入和 formatter 生命周期。

## 时间与时区语义

- 绝对时间点：持久化为 `Date`/UTC instant；展示时再投影到明确时区。
- 事件发生地时间：除 instant 外保存 IANA time zone identifier；不要只保存当时的 GMT offset。
- 仅日期（生日、纪念日）：使用明确 calendar 的日期组件或领域类型，不要随意塞进午夜 `Date`。
- 浮动民用时间（每天 09:00）：保存本地组件和适用时区/规则，不要提前永久换算成 UTC。
- 持续时长：保存 duration，不应用 calendar 或 time zone；展示时使用 duration/measurement formatter。
- 服务端交换：使用有明确时区语义的 ISO 8601/RFC 3339 契约，并测试有无小数秒与 offset 的输入。

12/24 小时制属于展示偏好，不等于语言或时区。若产品允许 App 内覆盖，应把覆盖策略显式建模；
否则遵循系统 locale/hour-cycle 偏好。不要通过字符串模板搜索 `a` 或硬编码 `HH:mm` 猜测用户偏好。

涉及日界线、夏令时、Calendar 非公历或时区规则更新时，使用 `Calendar` API 做组件运算；
不要用 `86_400` 秒代表“明天”，也不要仅用当前 offset 重建未来民用时间。

## 跨 iOS 版本差异

系统差异不只来自 API availability。同一公开 API 在不同 iOS、SwiftUI、Foundation/ICU runtime
上也可能有不同的插值、桥接、刷新或失败表现。

- 先在最低支持系统建立最小复现；最新系统未复现不能反证问题不存在。
- 优先统一语义和输入边界：presentation locale、formatting locale、原始 count、时区和占位符类型。
- 将确需保留的系统差异集中到 formatter/service/compatibility adapter，不在业务 View 散写版本判断。
- 若根因是隐式环境或不安全桥接，应删除该依赖，而不是增加“仅 iOS 17”补丁分支。
- 同时读取 `ios-version-compatibility-adapters.md`，按实际可用 runtime 覆盖最低与最新支持系统。

## 建议测试矩阵

- App language：每个支持语言至少一组。
- Region：至少覆盖主要市场，并加入“语言与地区不一致”的组合，例如 English + China。
- Hour cycle：12 小时与 24 小时。
- Time zone：UTC、本地主要时区、跨日时区；时间功能再覆盖 DST 边界。
- Content：0、1、2、大数、负数策略、小数、长文案、复数分支和缺失资源。
- Runtime：最低支持 iOS 与最新可用 iOS；记录真实 simulator/runtime，不虚构覆盖。
- Surface：SwiftUI 正常树、离屏渲染、widget/extension（若存在）和后台解析边界。

可增加 source guard 检查高风险模式，例如：

- `.environment(\.locale, ...formattingLocale)`；
- `String(format:locale:)` 接收完整 formatting locale；
- 本地化资源中出现浮点 C 占位符；
- 日期/时间在 View 中散落硬编码格式。

Source guard 只能防止已知模式回归，不能代替行为测试。高风险 bug 应先写能在目标 runtime 失败的
focused test，再补跨系统测试；用户可见格式仍需检查真实语言、Dynamic Type 和 VoiceOver。

## 明确不接受

- 用 App language 推断地区、时区、Storefront 或服务区域。
- 把 formatting locale 注入整个 SwiftUI View tree。
- 通过字符串拼接构造复数、货币、日期、时间或单位文案。
- 用当前 GMT offset 代替长期时区标识，或用固定秒数做民用日期运算。
- 因为新系统正常就关闭旧系统崩溃，或用散落的版本分支掩盖不明确语义。
- 只验证简体中文 + 单一地区 + 当前时区，然后声称国际化完成。
