# LineageOS 18.1 (unofficial) for Redmi 9A / 10A (dandelion)

dandelion has no official LineageOS support, so this is an unofficial Android 11
(LineageOS 18.1) build using community trees. The kernel is the prebuilt one from the
device tree, and the vendor blobs come from the vendor tree.

| Piece | Source |
|---|---|
| Device tree | Redmi-MT6765/android_device_xiaomi_dandelion (lineage-18.1) |
| Vendor blobs | Redmi-MT6765/vendor_xiaomi_dandelion (lineage-18.1) |
| MTK sepolicy | PixelExperience/device_mediatek_sepolicy_vndr (eleven) |

## Build
Prereqs: AOSP build packages, git-lfs (needed for the prebuilt WebView), 16 GB RAM or swap, ~150 GB disk.

    mkdir src && cd src
    repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --depth=1 --git-lfs
    mkdir -p .repo/local_manifests && cp ../local_manifests/dandelion.xml .repo/local_manifests/
    repo sync -c -j4 --no-tags --no-clone-bundle
    # apply patches/ (device tree: empty lineage.dependencies, vendor: dex_import for the MTK jars)
    # extract the proprietary MTK IMS jars from the official stock ROM (not stored here):
    ../scripts/extract-mtk-jars.sh miui_DANDELIONC3L2Global_V12.5.16.0.RCZMIXM_*.zip vendor/xiaomi/dandelion
    ../build.sh

The jars come from the official Redmi 10A Global MIUI V12.5.16.0.RCZMIXM recovery zip
(https://cdnorg.d.miui.com/V12.5.16.0.RCZMIXM/miui_DANDELIONC3L2Global_V12.5.16.0.RCZMIXM_e004d17bcd_11.0.zip,
md5 e004d17bcd31d56b32b9e3c55f2f35d8).

## Flashing notes
The LineageOS zip is system-only ("keep original vendor partition"): it rewrites `system` and `product`
inside `super` and leaves `vendor` alone, so the phone needs the stock MIUI 12.5 (Android 11) vendor.
Bootloader must be unlocked. Back up your partitions first.

If the phone is not already on stock MIUI 12.5, flash the stock vendor first. It is built from the official
MIUI V12.5.16.0.RCZMIXM zip (the raw `vendor.new.dat.br` converted to an ext4 image; not stored here, see
`scripts/make-vendor-img.sh`):

    adb reboot fastboot            # fastbootd (dynamic partitions)
    fastboot flash vendor vendor-miui-V12.5.16.0.RCZMIXM.img
    # then in Lineage recovery: Apply update > ADB sideload > the LineageOS zip

Untested on hardware.

## Status
Builds successfully (lineage-18.1 UNOFFICIAL). **Not booted on a device yet**; expect to debug.
