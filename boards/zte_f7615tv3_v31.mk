# SPDX-License-Identifier: GPL-2.0-only
# ZTE ZXHN F7615TV3 HW V3.1 (vid=14, 4M RO layout): 16M FIT kernel @ 0x01700000 + 216M UBI @ 0x02700000.
# Independent board_name zte,f7615tv3-v31 prevents cross-flashing with V3.0 packages.

define Device/zte_f7615tv3_v31
  $(Device/zte-xgpon-onu-nand-ubi)
  DEVICE_VENDOR := ZTE
  DEVICE_MODEL := ZXHN F7615TV3 V3.1
  DEVICE_DTS := zx279133-zte-f7615tv3-v31
  KERNEL_SIZE := 16384k
  DEVICE_PACKAGES += \
	kmod-mt7915e \
	kmod-mt7916-firmware \
	wpad-openssl \
	zte-wlan-caldata \
	$(ZTE_WIFI_MESH_PACKAGES)
  SUPPORTED_DEVICES := zte,f7615tv3-v31
endef
TARGET_DEVICES += zte_f7615tv3_v31
