DEVICE_PATH := device/realme/re6054

# Minimal manifest compatibility
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic

# Platform & Bootloader
TARGET_BOARD_PLATFORM := ums9230
TARGET_BOOTLOADER_BOARD_NAME := ums9230_latte
TARGET_NO_BOOTLOADER := true

# Kernel & Boot Image Header
BOARD_KERNEL_PAGESIZE := 4096
BOARD_BOOT_HEADER_VERSION := 4
# Exact Unisoc ums9230 memory offsets & AVB footer from stock vendor_boot.json
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x05400000
BOARD_TAGS_OFFSET := 0x00000100
BOARD_DTB_OFFSET := 0x01f00000
BOARD_MKBOOTIMG_ARGS += --base $(BOARD_KERNEL_BASE) --kernel_offset $(BOARD_KERNEL_OFFSET) --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --tags_offset $(BOARD_TAGS_OFFSET) --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_AVB_VENDOR_BOOT_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VENDOR_BOOT_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VENDOR_BOOT_ROLLBACK_INDEX := 0
BOARD_AVB_VENDOR_BOOT_ROLLBACK_INDEX_LOCATION := 1
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
TARGET_NO_KERNEL := true
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8 androidboot.selinux=permissive bootconfig
BOARD_BOOTCONFIG := androidboot.hardware=ums9230_latte
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb.img
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)

# Partitions
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_RAMDISK_USE_LZ4 := true
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 104857600
AB_OTA_UPDATER := true
BOARD_USES_METADATA_PARTITION := true
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
# Dynamic Partitions
BOARD_SUPER_PARTITION_SIZE := 7969177600
BOARD_SUPER_PARTITION_GROUPS := group_unisoc
BOARD_GROUP_UNISOC_SIZE := 7964983296
BOARD_GROUP_UNISOC_PARTITION_LIST := system system_ext vendor product odm vendor_dlkm system_dlkm

# Verified Boot
BOARD_AVB_ENABLE := true

# Recovery fstab
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab

# === ANI-DeviceTree-Forge Live Patches ===
# TW_THEME := portrait_hdpi
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1600
TW_EXTRA_LANGUAGES := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_FASTBOOTD := true
TW_NO_SCREEN_BLANK := true
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
PLATFORM_SECURITY_PATCH := 2026-11-01
VENDOR_SECURITY_PATCH := 2026-11-01
TW_BRIGHTNESS_PATH := "/sys/class/backlight/sprd_backlight/brightness"
TW_MAX_BRIGHTNESS := 4095
TW_DEFAULT_BRIGHTNESS := 2047
# TW_LOAD_VENDOR_MODULES := "apsys-dvfs.ko cfg80211.ko core.ko extcon-usb-gpio.ko hardware_info.ko hardware_info_lux.ko kernel_fb.ko kts_sync.ko lcd_bias_adjust.ko musb_hdrc.ko phy-sprd-commonphy.ko pinctrl-sprd.ko spi-sprd.ko sprd-bc1p2.ko sprd_pmic_refout.ko sprd_pmic_syscon.ko sprd_pmic_wdt.ko sprd_tcpm.ko sprd_typec_displayport.ko sprd_usbpinmux.ko trusty.ko trusty-ipc.ko trusty-tui.ko unisoc-iommu.ko unisoc_mm_reclaim.ko gpio.ko pinctrl.ko omnivision_tcm-modules.ko pinctrl-sprd-qogirl6.ko phy-sprd-qogirl6.ko sc27xx_typec.ko unisoc_wcn_bsp.ko focaltech_ft8725_spi_ts.ko focaltech_ft8756_spi_ts.ko novatek_nt36528_spi_ts.ko nvt_nt36xxx_spi_ts.ko sprd-gsp.ko focaltech_touch-modules.ko himax_mmi-modules.ko ilitek_9883c-modules.ko jadard_touch-modules.ko omnivision_tcm_v2-modules.ko oplus_chg.ko sprd_wlan_combo.ko sprd-drm.ko musb_sprd.ko sy65153_wireless_charger.ko"
AB_OTA_UPDATER := true
ENABLE_VIRTUAL_AB := true

