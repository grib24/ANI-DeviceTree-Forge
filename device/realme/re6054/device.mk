LOCAL_PATH := device/realme/re6054

# Dynamic Partitions & Shipping API Level
PRODUCT_SHIPPING_API_LEVEL := 34
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true

# A/B & Virtual A/B Support
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    product \
    system \
    system_ext \
    vendor \
    vendor_boot \
    init_boot \
    vendor_dlkm \
    system_dlkm

PRODUCT_PACKAGES += \
    update_engine_sideload \
    otapreopt_script

# Fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd

# AERA 16.0 runtime requirements (libandroidfw -> libincfs.so, wpa_supplicant -> secureclock-V1-ndk, AeraGpu -> libnativewindow, A17 HAL compat -> libaera_a17_compat, logd -> task_profiles.json)
PRODUCT_PACKAGES += \
    libincfs \
    libnativewindow \
    libaera_a17_compat \
    android.hardware.security.secureclock-V1-ndk

PRODUCT_COPY_FILES += \
    system/core/libprocessgroup/profiles/task_profiles.json:recovery/root/system/etc/task_profiles.json

PRODUCT_SOONG_NAMESPACES += device/realme/re6054

PRODUCT_PACKAGES += \
    storageproxyd_recovery

# Enable root ADB without RSA prompt in recovery
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.adb.secure=0 \
    persist.sys.usb.config=adb \
    sys.usb.config=adb

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.ums9230_latte.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.ums9230_latte.rc
