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
export PATH="$HOST/bin:$PATH"

TF=$(ls -t "$OUT"/obj/PACKAGING/target_files_intermediates/*-target_files-*.zip | head -1)
echo "target files: $TF"

# Every APEX in the build gets its own payload key and container certificate.
apex_args=()
missing=0
while read -r line; do
    name=$(sed -E 's/^name="([^"]+)\.apex".*/\1/' <<<"$line")
    [ -z "$name" ] || [ "$name" = "$line" ] && continue
    if [ ! -f "$KEYS/$name.pem" ]; then
        echo "missing key for APEX $name"; missing=1; continue
    fi
    apex_args+=(--extra_apks "$name.apex=$KEYS/$name"
                --extra_apex_payload_key "$name.apex=$KEYS/$name.pem")
done < <(unzip -p "$TF" META/apexkeys.txt)
[ "$missing" = 0 ] || { echo "generate the missing APEX keys first"; exit 1; }

sign_target_files_apks -o -d "$KEYS" \
    --avb_vbmeta_key "$KEYS/avb.pem" --avb_vbmeta_algorithm SHA256_RSA4096 \
    --avb_recovery_key "$KEYS/avb.pem" --avb_recovery_algorithm SHA256_RSA4096 \
    "${apex_args[@]}" \
    "$TF" "$OUT/signed-target_files.zip"

name=$(basename "$(ls -t "$OUT"/lineage-*-UNOFFICIAL-dandelion.zip 2>/dev/null | head -1)" .zip)
name=${name:-lineage-dandelion}
ota_from_target_files -k "$KEYS/releasekey" --block --backup=true \
    "$OUT/signed-target_files.zip" "$OUT/$name-signed.zip"
img_from_target_files "$OUT/signed-target_files.zip" "$OUT/signed-img.zip"
echo "signed OTA: $OUT/$name-signed.zip"
echo "signed images (recovery, vbmeta, ...): $OUT/signed-img.zip"
