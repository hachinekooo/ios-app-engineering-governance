# 画布元素变换手势治理

用于图片、贴纸、视频、文本框、印章或其他画布元素的移动、缩放、旋转、选中态和操作控件。目标是建立一套可复用、可测试的 transform interaction（变换交互）边界，而不是在每个业务页面复制手势。

## 目录

- 触发时机
- 核心模型
- 识别范围与手势竞争
- 变换数学与坐标空间
- 高频展示路径
- 选中态与操作控件
- Modal 与滚动容器
- 诊断
- 最小验证
- 明确不接受
- Apple 官方依据

## 触发时机

- 实现或重构 pan、pinch、rotation、drag handle 等连续手势。
- 双指跨越元素边界后无法缩放、发生跳变、抖动、翻转或选择框脱离。
- 同一种画布交互需要用于编辑器、预览、分享、模板或回放配置。
- 手势期间出现掉帧，并怀疑保存、快照、布局、日志或主线程工作。
- 画布纵向拖动与 ScrollView、系统返回手势或 sheet 下拉关闭发生竞争。

## 核心模型

把一次变换建模为单一 session：

```text
touch input
  -> recognizer coordinator
  -> transform session (baseline + cumulative delta)
  -> presentation transform
  -> commit once at session end
```

- recognizer coordinator 只解释原始触摸和识别器生命周期。
- transform session 在开始时冻结业务基线，之后只基于该基线合成 move、scale、rotation。
- presentation layer 负责高频展示，不在逐帧路径写持久化模型。
- commit 在 session 结束时一次性写回领域状态，并触发可合并的 autosave、undo 或事件。
- cancel 必须恢复或明确提交最后合法状态，不能留下半次 session。

## 识别范围与手势竞争

- 需要同时移动、缩放和旋转时，让相关 recognizer 共享同一 owner 和坐标空间。
- 如果产品允许组合变换，通过 `UIGestureRecognizerDelegate` 明确允许对应 recognizer simultaneous recognition（同时识别）；不要依赖默认竞争结果。
- 当两根手指可能分别落在元素内外时，把 recognizer 安装到能够覆盖完整画布交互范围的共同祖先，再用画布 frame、选中目标和 interaction policy 限域。
- 不要同时维护“元素内手势”和“空白区域代理手势”两套 transform 状态机；它们会在触摸跨边界、增减手指或 recognizer 切换时失去共同基线。
- 对按钮、滑杆、文本输入、绘图区域、滚动容器和系统边缘手势定义明确优先级、排除规则或 failure requirement。
- 不要为了让所有手势都成功而无条件返回 simultaneous；只允许属于同一交互语义且能安全组合的 recognizer。

## 变换数学与坐标空间

- 在 session begin 时记录：
  - 元素初始 position、scale、rotation；
  - 手势初始 centroid（触摸质心）或产品定义的 pivot；
  - 画布和元素使用的坐标空间；
  - scale 限制、旋转策略和移动边界。
- 明确 pivot 语义：围绕元素中心、手势质心或自定义锚点都是可行产品选择，但必须稳定且有测试。
- 不要在 recognizer 每次回调中把当前展示值重新当成 baseline；这会累积误差，并在识别器重置或手指数量变化时跳变。
- 坐标转换集中在 adapter/mapper 中；领域模型保存稳定逻辑坐标，具体预览、编辑器、回放或分享画布只负责投影。
- scale clamp 后同步修正后续计算使用的有效值，避免 raw value 与 applied value 分叉造成“缩小后又弹回”。
- 明确角度单位、归一化范围和变换顺序；不要在不同层混用 degrees/radians 或不同 matrix order。
- 对零尺寸、极小 scale、非有限数值和资源尺寸尚未就绪建立防护。

## 高频展示路径

- 每次触摸回调只做必要计算和轻量 presentation update。
- 不在手势进行中执行：
  - 草稿保存、数据库写入或网络请求；
  - 页面快照、缩略图或资源重新解码；
  - 大型 SwiftUI 状态树重建；
  - 主线程同步 I/O；
  - 高频字符串拼接或无节流日志。
- 原始输入频率高于屏幕刷新率时，可用单一 display-link/coalescing layer 合并展示写入；不要叠加多个节流器制造延迟和回弹。
- 手势结束后的保存、缩略图和派生工作应可合并、可取消，并避开用户立即开始的下一次 session。
- 选择框与元素共享同一 presentation transform；操作按钮是否随元素旋转属于产品规则，但按钮视觉尺寸通常保持稳定。

