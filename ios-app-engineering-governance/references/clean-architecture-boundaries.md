# Clean Architecture / MVVM 边界

用于新增模块、跨层改动、服务/仓库设计、ViewModel 重构、数据模型和数据库模型转换。

## 检查内容

- 依赖方向单向：View -> ViewModel -> Service -> Repository -> Domain；内层不依赖外层。
- View 只渲染状态和发送 intent，不直接访问 Repository、数据库、网络或全局容器。
- ViewModel 持有 UI 状态，协调用户 intent，不做底层读写细节。
- Service 编排业务流程和多个依赖，不直接操作 UI。
- Repository 负责数据读写和 Domain/Data 转换，转换方法保持私有。
- Domain 放业务实体、枚举、规则和错误，不依赖 SwiftUI、数据库、网络 SDK。
- 业务枚举只定义一次，优先放 Domain；不要在多层重复定义同名枚举。
- 依赖通过 Protocol 和 DI 注入；避免直接使用具体单例。
- Intent、Result、State、Source 必须显式建模，不用字符串或 nil 表达复杂状态。

## 常见风险

- View 里直接 resolve service 或 repository，导致预览和测试不稳定。
- Domain/Data/UI 三层各自定义相似枚举，后续 ambiguous 或转换丢字段。
- Repository 转换漏字段，导致数据保存后再读不一致。
- Service 同时做 UI 弹窗、网络、数据库和状态管理。
- 为了省事直接调用 singleton，测试时无法替换。

## 推荐修复

- 新模块先定协议和数据流，再写具体实现。
- 枚举、错误、业务规则放唯一 owner；新增 case 修改原定义，不复制。
- Repository 中集中 `toEntity` / `toDomain`，所有字段完整映射。
- ViewModel 通过构造注入或项目约定 DI 获取协议依赖。
- 测试用 Mock/Fake 实现协议，避免真实外部副作用。

## 最小验证

- 从 View 追踪到 Domain，依赖方向没有反向引用。
- 搜索重复枚举、直接 singleton、View 中数据库/网络调用。
- 对 Repository 转换补字段完整性测试。

## 明确不接受

- 跨层直接依赖具体实现。
- 为同一业务概念在多个层重复建枚举。
- 让 UI 层承担数据转换、持久化或服务编排职责。
