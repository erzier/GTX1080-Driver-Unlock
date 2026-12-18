# GTX 1080 Driver Unlock

**English** | [简体中文](README.zh-CN.md)

## Overview

This project documents a registry-based approach to unlocking NVIDIA driver support for driver-locked GTX 1080 GPUs based on engineering sample (ES) chips.

By utilizing native registry parameters within NVIDIA drivers, this approach enables driver initialization without modifying driver binaries, while preserving the original driver signature and hardware video decoding functionality.

Successful unlocking has been verified across tested driver branches ranging from R378 to R580 (378.49–582.78).

## Key Features

- Registry-based driver unlocking
- No driver binary patching required
- Original driver signatures preserved
- Hardware video decoding (NVDEC) preserved
- Broad driver compatibility across tested branches
- Documented registry parameters and experimental results

## Driver Compatibility

| Driver versions | Driver branches | Recommended parameters | Hardware decoding |
|---|---|---|---|
| 378.49–411.70 | R378–R410 | `95A1` | Yes |
| 416.16–472.84 (473.81) | R415–R470 | `95A1` + `RmDisableDHKeyExchange` | Yes |
| 496.13–537.58 | R495–R535 | `95A1` + `RmDisableDHKeyExchange` | Yes |
| 545.84–582.78 | R545–R580 | `95A1` + `RmDisableDHKeyExchange` | Yes |

`95A1` refers to setting `SuppressClassList` to `95A1`.

The listed ranges represent tested driver branches and do not guarantee compatibility with every individual driver release.

## GUI Unlock Tool

[Download the latest release](https://github.com/erzier/GTX1080-Driver-Unlock/releases/latest)

- English and Simplified Chinese support
- GPU search and registry instance selection
- Registry parameter detection and modification
- Optional registry backup
- Parameter combination warnings

Download and run `GTX1080-Driver-Unlock.bat`.

Successful driver unlocking does not guarantee stable operation.

## Quick Start

### 1. Install the official NVIDIA driver

Install the desired official NVIDIA driver.

For systems without an integrated or secondary GPU, installing the driver and applying the registry changes in Windows Safe Mode is recommended.

### 2. Locate the GPU registry key

Open Registry Editor and navigate to:

```
HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Class\{4D36E968-E325-11CE-BFC1-08002BE10318}
```

Identify the subkey corresponding to the GTX 1080 by checking `DriverDesc` and other device information.

The subkey may be `0000`, `0001`, `0002`, or another index.

### 3. Apply the registry parameters

Open Command Prompt as administrator.

**For drivers 378.49–411.70:**

```
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4D36E968-E325-11CE-BFC1-08002BE10318}\0000" /v SuppressClassList /t REG_SZ /d "95A1" /f
```

**For drivers 416.16–582.78:**

Apply the command above, followed by:

```
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4D36E968-E325-11CE-BFC1-08002BE10318}\0000" /v RmDisableDHKeyExchange /t REG_DWORD /d 1 /f
```

Replace `0000` with the actual registry index of your GTX 1080.

### 4. Reload the driver

Restart Windows, or disable and re-enable the GTX 1080 in Device Manager if another GPU is available for display output.

## Research Background

The research began with an analysis of existing community-developed NVIDIA driver patches.

With the assistance of AI-assisted reverse engineering and experimental testing, `SuppressClassList` was identified as a native registry mechanism for suppressing specific driver classes.

Further testing identified `0x95A1`, a class associated with SEC2 (Security Engine 2), as a key factor in unlocking the affected GPU.

Initial registry-based solutions relied on disabling BSP (Bitstream Processor), which allowed driver initialization but sacrificed hardware video decoding.

Subsequent research identified two additional registry parameters:

- `RMNvdecUseAltUcodeImage`
- `RmDisableDHKeyExchange`

The former enabled hardware video decoding on earlier driver branches but was found to be unavailable starting with R495.

The latter was identified through systematic testing of registry parameters extracted from NVIDIA drivers.

Combining `SuppressClassList = "95A1"` with `RmDisableDHKeyExchange = 1` ultimately enabled successful unlocking while preserving hardware video decoding across the tested newer driver branches.

## Important Notes

- Successful driver unlocking does not guarantee stable operation.
- This research primarily targets driver-locked GTX 1080 GPUs based on ES chips.
- Compatibility with mobile or mining GPU variants is not established.
- Results may vary depending on individual GPU hardware and system configurations.
- Back up the relevant registry values before making changes.
- If system instability or a blue screen occurs, enter Windows Safe Mode and restore the original registry values.

## Original Research Articles

The original research process and experimental findings were published in Chinese:

1. [Initial research and registry-based unlocking](https://www.bilibili.com/opus/1277261430606790680)
2. [Driver compatibility and registry parameter testing](https://www.bilibili.com/opus/1280981623958929413)
3. [Driver unlocking with hardware video decoding preserved](https://www.bilibili.com/opus/1282855367811792899)

## Acknowledgements

Special thanks to the following community contributors:

- 吴不鸣 — Initial driver patch research
- 雨糖科技 — Early distribution of patched drivers
- Skyler1n — Further patch development and compatibility testing
- 番茄大狗嚼
- eleaaer
- 大明北镇抚司

Thanks also to all community members who contributed to the research, testing, and development of driver unlocking methods, as well as the AI tools that assisted with reverse engineering and experimental analysis.

## Disclaimer

This project is intended for technical research and educational purposes.

It is an independent community research project and is not affiliated with or endorsed by NVIDIA.

Use the information provided in this repository at your own risk.

For detailed experimental results and registry parameter compatibility, see [Experimental Results](TEST_RESULTS.md).
