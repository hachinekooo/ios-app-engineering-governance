# Simulator Runtime 验证矩阵

用于 iOS build/test/smoke、版本兼容、SwiftUI UI 检查、release review、跨机器协作时。目标是先识别本机能跑什么，再按项目策略验证，不伪造覆盖。

## 触发时机

- 需要运行 `xcodebuild build`、`xcodebuild test`、Simulator smoke test、截图或手动 UI 验证。
- 项目支持多个 iOS 版本，或存在新旧系统设计语言/API 差异。
- AGENTS.md 声明了 primary/secondary runtime、项目支持范围下限或阶段性验证策略。
- 换机器、换 Xcode、换 CI runner，Simulator runtime 可能不同。

## 检查内容

- 先读取项目事实：支持系统范围、目标主 runtime、阶段策略、必须验证的 device family。
- 先探测本机：`xcrun simctl list runtimes`、`xcrun simctl list devices available`。
- 选择 primary runtime：通常是项目当前主攻或最新可用目标 runtime，用于完整 build/smoke。
- 选择 secondary runtime：通常是项目支持范围内最旧的可用 runtime 或项目指定低版本，用于兼容 smoke。
- 中间缺失 runtime 不算失败，但必须在结果中写明未覆盖原因。
- 如果项目处于早期或 prelaunch，可允许 latest-only 先行；但要把低版本兼容列为未完成验证。
- release-critical、App Store 前、影响兼容适配层的改动，至少需要 latest + lowest available 的验证证据。

## 推荐 AGENTS.md 口径

```markdown
## Simulator Strategy

- Before running iOS validation, list available runtimes and devices.
- Primary runtime: latest available target runtime, unless the project states another primary runtime.
- Secondary runtime: lowest available runtime within the project's supported range.
- Missing intermediate runtimes do not need to be installed just for routine feature work; report them as not covered.
- Early development may run latest-only validation first, but compatibility work and release review must also cover the lowest available supported runtime.
- Validation reports must include scheme, destination, runtime, device name, and result.
```

## 常见风险

- 直接复制上次的 destination，结果本机没有对应 simulator。
- 只跑了最新 runtime，却说项目支持范围内的所有系统都验证过。
- 因为缺少某个中间 runtime，就把低版本验证整体跳过，连最低可用支持系统也不跑。
- early development 阶段把 latest-only 当成长期 release 策略。
- CI 和本地 runtime 不一致，验证报告没有说明环境。

## 推荐修复

- 在 AGENTS.md 固化 simulator strategy，而不是固化某台机器的 UUID。
- 验证命令使用设备名/runtime 或动态选择可用 destination，避免依赖过期 UDID。
- 每次 final report 记录实际执行的 runtime 和未覆盖 runtime。
- 对版本兼容代码优先在最新目标 runtime 和项目支持范围内最旧的可用 runtime 各跑一次。
- 中间版本缺失时，说明缺口；只有 release review 需要时再建议安装额外 runtime。

## 最小验证

- `xcrun simctl list runtimes`
- `xcrun simctl list devices available`
- primary runtime 执行 build 或 smoke。
- secondary runtime 可用时执行最小兼容 smoke。
- 输出未覆盖 runtime 和原因。

## 明确不接受

- 不探测本机 runtime 就指定 destination。
- 用不存在或 boot 不起来的 simulator 当作验证完成。
- 把 latest-only 验证写成全版本兼容验证。
- 缺少中间 runtime 时编造测试结果。
- release-critical 兼容改动只跑一个系统版本，且没有风险说明。