# AERA Recovery Project (aera-16.0 / Android 16 bp2a) Flags
include $(DEVICE_PATH)/aera_re6054.mk
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_PLUGIN_VALIDATION := soong-libaosprecovery_defaults soong-libguitwrp_defaults soong-libminuitwrp_defaults soong-vold_defaults
# Ensure libincfs.so, libnativewindow.so & secureclock-V1-ndk.so are always relinked into recovery
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.health-V1-ndk.so
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.security.keymint-V2-ndk.so
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/libincfs.so
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/libnativewindow.so
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.security.secureclock-V1-ndk.so
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.health-V1-ndk.so
AERA_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.security.keymint-V2-ndk.so
# AERA_THEME := portrait_hdpi
AERA_UI_ADAPTIVE_RESOLUTION := true
DEVICE_RESOLUTION := 720x1600
# AERA_SCALE_WIDTH := 720
# AERA_SCALE_HEIGHT := 1600
AERA_FRAMERATE := 60
AERA_INCLUDE_REPACKTOOLS := true
AERA_INCLUDE_RESETPROP := true
AERA_INCLUDE_LIBRESETPROP := true
AERA_INCLUDE_LPDUMP := true
AERA_INCLUDE_LPTOOLS := true
AERA_INCLUDE_FASTBOOTD := true
AERA_INCLUDE_LOGCAT := true
AERA_INCLUDE_7ZA := true
AERA_INCLUDE_ZSTD := true
AERA_NO_SCREEN_BLANK := true
AERA_USE_DMCTL := true
AERA_SKIP_ADDITIONAL_FSTAB := true
# Prevent anti-rollback mismatch on Android 16/17 vendor partitions (OnePlus 15 AERA parity)
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
# Stability & clean runtime parity with official OnePlus 15 (infiniti) AERA port
AERA_EXCLUDE_APEX := true
AERA_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
AERA_USE_TOOLBOX := true
AERA_INPUT_BLACKLIST := "hbtp_vm"
RECOVERY_SDCARD_ON_DATA := true
AERA_ENABLE_FS_COMPRESSION := true
AERA_COPY_RUNTIME_TO_RAM := 1
AERA_NO_RELOAD_AFTER_DECRYPTION := 1
# FBE /data Decryption (opt-in via --enable-fbe)
BOARD_USES_METADATA_PARTITION := true
AERA_INCLUDE_CRYPTO := true
AERA_INCLUDE_CRYPTO_FBE := true
AERA_INCLUDE_FBE_METADATA_DECRYPT := true
AERA_USE_FSCRYPT_POLICY := 2
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2
# Use device ConfigFS init.recovery.usb.rc instead of legacy android_usb default
AERA_EXCLUDE_DEFAULT_USB_INIT := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_RAMDISK_USE_LZ4 := true
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TW_SUPPORT_INPUT_FF_HAPTICS := true
AERA_BRIGHTNESS_PATH := "/sys/class/backlight/sprd_backlight/brightness"
AERA_MAX_BRIGHTNESS := 4095
AERA_DEFAULT_BRIGHTNESS := 2047
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
# AERA_LOAD_VENDOR_MODULES := "apsys-dvfs.ko cfg80211.ko core.ko extcon-usb-gpio.ko hardware_info.ko hardware_info_lux.ko kernel_fb.ko kts_sync.ko lcd_bias_adjust.ko musb_hdrc.ko phy-sprd-commonphy.ko pinctrl-sprd.ko spi-sprd.ko sprd-bc1p2.ko sprd_pmic_refout.ko sprd_pmic_syscon.ko sprd_pmic_wdt.ko sprd_tcpm.ko sprd_typec_displayport.ko sprd_usbpinmux.ko trusty.ko trusty-ipc.ko trusty-tui.ko unisoc-iommu.ko unisoc_mm_reclaim.ko gpio.ko pinctrl.ko omnivision_tcm-modules.ko pinctrl-sprd-qogirl6.ko phy-sprd-qogirl6.ko sc27xx_typec.ko unisoc_wcn_bsp.ko focaltech_ft8725_spi_ts.ko focaltech_ft8756_spi_ts.ko novatek_nt36528_spi_ts.ko nvt_nt36xxx_spi_ts.ko sprd-gsp.ko focaltech_touch-modules.ko himax_mmi-modules.ko ilitek_9883c-modules.ko jadard_touch-modules.ko omnivision_tcm_v2-modules.ko oplus_chg.ko sprd_wlan_combo.ko sprd-drm.ko musb_sprd.ko sy65153_wireless_charger.ko"
# AERA_LOAD_VENDOR_MODULES_EXCLUDE_GKI := true
