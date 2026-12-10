#!/usr/bin/env bash
# Build LineageOS 18.1 for dandelion from a LineageOS 18.1 source tree.
# Usage (from the top of the source tree):
#   /path/to/this/repo/build.sh <official MIUI recovery zip>
set -eo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MIUI_ZIP="${1:?path to the official MIUI V12.5.16.0.RCZMIXM recovery zip}"
DUMP="${DUMP:-$PWD/../miui-dump}"

export LC_ALL=C
export PATH="$PWD/prebuilts/python/linux-x86/2.7.5/bin:$PATH"
export USE_CCACHE=1
export CCACHE_EXEC=$(command -v ccache || true)
export LINEAGE_BUILDTYPE=UNOFFICIAL

# 1. Device tree (written from scratch, in this repo)
rsync -a --delete "$REPO_DIR/device/xiaomi/dandelion/" device/xiaomi/dandelion/

# 2. Dump the official firmware and generate vendor/xiaomi/dandelion with extract_utils
if [ ! -d "$DUMP/vendor/etc" ]; then
    mkdir -p "$DUMP"
    for p in system vendor product; do
        "$REPO_DIR/scripts/make-partition-img.sh" "$MIUI_ZIP" "$p" "$DUMP/$p.img"
        mkdir -p "$DUMP/$p" && debugfs -R "rdump / $DUMP/$p" "$DUMP/$p.img" >/dev/null 2>&1
    done
fi
device/xiaomi/dandelion/extract-files.sh "$DUMP"

# 3. Build (lunch, not breakfast: nothing is fetched by roomservice)
source build/envsetup.sh
lunch lineage_dandelion-userdebug
mka bacon -j"$(nproc)"

# 4. Boot-critical check: platform policy must compile with the official vendor policy
device/xiaomi/dandelion/check-sepolicy.sh "$DUMP/vendor"
