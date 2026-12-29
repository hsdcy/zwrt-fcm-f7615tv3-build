# 更新日志（CHANGELOG）

## v1.1（构建 #3）

- 修复构建 #2 只编出 V3.1 一套固件的问题：OpenWrt 的目标设备选择是单选 choice，改用多设备配置（`CONFIG_TARGET_MULTI_PROFILE` + `CONFIG_TARGET_DEVICE_*`），一次构建同时产出 V3.0 与 V3.1 两套镜像。

## v1.0（构建 #1 初始适配）

- 新增中兴 **ZXHN F7615TV3** 双硬件批次支持：
  - `zte_f7615tv3`（HW V3.0 / `vid=142`，2M 只读分区布局）
  - `zte_f7615tv3_v31`（HW V3.1 / `vid=14`，4M 只读分区布局，独立 `board_name` 防止混刷）
- 完整集成 `destan19/zwrt-fcm` 的 **FCM 插件套件**（家长控制、应用过滤、流量统计、上网记录、URL 过滤等）及中文 PON 管理界面（`luci-app-zte-pon`）。
- 内核命令行补齐 `ubi.mtd=ubi root=/dev/ubiblock0_0`，支持 UBI 根文件系统持久化启动。
- 每个批次同时提供 `initramfs.itb`（内存试跑）与 `squashfs-sysupgrade.bin`（持久化刷机）固件，所有原厂校准与参数分区保持只读。
