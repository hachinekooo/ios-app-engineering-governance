# Swift 类型 / Protocol / Persistence 边界

用于新增 Protocol、抽象类型、服务接口、Repository、Domain/Entity 映射、本地持久化模型或测试 Builder 时。目标是用类型系统表达边界，不靠口头约定。

## 触发时机

- 新增或修改 `Protocol`、Service、Repository、Renderer、Builder、DTO、Entity、Domain model。
- 选择 `struct`、`class`、泛型、`some`、`any` 时。
- 改动 SQLite/ORM 模型、表名、列名、`CodingKeys`、schema columns 或 record conformance。
- 高频渲染、核心算法、列表滚动、缓存等性能敏感路径出现协议包装或类型擦除。

## 检查内容

- 类型选择顺序：具体类型优先；需要抽象时用泛型；返回值可用 `some`；`any` 只用于异构集合或确有类型擦除需求。
- 默认用 `struct` 表达数据、配置、DTO、Builder；需要共享身份、生命周期或引用语义时才用 `class`。
- 不需要继承的 `class` 标记 `final`。
- 服务型协议命名清晰，例如 `LogServiceProtocol`；能力型协议用名词，例如 `Lifecycle`、`ErrorHandling`。
- 跨层边界用 Protocol、enum、Codable、Result/Error model 显式表达。
- ORM/record conformance 放在模型声明或统一持久化边界中，避免散落 extension 造成依赖不清。
- 表名和列名使用项目约定的稳定命名；Swift 属性与存储字段不一致时，用 `CodingKeys` / columns 显式映射。
- `NOT NULL` 对应 Swift 非可选类型；可空列对应 Swift 可选类型。
- Repository 内部完成 `Entity <-> Domain` 转换，转换方法保持私有，并映射所有字段。

## 常见风险

- 为了“灵活”过早引入 `any`，导致调用方丢失类型信息或高频路径额外装箱。
- Builder 用 `class`，在 XCTest 并行环境里引入生命周期竞争。
- 数据库缺少字段时生成假数据绕过，后续统计、同步、展示全错。
- 持久化 conformance 散落在 extension 中，触发编译顺序、循环引用或模块边界问题。
- Swift model、存储 schema、Domain model 三者字段不一致。

## 推荐修复

- 能不用抽象就不用；必须抽象时先说明调用方需要什么能力。
- 高频路径优先具体类型或泛型，不用 `any` 做默认选择。
- 数据库字段缺失时修 schema 或迁移，不生成假数据。
- 把字段映射集中到 Repository，禁止 View/ViewModel 直接处理数据库模型。
- 测试 Builder 用 `struct` + `mutating` setter，并提供满足必填字段的默认值。

## 最小验证

- 搜索 `any `、record conformance extension、`TODO`、假 ID/假 user/source 字段。
- 跑 schema/model 映射测试，覆盖 optional、NOT NULL、命名映射、枚举 rawValue。
- 对 Repository 转换做字段完整性测试。
- 对高频路径做一次代码审查：是否存在不必要的类型擦除、数组线性查找或重复创建对象。

## 明确不接受

- 用 `any` 作为默认协议类型选择。
- 因“暂时用不到”省略数据库字段或外部输入字段。
- 生成假数据替代修复数据结构。
- 让 UI 层直接依赖数据库 Entity。
- 在测试中用 class Builder 或共享可变状态。
