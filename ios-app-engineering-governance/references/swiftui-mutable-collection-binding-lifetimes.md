# SwiftUI 可变集合 Binding 生命周期

适用于 `List`、`LazyVStack`、`LazyHStack`、`ForEach`、分页容器或任何可能缓存、预取、延迟更新 child view 的场景，尤其是 child 直接接收 `$items[index]` 时。

## 目录

- [核心不变量](#核心不变量)
- [典型崩溃信号](#典型崩溃信号)
- [高风险反模式](#高风险反模式)
- [推荐架构](#推荐架构)
- [审查搜索](#审查搜索)
- [最小测试矩阵](#最小测试矩阵)
- [不接受的修复](#不接受的修复)

## 核心不变量

- identity（身份）可以跨数组插入、删除和重排继续成立。
- index（下标）只是当前数组结构下的临时坐标，只能在一次同步读取或提交中使用。
- lazy/cached child 的生命周期可能长于产生它的那一版数组。
- 被删除元素的迟到写入必须被拒绝，不能写入占用旧下标的相邻元素。

`ForEach` 使用稳定 ID 只能保护 View identity，不能自动让 child 内部保存的数组下标变安全。

## 典型崩溃信号

常见调用栈包含：

```text
Array._checkSubscript
Array.subscript.read
Binding.subscript.getter
DynamicProperty.update
LazyLayoutViewCache / LazySubviewPrefetcher
```

如果崩溃集中在删除、自动分页收缩、筛选、刷新或重排之后，应优先检查 Binding lifetime（绑定生命周期），不要只在崩溃行加 bounds check。

## 高风险反模式

### 把数组下标 Binding 交给 lazy child

```swift
ForEach(items.indices, id: \.self) { index in
    Row(item: $items[index])
}
```

### 同时保存稳定 ID 和旧下标

```swift
struct RowDescriptor: Identifiable {
    let id: Item.ID
    let index: Int
}
```

ID 是稳定的，但 `index` 在结构变化后已经失效。

### 只在构建 View 时检查下标

```swift
if items.indices.contains(index) {
    Row(item: $items[index])
}
```

这个 guard 只证明构建当刻合法。SwiftUI 之后更新 `Binding` dynamic property 时，数组可能已经变化。

### 在 identity Binding getter 中 fatal

```swift
Binding(
    get: {
        guard let item = items.first(where: { $0.id == id }) else {
            preconditionFailure("missing item")
        }
        return item
    },
    set: { ... }
)
```

删除后的旧 child 短暂读取 snapshot 是正常生命周期现象，不应被当成程序不变量破坏。

## 推荐架构

默认采用 value snapshot + identity-scoped intent（值快照 + 按身份提交意图）：

1. `ForEach` 只长期保存元素 ID。
2. 每轮渲染按 ID 解析当前 value，作为不可变 snapshot 传给 child。
3. child 不持有 `Binding<Array.Element>`，只渲染 snapshot 并发出带 ID 的修改意图。
4. owner 在提交瞬间重新执行 ID → current index 解析。
5. 元素已删除时返回失败或 no-op；不得 fallback 到旧 index、首项或相邻项。

示意代码：

```swift
ForEach(itemIDs, id: \.self) { itemID in
    if let index = items.firstIndex(where: { $0.id == itemID }) {
        Row(
            item: items[index],
            onChange: { change in
                guard let currentIndex = items.firstIndex(where: { $0.id == itemID }) else {
                    return
                }
                apply(change, to: &items[currentIndex])
            }
        )
    }
}
```

当 child API 必须接收某个字段的 `Binding` 时，可以用 snapshot getter + identity-scoped setter：getter 在旧 child 存活期间仍可安全读取这一帧的值；setter 把写入交回 owner，再按 ID 解析。

只有当每个元素确实需要独立共享 identity 和生命周期时，才把元素提升为 reference model（引用模型，例如 `ObservableObject` / `@Observable`）。不要仅为绕过数组 Binding 问题把整个 value model 图改成 class。

结构确定不会变化的只读或固定集合可以使用 index，但应通过类型/所有权边界证明“不会变化”，不能靠调用者默契。

## 审查搜索

重点搜索：

- `$items[index]` 或其他 projected array subscript。
- `ForEach(items.indices`、`ForEach(Array(items.enumerated())`。
- 同时存储 `id` 与 `index` 的 row descriptor。
- `Binding(get:set:)` 中读取 array subscript。
- closure、Task、动画 completion、手势 session 中捕获 index。
- `List` / `Lazy*` / prefetch 路径中的 `preconditionFailure`。

不要把所有 `ForEach(indices)` 一律判错。静态装饰数组、不可变 geometry sample 等没有结构突变时可以成立；结论必须结合所有权和生命周期。

本 reference 只处理 SwiftUI child 与可变集合的 Binding/identity lifetime。持久数据本身的重复
identity、页序、完整快照/增量片段和 merge 规则由 `swift-type-protocol-persistence-boundaries.md`
负责；不要把两个问题都归结为“数组越界”。

## 最小测试矩阵

线上确认问题至少覆盖：

1. 用真实 production component 挂载 `UIHostingController` 或 XCUITest。
2. 滚动到足以触发 lazy prefetch 的位置。
3. 删除尾部元素和中间元素。
4. 插入、重排后验证意图仍落到相同 ID。
5. 删除目标后主动触发迟到 callback，验证返回失败且相邻元素未变化。
6. 在最低支持 iOS 与主要最新 iOS runtime 各跑一次。
7. 对编辑器/分页等高变更集合增加 deterministic operation sequence：添加、修改、删除、再添加、
   中间删除、尾部删除和重排反复组合，并与独立 reference model 比较最终 ID、顺序和内容。
8. 压力规模应覆盖当前合理业务规模或计划上限附近，不为追求数字盲目制造超大 fixture；测试既要
   证明稳定，也要证明每次 intent 始终落到正确 identity。

source guard 可以防止 `$items[index]` 反模式回归，但只能作为补充，不能替代真实挂载和数据结果断言。

## 不接受的修复

- 只在 View 构建处补 `indices.contains`。
- 越界时返回第一个/最后一个元素的 fallback Binding。
- `try?`、空白占位或吞掉 fatal，而仍保留旧 index 写入路径。
- 仅把 `ForEach` 的 `id` 改成稳定 ID，但 child 继续捕获 index。
- 只验证“不崩”，不验证迟到写入是否污染相邻元素。
- 只跑一次 add/delete happy path，没有覆盖重复操作序列和最终数据等价性。