## 选中态与操作控件

- selection overlay 是画布基础设施，不应由每个业务元素自行复制。
- 单选画布必须有明确不变量：同一交互域内任一时刻至多一个元素处于 selected；选框、删除控件、
  transform target 和 accessibility 状态都从同一份 selection state 推导。
- 集合内的单选切换要一次构造完整的新状态后写回；不要先逐项清空旧元素、再单独写入新元素。
  连续 collection Binding 写入会发布中间状态，可能留下多个 selected 标记。
- 不要用 `first(where: isSelected)` 掩盖非法多选状态后继续驱动变换；diagnostics/debug assert 应能
  发现 selected IDs 数量超过一，生产路径则应通过状态转换避免产生该状态。
- 明确四个角槽位、删除/关闭等稳定语义、空槽位隐藏规则和按钮 hit target。
- 选择框只负责展示和已声明控件的命中；透明区域不能无意吞掉画布点击。
- 点击空白区域取消选中、点击元素切换选中、选中视觉资产时收起键盘等行为由画布容器统一协调。
- accessibility label、操作名称、最小命中尺寸和 VoiceOver 顺序必须覆盖旋转后的状态。

## Modal 与滚动容器

- 如果画布需要自由纵向拖动，不要让 sheet interactive dismissal 与同一触摸竞争。
- 根据产品语义选择：整个工作流禁用下拉关闭，或只在 active transform session 期间禁用；不要靠用户先横向移动再纵向移动规避冲突。
- ScrollView 与元素拖动共存时，明确哪种起点、选择状态或方向锁定决定 owner。
- 禁用系统手势属于高影响交互决定，应提供明确完成/取消入口并保持相似业务一致。

## 诊断

- 诊断日志按 session 聚合，而不是逐帧完整打印。
- 建议记录：session ID、selected IDs、active target ID、组件集合、baseline、raw/applied delta、scale range、rotation range、frame interval 异常、commit 原因和主线程长任务关联。
- 高频日志必须可分类开关，并在 Release/TestFlight/App Store 构建中强制失效。
- 仅凭 session 结束摘要不能证明逐帧流畅；掉帧问题还要结合 Instruments、signpost、Main Thread Checker 或可控帧间隔采样。

## 最小验证

- 同一 session 内连续移动、缩放、旋转以及三者组合。
- 两根手指分别位于元素内外，开始、继续和结束均稳定。
- 快速缩放、快速旋转、增减手指、连续结束后立即开始下一次 session。
- scale 上下限、画布边缘、旋转后选择框和角落控件。
- 点击空白取消、点击控件不触发画布变换、文本输入与视觉资产选择切换。
- 至少两个元素时，直接 A → B（中间不点击空白）后断言仅 B 选中，并确认下一次拖动/缩放实际作用于 B；
  再验证空白取消选中后，元素和正文各自恢复预期交互。
- sheet、ScrollView、系统边缘返回手势共存场景。
- 最低与最新可用支持系统各跑 focused integration tests；高风险改动再做真机手感验证。
- 测试变换输出、session 状态机和真实 recognizer 安装范围；不要只做源码字符串断言。

## 明确不接受

- 每个业务页面复制一套 pan/pinch/rotation 实现。
- 元素内外分别拥有无法共享 baseline 的手势状态机。
- 逐帧写领域模型、保存草稿或生成快照。
- 用固定延迟掩盖 session 结束后的竞争。
- 只验证最终数值正确，不验证连续过程、命中范围和下一次 session。
- 让“第一个 selected 元素”同时充当选框、删除和 transform target，而不验证 selected 集合的基数与目标一致性。
- 只在最新 iOS 或单一刷新率设备上验证 release-critical 画布交互。

## Apple 官方依据

- [Coordinating multiple gesture recognizers](https://developer.apple.com/documentation/uikit/coordinating-multiple-gesture-recognizers)
- [Allowing the simultaneous recognition of multiple gestures](https://developer.apple.com/documentation/uikit/allowing-the-simultaneous-recognition-of-multiple-gestures)
- [UIGestureRecognizerDelegate](https://developer.apple.com/documentation/uikit/uigesturerecognizerdelegate)
