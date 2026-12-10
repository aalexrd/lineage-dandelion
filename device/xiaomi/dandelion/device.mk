#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/dandelion

# Launch API level (official vendor: ro.product.first_api_level=29)
PRODUCT_SHIPPING_API_LEVEL := 29

# APEX: the official MIUI vendor sets ro.apex.updatable=true, so apexd only
# activates real .apex packages. Flattened APEXes would leave /apex empty and
# early-init (boringssl_self_test32 -> /system/bin/linker) reboots the device.
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

# VNDK: the official vendor is built against Android 11's VNDK (v30), while
# Android 12's own is v31. Ship the v30 snapshot APEX for the vendor.
PRODUCT_EXTRA_VNDK_VERSIONS := 30

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

# fastbootd in recovery, so logical partitions can be flashed over USB
PRODUCT_PACKAGES += \
    fastbootd \
    android.hardware.fastboot@1.0-impl-mock

# First-stage fstab in the boot ramdisk (ro.hardware is mt6765; mt6762 units
# exist in the dandelion family, so both names are provided)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6765:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt6765 \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6762:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt6762

# Recovery: USB gadget over configfs (the vendor's USB init is not mounted there)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.mt6765.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6765.rc \
    $(LOCAL_PATH)/recovery/root/init.recovery.mt6765.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6762.rc \
    $(LOCAL_PATH)/recovery/root/recovery_backlight.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/recovery_backlight.sh

# Init
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init/init.dandelion.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/init.dandelion.rc

# Hardware features. The official vendor runs the fingerprint HAL
# (biometrics.fingerprint@2.1, FPC) but MIUI declares the feature from its
# own system image, which this port replaces.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.fingerprint.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.fingerprint.xml

# Screen: 720x1600
TARGET_SCREEN_HEIGHT := 1600
TARGET_SCREEN_WIDTH := 720
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Bring-up (temporary): ADB on from early boot, so logs can be read before
# the UI works. For ADB without authorization, build with
# WITH_ADB_INSECURE=true (vendor/lineage/config/common.mk). Remove once stable.
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.sys.usb.config=adb

# Proprietary files
$(call inherit-product, vendor/xiaomi/dandelion/dandelion-vendor.mk)
