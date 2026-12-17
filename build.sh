#!/usr/bin/env bash
# Build LineageOS 19.1 for dandelion from a LineageOS 19.1 source tree.
# Usage (from the top of the source tree):
#   /path/to/this/repo/build.sh <official MIUI recovery zip>
# Environment:
#   DUMP=<dir>        where the official firmware is dumped (default ../miui-dump)
#   SECURE_ADB=1      build with ADB authorization (default: insecure, for bring-up)
#   KEYS=<dir>        signing keys (default ~/.android-certs; skipped if missing)
set -eo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MIUI_ZIP="${1:?path to the official MIUI V12.5.16.0.RCZMIXM recovery zip}"
DUMP="${DUMP:-$PWD/../miui-dump}"
KEYS="${KEYS:-$HOME/.android-certs}"

export LC_ALL=C
export PATH="$PWD/prebuilts/python/linux-x86/2.7.5/bin:$PATH"
export USE_CCACHE=1
export CCACHE_EXEC=$(command -v ccache || true)
export LINEAGE_BUILDTYPE=UNOFFICIAL
[ "${SECURE_ADB:-0}" = 1 ] || export WITH_ADB_INSECURE=true

# 1. Device tree (written from scratch, in this repo)
rsync -a --delete "$REPO_DIR/device/xiaomi/dandelion/" device/xiaomi/dandelion/

# 2. Framework patch (brightness); already applied patches are skipped
device/xiaomi/dandelion/patches/apply.sh

# 3. Dump the official firmware and generate vendor/xiaomi/dandelion with extract_utils
if [ ! -d "$DUMP/vendor/etc" ]; then
    mkdir -p "$DUMP"
    for p in system vendor product; do
        "$REPO_DIR/scripts/make-partition-img.sh" "$MIUI_ZIP" "$p" "$DUMP/$p.img"
        mkdir -p "$DUMP/$p" && debugfs -R "rdump / $DUMP/$p" "$DUMP/$p.img" >/dev/null 2>&1
    done
fi
device/xiaomi/dandelion/extract-files.sh "$DUMP"

# 4. Build (lunch, not breakfast: nothing is fetched by roomservice)
source build/envsetup.sh
lunch lineage_dandelion-userdebug
BUILD_JOBS="${BUILD_JOBS:-$(nproc)}"
mka bacon -j"$BUILD_JOBS"

# 5. Boot-critical check: platform policy must compile with the official vendor policy
device/xiaomi/dandelion/check-sepolicy.sh "$DUMP/vendor"

# 6. Sign with your own keys
if [ -d "$KEYS" ]; then
    "$REPO_DIR/scripts/sign-build.sh" "$KEYS"
else
    echo "No keys in $KEYS: the build is signed with the public AOSP test keys."
fi
