#!/usr/bin/env bash
# Build LineageOS 18.1 for Redmi 9A/10A (dandelion). Run from the source root.
set -eo pipefail
export LC_ALL=C
export PATH="$PWD/prebuilts/python/linux-x86/2.7.5/bin:$PATH"
export USE_CCACHE=1
export CCACHE_EXEC=$(command -v ccache || true)
export LINEAGE_BUILDTYPE=UNOFFICIAL
export ALLOW_MISSING_DEPENDENCIES=true
export BUILD_BROKEN_MISSING_REQUIRED_MODULES=true
source build/envsetup.sh
breakfast dandelion userdebug
mka bacon -j"$(nproc)"
