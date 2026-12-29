# ZWRT + FCM 固件云编译（中兴 F7615TV3 专用）

本仓库用于通过 GitHub Actions 云编译基于 [destan19/zwrt-fcm](https://github.com/destan19/zwrt-fcm) 的 **中兴 ZXHN F7615TV3** 开源固件，集成 **FCM**（家长控制、应用过滤、上网记录、流量统计、URL 过滤、QoS、拓扑等 `luci-app-fwx-*` 插件集），同时兼容两批不同分区布局的硬件版本。

- **更新日志（Changelog）**：请查看 [`CHANGELOG.md`](CHANGELOG.md)（[Release 下载页](https://github.com/hsdcy/zwrt-fcm-f7615tv3-build/releases) 同样提供入口）。
- **固件下载**：进入仓库右侧 [**Releases**](https://github.com/hsdcy/zwrt-fcm-f7615tv3-build/releases) 下载最新编译好的固件包（或 Actions 构建产物中的 `sha256sums.txt` 校验包完整性）。

## 支持的硬件批次（刷机前务必区分！）

| 批次 | 固件文件名标识 | 适用硬件与分区特征 | 2.5G 网口 / Wi-Fi 特征 |
| --- | --- | --- | --- |
| **批次 A** | `zte_f7615tv3` | HW V3.0 / `vid=142`（2M 只读布局：`wlan` 在 `0x700000`） | 2.5G PHY 复位 `gpio1.0` / MT7916 双 PCIe HIF |
| **批次 B** | `zte_f7615tv3_v31` | HW V3.1 / `vid=14`（4M 只读布局：`wlan` 在 `0x900000`，多 `dbus` 分区） | RTL8221B 复位 `gpio0.8` / MT7916 单 PCIe |

两批固件**不可混刷**！两批的共同安全区域为：可写 `kernel`（16 MiB @ `0x1700000`）与 `ubi`（216 MiB @ `0x2700000`），`0x0 ~ 0x1700000` 内的原厂引导、参数标签、`wlan` 无线校准分区全部只读保护。

## 每个批次包含的固件文件

1. **`*-initramfs.itb`**：**内存测试包**。通过 U-Boot 串口用 TFTP 加载到内存启动，**不写入 Flash**，断电重启即恢复原厂系统，用于刷前验证 2.5G 网口、千兆口、Wi-Fi 和 PON 光口。
2. **`*-squashfs-sysupgrade.bin`**：**持久化刷机包**。在内存版系统中通过 `sysupgrade` 写入 Flash 长期使用。

## 安全刷机原则（务必遵守）

1. **TTL 接线**：使用 **3.3V** USB‑TTL 模块，`115200 8N1`，**只接 TX / RX / GND 三根线（交叉连接 TX/RX），严禁接 VCC**。
2. **严格按批次选包**：先用原厂临时 Telnet 读取 `cat /proc/cmdline`（查看 `vid=14` 或 `vid=142`）和 `cat /proc/mtd` 确认批次。
3. **先内存、后备份、再写盘**：
   - 在 U-Boot 下 TFTP 启动对应批次的 `initramfs.itb`（**首次测试不要改 `bootcmd`，不要 `saveenv`**）。
   - 进入内存系统后**备份全部原厂只读分区**（`u-boot`、`others`、`parameter tags`、`wlan`、`usercfg`、`middle`/`dbus`、`bbt_reserved`）并校验完整性。
   - 备份确认无误后再执行 `sysupgrade -n <对应批次的 squashfs-sysupgrade.bin>`。
   - 重启时按官方 `nand-ubi` 教程配置 `bootcmd` 引导 `0x1700000` 处的裸 FIT（`DEVICE_DTS_CONFIG` 为 `config-1`）。
4. **严禁刷写第三方 U-Boot**：ZX279133（133s Secure Boot）硬件安全启动一旦熔断锁定，刷非原厂引导将直接变死砖。
5. **已知限制**：电话语音接口（POTS / VoIP）不可用。

## 编译配置说明

- 上游源码：`destan19/zwrt-fcm`（`main` 分支，ImmortalWrt 25.12 / Linux 7.3.10），构建脚本内固定记录实际拉取的 commit（见 Release 内 `UPSTREAM_COMMIT.txt`）。
- 注入文件：本仓库 `boards/` 下的两个镜像定义和 `dts/` 下的两份设备树（V3.0 取自上游 `fxfall/ZWRT` 社区适配，V3.1 取自社区 `lijunxinyuai` 真机采集版本并设定独立 `board_name` `zte,f7615tv3-v31` 以启用原生 `sysupgrade` 防混刷保护）。
- 内核命令行：追加 `ubi.mtd=ubi root=/dev/ubiblock0_0`（源码默认 `CONFIG_CMDLINE_FORCE=y`，此步骤为持久化挂载 UBI 根文件系统所必需）。
