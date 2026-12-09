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
```
mkdir src && cd src
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --depth=1
mkdir -p .repo/local_manifests && cp ../local_manifests/dandelion.xml .repo/local_manifests/
repo sync -c -j4 --no-tags --no-clone-bundle
../build.sh
```
Needs the AOSP build packages, 16 GB RAM or swap, and about 150 GB of disk.

## Status
Work in progress; not yet booted on a device. Flash at your own risk and keep a stock backup.
