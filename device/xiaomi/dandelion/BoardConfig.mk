#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Device tree for Xiaomi Redmi 10A (dandelion), written from scratch.
# Every value below comes from the official MIUI V12.5.16.0.RCZMIXM firmware
# (boot.img header, dynamic_partitions_op_list, fstab, vendor build.prop).
#
# This is a system-only build: LineageOS provides system + product, and the
# official MIUI 12.5 (Android 11) vendor partition already on the phone is kept.
#

DEVICE_PATH := device/xiaomi/dandelion

# Architecture
# The official vendor is 32-bit only (ro.vendor.product.cpu.abilist64 is empty
# in every official Android 11 dandelion ROM), so userspace is 32-bit ARM on a
# 64-bit kernel with 64-bit binder ("arm32 binder64").
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a53
TARGET_USES_64_BIT_BINDER := true

# Platform
TARGET_BOARD_PLATFORM := mt6765
TARGET_BOOTLOADER_BOARD_NAME := dandelion
TARGET_NO_BOOTLOADER := true

# Kernel: official prebuilt from the MIUI 12.5.16 boot.img. Xiaomi only
# published Android 10 kernel source (dandelion-q-oss), which does not match the
# Android 11 vendor, so the matching official binary is used.
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_INCLUDE_RECOVERY_DTBO := true

# Boot image header (matches the official boot.img header byte for byte)
BOARD_BOOT_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x40078000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x11a88000
BOARD_KERNEL_TAGS_OFFSET := 0x07808000
BOARD_DTB_OFFSET := 0x07808000
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)

# Official cmdline is "bootopt=64S3,32N2,64N2"; the build appends buildvariant.
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
# Bring-up aids (temporary): fall back to recovery if init fails, and keep
# Keep SELinux enforcing on boot.
BOARD_KERNEL_CMDLINE += androidboot.init_fatal_reboot_target=recovery
BOARD_KERNEL_CMDLINE += androidboot.selinux=enforcing
# The MIUI 4.19 kernel panics when Android 11's lmkd/cgroup setup uses PSI and
# memcg kernel-memory accounting, which MIUI itself never enables.
# (Same options as used by other ports for this SoC family.)
BOARD_KERNEL_CMDLINE += cgroup_disable=pressure
BOARD_KERNEL_CMDLINE += cgroup.memory=nokmem,nosocket
# Don't rate-limit init's /dev/kmsg logging (bring-up)
BOARD_KERNEL_CMDLINE += printk.devkmsg=on

# Partitions (sizes from the device / official firmware)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_USES_METADATA_PARTITION := true

BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
# Keep room for recovery-installed add-ons on vanilla builds. Match the
# established blossom/dandelion LineageOS system/product reservations and
# leave ext4 inode capacity for files added after the ROM is built. The OTA
# resizes these partitions within the existing MIUI super group.
ifneq ($(WITH_GMS),true)
BOARD_SYSTEMIMAGE_EXTFS_INODE_COUNT := -1
BOARD_SYSTEMIMAGE_PARTITION_RESERVED_SIZE := 1752350720
BOARD_PRODUCTIMAGE_EXTFS_INODE_COUNT := -1
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 614400000
endif
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
# Not the real cache size (not recorded in the official firmware). releasetools
# only needs a lower bound to size transfers; full OTAs never stash to /cache.
BOARD_CACHEIMAGE_PARTITION_SIZE := 67108864
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

TARGET_COPY_OUT_PRODUCT := product
# The stock vendor stays on the phone: no vendor image is built, so the OTA
# only resizes system/product inside super and keeps vendor untouched.
TARGET_COPY_OUT_VENDOR := vendor

# Dynamic partitions: super = 4831838208, group "main" = 4829741056
# (official dynamic_partitions_op_list)
BOARD_SUPER_PARTITION_SIZE := 4831838208
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 4829741056
BOARD_MAIN_PARTITION_LIST := system product

# Verified boot: our own vbmeta with verification disabled (unlocked bootloader)
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA2048
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt6765
# Recovery log on hardware: fb0 32 bpp, red offset 0, green 8, blue 16
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# SELinux: the official vendor policy already labels fuseblk; without this
# the platform and vendor genfscon rules conflict and init cannot load policy.
# (Verified with secilc against vendor/etc/selinux/vendor_sepolicy.cil.)
TARGET_HAS_FUSEBLK_SEPOLICY_ON_VENDOR := true

# VNDK: the platform builds its own (v31); the official vendor's v30 is added
# with PRODUCT_EXTRA_VNDK_VERSIONS in device.mk.
BOARD_VNDK_VERSION := current

# Inherit the proprietary files
include vendor/xiaomi/dandelion/BoardConfigVendor.mk
