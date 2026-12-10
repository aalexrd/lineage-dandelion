#!/usr/bin/env bash
# Sign a dandelion build with your own private keys (LineageOS "Signing builds").
# Run from the top of the source tree after `mka bacon` (or `mka target-files-package otatools`).
#
# Usage: sign-build.sh [keys dir, default ~/.android-certs]
#
# The keys dir must contain the platform/media/shared/networkstack/... keys,
# one <apex>.pem + <apex>.x509.pem/.pk8 pair per APEX, releasekey, and avb.pem.
# Never commit the keys; back them up, the same keys are needed for every update.
set -eo pipefail

KEYS="${1:-$HOME/.android-certs}"
OUT="${ANDROID_PRODUCT_OUT:-out/target/product/dandelion}"
HOST="${ANDROID_HOST_OUT:-out/host/linux-x86}"
# The source tree's own JDK, as the build uses (signapk needs java).
export PATH="$HOST/bin:$PWD/out/soong/host/linux-x86/bin:$PWD/prebuilts/jdk/jdk11/linux-x86/bin:$PATH"

TF=$(ls -t "$OUT"/obj/PACKAGING/target_files_intermediates/*-target_files-*.zip | head -1)
echo "target files: $TF"

# Every APEX that ships (.apex or compressed .capex) gets its own payload key
# and container certificate. Presigned ones (the CTS shim) are left alone.
apex_args=()
missing=0
keys_txt=$(unzip -p "$TF" META/apexkeys.txt)
for name in $(unzip -Z1 "$TF" | grep -E '\.c?apex$' | sed -E 's|.*/||; s/\.c?apex$//' | sort -u); do
    grep -q "^name=\"$name.apex\" public_key=\"PRESIGNED\"" <<<"$keys_txt" && continue
    if [ ! -f "$KEYS/$name.pem" ]; then
        echo "missing key for APEX $name"; missing=1; continue
    fi
    apex_args+=(--extra_apks "$name.apex=$KEYS/$name"
                --extra_apex_payload_key "$name.apex=$KEYS/$name.pem")
done
[ "$missing" = 0 ] || { echo "generate the missing APEX keys first"; exit 1; }

sign_target_files_apks -o -d "$KEYS" \
    --avb_vbmeta_key "$KEYS/avb.pem" --avb_vbmeta_algorithm SHA256_RSA4096 \
    "${apex_args[@]}" \
    "$TF" "$OUT/signed-target_files.zip"

name=$(basename "$(ls -t "$OUT"/lineage-*-UNOFFICIAL-dandelion.zip 2>/dev/null | head -1)" .zip)
name=${name:-lineage-dandelion}
ota_from_target_files -k "$KEYS/releasekey" --block --backup=true \
    "$OUT/signed-target_files.zip" "$OUT/$name-signed.zip"
# Only the images flashed with fastboot; system/product come from the OTA.
rm -rf "$OUT/signed-images" && mkdir -p "$OUT/signed-images"
unzip -o -j -q "$OUT/signed-target_files.zip" IMAGES/boot.img IMAGES/recovery.img \
    IMAGES/vbmeta.img IMAGES/dtbo.img -d "$OUT/signed-images"
echo "signed OTA: $OUT/$name-signed.zip"
echo "signed images: $OUT/signed-images (boot, recovery, vbmeta, dtbo)"
