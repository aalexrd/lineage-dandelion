#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from the device
$(call inherit-product, device/xiaomi/dandelion/device.mk)

# Inherit some common LineageOS stuff
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

TARGET_BOOT_ANIMATION_RES := 720

PRODUCT_NAME := lineage_dandelion
PRODUCT_DEVICE := dandelion
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi 10A
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

# Official build identity (MIUI V12.5.16.0.RCZMIXM, Redmi 10A global)
PRODUCT_BUILD_PROP_OVERRIDES += \
    TARGET_DEVICE=dandelion \
    PRODUCT_NAME=dandelion_global2 \
    PRIVATE_BUILD_DESC="dandelion_global2-user 11 RP1A.200720.011 V12.5.16.0.RCZMIXM release-keys"

BUILD_FINGERPRINT := Redmi/dandelion_global2/dandelion:11/RP1A.200720.011/V12.5.16.0.RCZMIXM:user/release-keys
