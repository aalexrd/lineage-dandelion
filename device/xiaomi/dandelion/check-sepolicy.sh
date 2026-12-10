#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Compile the built platform policy together with the official vendor policy,
# with the same inputs init uses on first boot (split policy, no matching
# precompiled policy; see system/core/init/selinux.cpp). If this fails, the
# device cannot boot.
#
# Usage: check-sepolicy.sh <dumped official vendor dir> [<product out dir>]

set -e
VENDOR_DIR="${1:?path to dumped official vendor/}"
OUT="${2:-${ANDROID_PRODUCT_OUT:-out/target/product/dandelion}}"
SECILC="${ANDROID_HOST_OUT:-out/host/linux-x86}/bin/secilc"

V=$(cat "$VENDOR_DIR/etc/selinux/plat_sepolicy_vers.txt")
args=("$OUT/system/etc/selinux/plat_sepolicy.cil" "$OUT/system/etc/selinux/mapping/$V.cil")
for f in "$OUT/system/etc/selinux/mapping/$V.compat.cil" \
         "$OUT/system/system_ext/etc/selinux/system_ext_sepolicy.cil" \
         "$OUT/system/system_ext/etc/selinux/mapping/$V.cil" \
         "$OUT/system/system_ext/etc/selinux/mapping/$V.compat.cil" \
         "$OUT/product/etc/selinux/product_sepolicy.cil" \
         "$OUT/product/etc/selinux/mapping/$V.cil"; do
    [ -f "$f" ] && args+=("$f")
done
args+=("$VENDOR_DIR/etc/selinux/plat_pub_versioned.cil" "$VENDOR_DIR/etc/selinux/vendor_sepolicy.cil")

echo "vendor platform sepolicy version: $V"
printf '  %s\n' "${args[@]}"
"$SECILC" -m -M true -G -N -c 30 "${args[@]}" -o /dev/null -f /dev/null
echo "OK: platform policy compiles with the official vendor policy"
