# Inherit from common AOSP/TWRP configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/realme/re6054/device.mk)

PRODUCT_DEVICE := re6054
PRODUCT_NAME := twrp_re6054
PRODUCT_BRAND := realme
PRODUCT_MODEL := RMX3930
PRODUCT_MANUFACTURER := realme

BUILD_FINGERPRINT := realme/RMX3930RU/RE6054:16/BP2A.250605.031.A3/U.1793975991:user/release-keys
