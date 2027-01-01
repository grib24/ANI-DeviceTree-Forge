LOCAL_PATH := device/realme/re6054
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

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

# Recovery & HAL Packages
PRODUCT_PACKAGES += \
    update_engine_sideload \
    otapreopt_script \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd \
    libincfs \
    libnativewindow \
    libaera_a17_compat \
    android.hardware.security.secureclock-V1-ndk \
    storageproxyd_recovery \
    android.hardware.gatekeeper-service.aera

# Default Recovery Properties
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.adb.secure=0 \
    ro.product.device=re6054 \
    ro.product.vendor.device=re6054 \
    ro.recovery.usb.vid=18D1 \
    ro.recovery.usb.adb.pid=4EE7 \
    ro.recovery.usb.mtp.pid=4EE2 \
    ro.recovery.usb.fastboot.pid=4EE0 \
    sys.usb.configfs=1 \
    sys.usb.controller=musb-hdrc.1.auto \
    persist.sys.usb.config=adb \
    sys.usb.config=adb

# Copy files
PRODUCT_COPY_FILES += \
    system/core/libprocessgroup/profiles/task_profiles.json:recovery/root/system/etc/task_profiles.json \
    $(LOCAL_PATH)/recovery/root/init.recovery.ums9230_latte.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.ums9230_latte.rc
