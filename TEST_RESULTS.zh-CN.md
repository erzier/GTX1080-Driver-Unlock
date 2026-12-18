# GTX 1080 锁驱显卡注册表解锁实验记录

[English](TEST_RESULTS.md) | **简体中文** | [返回首页](README.zh-CN.md)

## 1. 研究范围

本文记录 GTX 1080 锁驱显卡在不同 NVIDIA 驱动版本下的注册表参数测试结果，主要关注以下三个方面：

- 显卡驱动能否正常初始化。
- 解锁后是否保留硬件视频解码功能。
- 不同注册表参数及其组合在不同驱动分支中的表现。

测试涉及 R378 至 R580 驱动分支。

所有结果均来自个人实验，不代表所有锁驱 GTX 1080 显卡均具有相同表现。

**驱动解锁不等于稳定使用。**

## 2. 注册表参数

除特别说明外，以下 DWORD 类型的注册表参数均使用数值 `1` 进行测试。

| 参数简称 | 注册表值名称 | 类型 | 数值 |
|---|---|---|---|
| 95A1 | `SuppressClassList` | REG_SZ | `95A1` |
| C2B0 | `SuppressClassList` | REG_SZ | `C2B0` |
| 95A1 + C2B0 | `SuppressClassList` | REG_SZ | `95A1,C2B0` |
| SEC2 | `RmDisableSec2` | REG_DWORD | 1 |
| SEC2 Load | `RmDisableSec2Load` | REG_DWORD | 1 |
| BSP | `RmDisableBsp` | REG_DWORD | 1 |
| BSP Load | `RmDisableBspLoad` | REG_DWORD | 1 |
| MSENC | `RmDisableMsenc` | REG_DWORD | 1 |
| Alt NVDEC | `RMNvdecUseAltUcodeImage` | REG_DWORD | 1 |
| DH | `RmDisableDHKeyExchange` | REG_DWORD | 1 |

下文使用上述简称表示相应注册表参数。

## 3. 不同驱动分支的测试结果

### 3.1 R378–R410

驱动版本范围：378.49–411.70

| 参数组合 | 解锁结果 | 硬件解码 |
|---|---|---|
| SEC2 | 成功 | 支持 |
| 95A1 | 成功 | 支持 |

在该测试区间内，仅使用 `95A1` 或 `RmDisableSec2` 即可实现解锁，并保留硬件视频解码功能。

推荐方案：`95A1`

### 3.2 R415–R470

驱动版本范围：416.16–472.84（473.81）

| 参数组合 | 解锁结果 | 硬件解码 |
|---|---|---|
| SEC2 + BSP | 成功 | 不支持 |
| SEC2 + Alt NVDEC | 成功 | 支持 |
| SEC2 + DH | 成功 | 支持 |
| 95A1 + Alt NVDEC | 成功 | 支持 |
| 95A1 + DH | 成功 | 支持 |

在该测试区间内，通过使用备用 NVDEC 微码镜像或禁用 DH 密钥交换，可以实现解锁并保留硬件视频解码功能。

推荐方案：`95A1 + DH`

### 3.3 R495–R535

驱动版本范围：496.13–537.58

| 参数组合 | 解锁结果 | 硬件解码 |
|---|---|---|
| SEC2 + BSP | 成功 | 不支持 |
| SEC2 + DH | 成功 | 支持 |
| 95A1 + DH | 成功 | 支持 |

从 R495 驱动分支开始，`RMNvdecUseAltUcodeImage` 参数不再可用。

推荐方案：`95A1 + DH`

### 3.4 R545–R580

驱动版本范围：545.84–582.78

| 参数组合 | 解锁结果 | 硬件解码 |
|---|---|---|
| 95A1 | 系统崩溃（WATCHDOG） | — |
| SEC2 | 系统崩溃（WATCHDOG） | — |
| 95A1 + BSP Load | 错误 43 | — |
| SEC2 + BSP Load | 错误 43 | — |
| 95A1 + C2B0 | 错误 43 | — |
| 95A1 + C2B0 + BSP Load | 成功 | 不支持 |
| SEC2 + C2B0 + BSP Load | 成功 | 不支持 |
| 95A1 + BSP | 成功 | 不支持 |
| SEC2 + BSP | 成功 | 不支持 |
| SEC2 + DH | 系统崩溃 | — |
| 95A1 + DH | 成功 | 支持 |

**警告：在该测试区间内，请勿使用 `RmDisableSec2 + RmDisableDHKeyExchange` 组合。实验中该组合导致系统崩溃。**

尽管 `95A1` 和 `RmDisableSec2` 在部分参数组合中的测试结果相同，但两者并不能在所有情况下相互替代。

