# Swift 测试隔离与 Mock 规则

用于新增或修改 Swift Testing、XCTest、Mock、Builder、测试环境检测、依赖注入、数据库/文件/网络测试时。

## 触发时机

- release-critical 改动需要补测试。
- 测试偶发失败、并行崩溃、Mock 污染、真实网络/数据库/文件系统被误用。
- 新增 Builder、Mock、Fake、ServiceContainer 注册或测试环境判断。

## 检查内容

- 新测试优先使用项目既有测试框架；不要为了单个场景引入新测试库。
- XCTest 中 class 类型的 sut/mock/service 由 `setUp`/`tearDown` 管理，不在测试方法里临时散建。
- Swift Testing 的每个 `@Test` 独立上下文，仍要避免共享可变全局状态。
- Builder 使用 `struct`，不要用 class；命名避免和业务类型冲突。
- Mock 只实现协议，不包含真实网络、真实数据库、真实文件系统副作用。
- 测试覆盖 happy path、error case、boundary、取消/并发、环境切换。
- App 是否运行在测试环境的判断应稳定，避免实例属性或初始化副作用。

## 常见风险

- 测试里直接使用真实 ServiceContainer、真实网络、真实数据库。
- 多个测试共享可变 singleton 或 UserDefaults，没有清理。
- XCTest 并行执行时局部 class 生命周期竞争，导致偶发崩溃。
- Builder 默认值不满足数据库 NOT NULL 或业务必填约束。
- 只测 fresh install，不测 upgrade、restore、environment switch。

## 推荐修复

- 被测对象的所有依赖通过 init 注入 mock/fake。
- 每个测试清理 UserDefaults、Keychain、temporary files、database、analytics queue。
- Builder 默认值要合法、最小、见名知意。
- release-critical 改动至少覆盖错误路径和边界，不只测成功路径。

## 最小验证

- 单独跑目标测试文件，再跑相关测试集合。
- 并行或重复执行高风险测试，观察是否偶发失败。
- 检查测试没有真实外部副作用，没有依赖执行顺序。

## 明确不接受

- 测试依赖真实生产服务或真实外部账号。
- 多个测试方法共享可变状态且不清理。
- 用 sleep 等待异步结果，除非项目已有明确测试工具允许。
- release-critical 改动没有错误路径或边界测试。
