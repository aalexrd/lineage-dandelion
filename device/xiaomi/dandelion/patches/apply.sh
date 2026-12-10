#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Apply the device's patches to LineageOS source projects. Run from the top of
# the source tree after every repo sync. Already applied patches are skipped.

set -e
PATCHES="$(cd "$(dirname "$0")" && pwd)"
TOP="$(pwd)"
cd "$PATCHES"
for patch in $(find . -name '*.patch' | sort); do
    project="$(dirname "${patch#./}")"
    if git -C "$TOP/$project" apply --check --reverse "$PATCHES/$patch" 2>/dev/null; then
        echo "already applied: $project/$(basename "$patch")"
    else
        git -C "$TOP/$project" apply --index "$PATCHES/$patch"
        echo "applied: $project/$(basename "$patch")"
    fi
done