推荐方案：`95A1 + DH`

## 4. 补充实验记录

以下内容来自研究过程中的阶段性实验笔记，仅记录实际观察到的现象。

由于部分实验未完整记录参数数值、驱动版本或测试条件，不应将这些记录视为完整的兼容性结论。

### 4.1 驱动 496.13

| 参数组合 | 实验结果 |
|---|---|
| 95A1 | 系统崩溃（WATCHDOG） |
| SEC2 | 系统崩溃（WATCHDOG） |
| 95A1 + BSP Load | 错误 43 |
| SEC2 + BSP Load | 错误 43 |
| 95A1 + C2B0 | 错误 43 |
| 95A1 + C2B0 + BSP Load | 解锁成功 |
| SEC2 + C2B0 + BSP Load | 解锁成功 |
| 95A1 + BSP | 解锁成功 |
| SEC2 + BSP | 解锁成功 |
| SEC2 + `RMNvdecUseAltUcodeImage` | 蓝屏（0x133） |
| SEC2 + `RMUseAltPR44UcodeImage` | 蓝屏（0x133） |
| SEC2 + `RmSec2FalcTrace` | 蓝屏（0x7E） |
| SEC2 + DH | 解锁成功 |

上述补充记录未完整记录所有成功组合的硬件解码测试结果。

### 4.2 备用微码参数测试

| 驱动版本 | 参数组合 | 实验结果 |
|---|---|---|
| 416.16 | SEC2 | 0x133 错误 |
| 496.13 | SEC2 + `RMNvdecUseAltUcodeImage` | 0x133 错误 |
| 496.13 | SEC2 + `RMUseAltPR44UcodeImage` | 0x133 错误 |
| 560.94 | SEC2 + `RMNvdecUseAltUcodeImage` | 立即蓝屏 |

### 4.3 其他注册表参数探索

| 注册表参数 | 实验观察 |
|---|---|
| `RmDisableDisplay` | 异常 |
| `RmDisableGsp` | 未观察到有效作用 |
| `RMEnableAcr` | 未观察到有效作用 |
| `RMEnableEventTracer` | 未观察到有效作用 |
| `RmPmuUcodeProfile` | 立即出现错误 43；曾观察到避免 SEC2 蓝屏的现象 |
| `RMSetClientRMAllocatedCtxBuffer` | 延迟出现错误 43；曾观察到避免 SEC2 蓝屏的现象 |
| `RMSkip2d3dBundleInit` | 立即出现错误 43；曾观察到避免 SEC2 蓝屏的现象 |
| `RMForceNetlistNumber` | 系统卡顿 |
| `RmPmuBootstrapMode` | 影响 OpenCL 和 CUDA |
| `RMBar1ApertureSizeMB` | 立即出现错误 43 |
| `RMBar2ApertureSizeMB` + `RmDefaultTimeout` | 立即出现错误 43 |

上述参数的实际内部作用尚未得到完整验证。

避免系统蓝屏但产生错误 43，不代表驱动解锁成功。

## 5. 推荐解锁方案

根据目前的测试结果，推荐使用以下两种注册表解锁方案。

| 驱动版本范围 | 推荐参数 | 硬件解码 |
|---|---|---|
| 378.49–411.70 | 95A1 | 支持 |
| 416.16–582.78 | 95A1 + DH | 支持 |

上述范围仅代表已测试的驱动分支，不代表区间内所有驱动版本均经过逐一验证。

## 6. 研究结论

- NVIDIA 驱动原生注册表参数可用于实现锁驱 GTX 1080 显卡的驱动解锁，无需修改驱动二进制文件。
- 不同驱动分支对相同注册表参数的响应存在差异。
- `95A1` 与 `RmDisableSec2` 在部分情况下具有相近的解锁效果，但不能完全等同。
- 使用 BSP 相关参数实现解锁的部分方案会失去硬件视频解码功能。
- `RMNvdecUseAltUcodeImage` 在较早的驱动分支中有效，但在 R495 及后续测试的驱动分支中不再适用。
- `95A1 + RmDisableDHKeyExchange` 是目前在较新驱动分支中成功验证的、能够保留硬件视频解码功能的解锁方案。

## 7. 测试局限性

- 实验结果基于个人测试。
- 尚未建立完整的跨显卡个体兼容性数据。
- 尚未对所有参数的内部作用进行完整验证。
- 成功解锁不代表长期运行稳定。
- 部分补充实验缺少完整的测试条件记录。
- 未列出的参数组合不代表有效或无效。

欢迎社区提供进一步的测试结果及研究资料。
