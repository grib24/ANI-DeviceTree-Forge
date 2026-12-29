# Auto-generated AERA Recovery configuration by ANI-DeviceTree-Forge
# Device: realme RMX3930 (realme/re6054)

AERA_MAINTAINER := ANI-DeviceTree-Forge
# Use Beta build type so AERA does not force OF_ADVANCED_SECURITY=1 (which kills adbd & MTP on boot)
AERA_BUILD_TYPE := Beta
# 1080-wide reference height (720x1600 physical -> 1080x1200 -> 1:1 native AERA canvas)
AERA_SCREEN_W := 720
AERA_SCREEN_H := 1600
AERA_STATUS_H := 80
AERA_HIDE_NOTCH := 1
AERA_STATUS_INDENT_LEFT := 32
AERA_STATUS_INDENT_RIGHT := 32
AERA_UI_ADAPTIVE_RESOLUTION := true
AERA_FRAMERATE := 60
AERA_ENABLE_ALL_PARTITION_TOOLS := 1
AERA_WORKAROUND_BACKUP_BUG := 1
AERA_NO_TREBLE_COMPATIBILITY_CHECK := 1
AERA_USE_LZ4_COMPRESSION := 1
AERA_DISPLAY_FORMAT_FILESYSTEMS_DEBUG_INFO := 1
AERA_WIPE_METADATA_AFTER_DATAFORMAT := 1
# Enable AERA WLAN stack (wpa_supplicant, wpa_cli, dhcptool, Wi-Fi UI & Wireless ADB)
AERA_ENABLE_WLAN := 1
OF_ENABLE_WLAN := 1
# Bundle AERA prebuilt busybox (required for Wi-Fi connection test ping + HTTPS wget in Plugin Store / Updater / Fonts)
AERA_USE_BUSYBOX_BINARY := 1
# AERA_USE_AIDL_BOOT_CONTROL := 1 (using vendor.sprd.hardware.boot@1.2-service)
AERA_FORCE_DATA_FORMAT_F2FS := 1
AERA_UNBIND_SDCARD_F2FS := 1
AERA_DYNAMIC_FULL_SIZE := 7969177600
AERA_VENDOR_BOOT_RECOVERY := 1
AERA_AB_DEVICE := 1
AERA_VIRTUAL_AB_DEVICE := 1
