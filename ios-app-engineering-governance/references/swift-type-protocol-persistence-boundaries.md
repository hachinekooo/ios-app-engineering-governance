# Swift 类型 / Protocol / Persistence 准入边界

用于新增 Protocol、抽象类型、服务接口、Repository、Domain/Entity 映射、本地持久化模型、
导入/导出 DTO 或测试 Builder 时。目标是用类型系统表达边界，并保证外部或历史数据只有通过
semantic admission（语义准入）后才能进入 Domain；不要把“能够 decode”当成“业务上合法”。

schema/path/version 的升级和搬迁由 `local-data-storage-migration.md` 负责；本 reference 负责运行时
类型、转换、准入和集合 merge contract（合并契约）。

## 触发时机

- 新增或修改 `Protocol`、Service、Repository、Renderer、Builder、DTO、Entity、Domain model。
- 选择 `struct`、`class`、泛型、`some`、`any` 时。
- 改动 SQLite/ORM 模型、表名、列名、`CodingKeys`、schema columns 或 record conformance。
- 读取文件、数据库、云端、分享包、历史草稿或用户生成内容，并转换为 Domain/runtime model。
- 出现 duplicate key、缺字段、字段类型正确但组合非法、完整快照与增量片段校验冲突。
- 高频渲染、核心算法、列表滚动、缓存等性能敏感路径出现协议包装或类型擦除。

## 检查内容

- 类型选择顺序：具体类型优先；需要抽象时用泛型；返回值可用 `some`；`any` 只用于异构集合或确有类型擦除需求。
- 默认用 `struct` 表达数据、配置、DTO、Builder；需要共享身份、生命周期或引用语义时才用 `class`。
- 不需要继承的 `class` 标记 `final`。
- 服务型协议命名清晰，例如 `LogServiceProtocol`；能力型协议用名词，例如 `Lifecycle`、`ErrorHandling`。
- 跨层边界用 Protocol、enum、Codable、Result/Error model 显式表达。
- 把 `decode -> semantic admission -> Domain conversion` 分成明确阶段；`Codable` 只完成结构解码。
- admission 校验必填字段、类型组合、数值范围、identity 唯一性、顺序和跨字段不变量。
- DTO/持久模型到强类型 Domain 的转换应 throwing 或返回 typed result；外部输入失败不能 fatal。
- ORM/record conformance 放在模型声明或统一持久化边界中，避免散落 extension 造成依赖不清。
- 表名和列名使用项目约定的稳定命名；Swift 属性与存储字段不一致时，用 `CodingKeys` / columns 显式映射。
- `NOT NULL` 对应 Swift 非可选类型；可空列对应 Swift 可选类型。
- Repository 内部完成 `Entity <-> Domain` 转换，转换方法保持私有，并映射所有字段。

## 持久与外部数据准入

来自磁盘、数据库、网络、分享文件、旧版本或用户生成内容的数据都可能损坏、缺失或只满足旧约束。
即使数据由本 App 写入，只要跨过持久化边界再次读取，就不能依赖进程内构造时的不变量。

- `fatalError`、`preconditionFailure`、强制解包和要求 key 唯一的致命 initializer 只适合由当前
  进程构造并已被类型系统证明的内部不变量，不能承担外部数据校验。
- admission failure 保留 privacy-safe diagnostic context，并映射为稳定 typed error；UI 再决定
  retry、终止错误页、联系支持或其他恢复动作。
- runtime admission 和 historical data repair 是两个职责。可以拒绝损坏数据而不把一次性修复逻辑
  带入正式版本；是否迁移/修复由单独产品与数据策略决定。
- 同一 schema 的不同入口必须共用准入规则，避免“正常打开会拦截、分享/渐进加载却绕过”。

## 完整快照、增量片段与合并

不要让一个含糊的 `validate` 同时接受 full snapshot 和 incremental fragment：

- full snapshot 可以检查全局顺序、连续性、唯一性、总数和跨元素关系；
- fragment/batch 只能声称自己拥有的局部事实，例如单项 schema、batch 内唯一性和允许的范围；
- merge owner 必须定义 fragment 与 current state 的交集策略：拒绝、保留现有值或显式替换；
- merge 后重新检查结果集合的不变量，且 UI projection、manager/cache 和持久真值必须采用同一策略；
- API 名称或输入类型应表达 completeness，例如 snapshot、fragment、batch、patch，不靠调用者猜测。

重复 identity/order 不能直接交给 `Dictionary(uniqueKeysWithValues:)` 或类似会 trap 的 API。
先校验并返回 typed error；确需容错合并时也必须明确保留哪一侧，不能静默覆盖造成不同层分叉。

## 常见风险

- 为了“灵活”过早引入 `any`，导致调用方丢失类型信息或高频路径额外装箱。
- Builder 用 `class`，在 XCTest 并行环境里引入生命周期竞争。
- 数据库缺少字段时生成假数据绕过，后续统计、同步、展示全错。
- 持久化 conformance 散落在 extension 中，触发编译顺序、循环引用或模块边界问题。
- Swift model、存储 schema、Domain model 三者字段不一致。
- `Codable` 成功后直接进入 converter，而 converter 用 `preconditionFailure` 读取 required field。
- 完整序列校验误用于渐进片段，拒绝合法增量；或增量入口漏掉 batch 内重复和 merge 后不变量。
- manager 忽略重叠 batch，但 UI dictionary 覆盖当前值，形成两个运行时真值。

## 推荐修复

- 能不用抽象就不用；必须抽象时先说明调用方需要什么能力。
- 高频路径优先具体类型或泛型，不用 `any` 做默认选择。
- 数据库字段缺失时修 schema 或迁移，不生成假数据。
- 把字段映射集中到 Repository，禁止 View/ViewModel 直接处理数据库模型。
- 建立单一 schema admission service/initializer；所有读取、分享、回放、草稿恢复入口复用。
- 用明确的 snapshot/fragment/merge 类型或方法名表达调用方拥有的事实。
- 测试 Builder 用 `struct` + `mutating` setter，并提供满足必填字段的默认值。

## 最小验证

- 搜索 `any `、record conformance extension、`TODO`、假 ID/假 user/source 字段。
- 跑 schema/model 映射测试，覆盖 optional、NOT NULL、命名映射、枚举 rawValue。
- 对 Repository 转换做字段完整性测试。
- 对每个外部 enum/event variant 覆盖缺字段、空值、错误类型、越界值和非法字段组合。
- 分别测试 full snapshot、合法 fragment、batch 内重复、与 current state 重叠及 merge 后顺序。
- 验证损坏输入返回 typed error，不触发 process trap，也不污染相邻/现有元素。
- 对高频路径做一次代码审查：是否存在不必要的类型擦除、数组线性查找或重复创建对象。

## 明确不接受

- 用 `any` 作为默认协议类型选择。
- 因“暂时用不到”省略数据库字段或外部输入字段。
- 生成假数据替代修复数据结构。
- 认为 decode 成功就可以跳过 semantic admission。
- 对持久/外部输入使用 `preconditionFailure`、强制解包或 fatal duplicate-key initializer。
- 用同一个未声明 completeness 的 validator 混淆完整快照与增量片段。
- merge 重叠数据时让 UI、runtime manager 和 persistence 采用不同覆盖策略。
- 让 UI 层直接依赖数据库 Entity。
- 在测试中用 class Builder 或共享可变状态。
