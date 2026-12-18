# GTX 1080 Driver Unlock — Experimental Results

**English** | [简体中文](TEST_RESULTS.zh-CN.md) | [Back to README](README.md)

## 1. Research Scope

This document records experiments with NVIDIA driver registry parameters on a driver-locked GTX 1080 GPU.

The experiments focus on three aspects:

- Successful GPU driver initialization.
- Availability of hardware video decoding after unlocking.
- Behavior of registry parameters and their combinations across different driver branches.

The experiments cover tested driver branches from R378 to R580.

All results are based on individual testing and may not apply to every driver-locked GTX 1080 GPU.

**Successful driver unlocking does not guarantee stable operation.**

## 2. Registry Parameters

Unless otherwise specified, the following DWORD registry values were tested with a value of `1`.

| Abbreviation | Registry value name | Type | Value |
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

These abbreviations are used throughout the following sections.

## 3. Driver Branch Compatibility

### 3.1 R378–R410

Driver version range: 378.49–411.70

| Parameter combination | Unlock result | Hardware decoding |
|---|---|---|
| SEC2 | Success | Yes |
| 95A1 | Success | Yes |

Within this tested range, either `95A1` or `RmDisableSec2` alone enables successful unlocking while preserving hardware video decoding.

Recommended configuration: `95A1`

### 3.2 R415–R470

Driver version range: 416.16–472.84 (473.81)

| Parameter combination | Unlock result | Hardware decoding |
|---|---|---|
| SEC2 + BSP | Success | No |
| SEC2 + Alt NVDEC | Success | Yes |
| SEC2 + DH | Success | Yes |
| 95A1 + Alt NVDEC | Success | Yes |
| 95A1 + DH | Success | Yes |

Within this tested range, using an alternate NVDEC microcode image or disabling DH key exchange enables successful unlocking while preserving hardware video decoding.

Recommended configuration: `95A1 + DH`

### 3.3 R495–R535

Driver version range: 496.13–537.58

| Parameter combination | Unlock result | Hardware decoding |
|---|---|---|
| SEC2 + BSP | Success | No |
| SEC2 + DH | Success | Yes |
| 95A1 + DH | Success | Yes |

The `RMNvdecUseAltUcodeImage` parameter is no longer available starting with the R495 driver branch.

Recommended configuration: `95A1 + DH`

### 3.4 R545–R580

Driver version range: 545.84–582.78

| Parameter combination | Unlock result | Hardware decoding |
|---|---|---|
| 95A1 | System crash (WATCHDOG) | — |
| SEC2 | System crash (WATCHDOG) | — |
| 95A1 + BSP Load | Code 43 | — |
| SEC2 + BSP Load | Code 43 | — |
| 95A1 + C2B0 | Code 43 | — |
| 95A1 + C2B0 + BSP Load | Success | No |
| SEC2 + C2B0 + BSP Load | Success | No |
| 95A1 + BSP | Success | No |
| SEC2 + BSP | Success | No |
| SEC2 + DH | System crash | — |
| 95A1 + DH | Success | Yes |

**Warning: Do not use the `RmDisableSec2 + RmDisableDHKeyExchange` combination within this tested driver range. This combination caused system crashes during testing.**

Although `95A1` and `RmDisableSec2` produce similar results in some parameter combinations, they are not interchangeable in all circumstances.

Recommended configuration: `95A1 + DH`

## 4. Supplementary Experimental Records

The following observations are derived from preliminary research notes.

Some experiments lack complete records of parameter values, driver versions, or testing conditions. These observations should not be interpreted as definitive compatibility results.

### 4.1 Driver 496.13

| Parameter combination | Experimental result |
|---|---|
| 95A1 | System crash (WATCHDOG) |
| SEC2 | System crash (WATCHDOG) |
| 95A1 + BSP Load | Code 43 |
| SEC2 + BSP Load | Code 43 |
| 95A1 + C2B0 | Code 43 |
| 95A1 + C2B0 + BSP Load | Successful unlocking |
| SEC2 + C2B0 + BSP Load | Successful unlocking |
| 95A1 + BSP | Successful unlocking |
| SEC2 + BSP | Successful unlocking |
| SEC2 + `RMNvdecUseAltUcodeImage` | BSOD (0x133) |
| SEC2 + `RMUseAltPR44UcodeImage` | BSOD (0x133) |
| SEC2 + `RmSec2FalcTrace` | BSOD (0x7E) |
| SEC2 + DH | Successful unlocking |

Hardware decoding results were not fully documented for all successful combinations in these supplementary records.

### 4.2 Alternate Microcode Parameter Tests

| Driver version | Parameter combination | Experimental result |
|---|---|---|
| 416.16 | SEC2 | Error 0x133 |
| 496.13 | SEC2 + `RMNvdecUseAltUcodeImage` | Error 0x133 |
| 496.13 | SEC2 + `RMUseAltPR44UcodeImage` | Error 0x133 |
| 560.94 | SEC2 + `RMNvdecUseAltUcodeImage` | Immediate BSOD |

### 4.3 Additional Registry Parameter Exploration

| Registry parameter | Experimental observation |
|---|---|
| `RmDisableDisplay` | Abnormal behavior |
| `RmDisableGsp` | No effective result observed |
| `RMEnableAcr` | No effective result observed |
| `RMEnableEventTracer` | No effective result observed |
| `RmPmuUcodeProfile` | Immediate Code 43; observed to prevent an SEC2-related BSOD |
| `RMSetClientRMAllocatedCtxBuffer` | Delayed Code 43; observed to prevent an SEC2-related BSOD |
| `RMSkip2d3dBundleInit` | Immediate Code 43; observed to prevent an SEC2-related BSOD |
| `RMForceNetlistNumber` | System stuttering |
| `RmPmuBootstrapMode` | Affected OpenCL and CUDA |
| `RMBar1ApertureSizeMB` | Immediate Code 43 |
| `RMBar2ApertureSizeMB` + `RmDefaultTimeout` | Immediate Code 43 |

The internal behavior of these parameters has not been fully verified.

Preventing a BSOD while producing Code 43 does not constitute successful driver unlocking.

## 5. Recommended Configurations

Based on the current experimental results, the following two registry-based configurations are recommended.

| Driver version range | Recommended parameters | Hardware decoding |
|---|---|---|
| 378.49–411.70 | 95A1 | Yes |
| 416.16–582.78 | 95A1 + DH | Yes |

These ranges represent tested driver branches and do not imply that every individual driver release within the ranges has been verified.

## 6. Conclusions

- Native NVIDIA driver registry parameters can enable driver unlocking on driver-locked GTX 1080 GPUs without modifying driver binaries.
- The behavior of identical registry parameters varies across driver branches.
- `95A1` and `RmDisableSec2` produce similar unlocking results in some cases but are not fully interchangeable.
- Some BSP-related unlocking configurations result in the loss of hardware video decoding functionality.
- `RMNvdecUseAltUcodeImage` is effective on earlier driver branches but is no longer applicable to R495 and subsequent tested branches.
- `95A1 + RmDisableDHKeyExchange` has been successfully verified to enable unlocking while preserving hardware video decoding on newer tested driver branches.

## 7. Limitations

- Results are based on individual testing.
- Comprehensive compatibility across different GPU samples has not been established.
- The internal behavior of all registry parameters has not been fully verified.
- Successful unlocking does not guarantee long-term stability.
- Some supplementary experiments lack complete records of testing conditions.
- Unlisted parameter combinations should not be assumed to be either effective or ineffective.

Further testing and research contributions from the community are welcome.
