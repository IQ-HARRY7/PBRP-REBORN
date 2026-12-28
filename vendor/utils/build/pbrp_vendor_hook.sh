#!/bin/bash
#
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#
# PBRP wrapper around upstream vendor/recovery/OrangeFox_A16.sh.
# Keeps OrangeFox prebuilt binaries, libs, signing tools, and packing logic
# intact under the hood while branding user-facing build banners, progress
# output, output filenames (PBRP-<ver>-<type>-<device>.{img,zip}), and
# flashable zip ui_print messages as PitchBlack Recovery Project (PBRP).

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UTILS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TOP_DIR="$(cd "$UTILS_DIR/../.." && pwd)"
UPSTREAM_SCRIPT="$TOP_DIR/vendor/recovery/OrangeFox_A16.sh"
PBRP_BANNER="$UTILS_DIR/.pb.1"

if [ ! -f "$UPSTREAM_SCRIPT" ]; then
    echo "PBRP vendor hook ERROR: missing upstream script $UPSTREAM_SCRIPT" >&2
    exit 1
fi

# Resolve PBRP version/build type without exposing OrangeFox R12.x branding.
if [ -z "$PB_OUT_VER" ]; then
    if [ -n "$PB_MAIN_VERSION" ]; then
        PB_OUT_VER="$PB_MAIN_VERSION"
    elif [ -f "$TOP_DIR/bootable/recovery/pbrp_branding.mk" ]; then
        PB_OUT_VER="$(grep -m1 '^PB_MAIN_VERSION' "$TOP_DIR/bootable/recovery/pbrp_branding.mk" | sed -E 's/^[^=]*[:?]?=[[:space:]]*//; s/["'\'']//g; s/[[:space:]]+$//')"
    fi
    [ -z "$PB_OUT_VER" ] && PB_OUT_VER="4.0"
fi

if [ -z "$PB_OUT_TYPE" ]; then
    if [ -n "$PB_BUILD_TYPE" ]; then
        PB_OUT_TYPE="$PB_BUILD_TYPE"
    elif [ "$PB_OFFICIAL" = "true" ]; then
        PB_OUT_TYPE="OFFICIAL"
    elif [ "$BETA_BUILD" = "true" ]; then
        PB_OUT_TYPE="BETA"
    elif [ -n "$FOX_BUILD_TYPE" ]; then
        PB_OUT_TYPE="$FOX_BUILD_TYPE"
    else
        PB_OUT_TYPE="UNOFFICIAL"
    fi
fi

export PB_OUT_VER PB_OUT_TYPE PBRP_BANNER

PBRP_HOOK_TMP="$(mktemp -d "${TMPDIR:-/tmp}/pbrp_vendor.XXXXXX")"
trap 'rm -rf "$PBRP_HOOK_TMP"' EXIT
PATCHED_SCRIPT="$PBRP_HOOK_TMP/pbrp_vendor.sh"

# Transform a temporary copy so vendor/recovery remains unmodified upstream.
# FOX_VENDOR_PATH in OrangeFox_vendor.sh still resolves to vendor/recovery
# because TMP_VENDOR_PATH points there and installer/ exists there.
python3 - "$UPSTREAM_SCRIPT" "$PATCHED_SCRIPT" <<'PY'
import sys

src_path, dst_path = sys.argv[1], sys.argv[2]
with open(src_path, "r", encoding="utf-8", errors="surrogateescape") as f:
    text = f.read()

replacements = [
    (
        'FOX_OUT_NAME=OrangeFox-$FOX_BUILD-$FOX_DEVICE',
        'FOX_OUT_NAME=PBRP-"$PB_OUT_VER"-"$PB_OUT_TYPE"-"$FOX_DEVICE"',
    ),
    (
        'FOX_OUT_NAME=OrangeFox-"$FOX_BUILD"-"$FOX_BUILD_TYPE"-"$FOX_DEVICE"',
        'FOX_OUT_NAME=PBRP-"$PB_OUT_VER"-"$PB_OUT_TYPE"-"$FOX_DEVICE"',
    ),
    (
        'FOX_OUT_NAME=OrangeFox-"$FOX_BUILD"_"$FOX_VARIANT"-"$FOX_BUILD_TYPE"-"$FOX_DEVICE"',
        'FOX_OUT_NAME=PBRP-"$PB_OUT_VER"_"$FOX_VARIANT"-"$PB_OUT_TYPE"-"$FOX_DEVICE"',
    ),
    (
        'cat $FOX_VENDOR_PATH/Files/FoxBanner',
        'if [ -f "$PBRP_BANNER" ]; then cat "$PBRP_BANNER"; else echo "PitchBlack Recovery Project"; fi',
    ),
    (
        'Finished building OrangeFox',
        'Finished building PitchBlack Recovery Project',
    ),
    (
        'Building OrangeFox...',
        'Building PitchBlack Recovery Project...',
    ),
    (
        'Creating the OrangeFox zip installer',
        'Creating the PitchBlack Recovery Project zip installer',
    ),
    (
        'Build OrangeFox: FATAL ERROR!',
        'Build PitchBlack Recovery Project: FATAL ERROR!',
    ),
    (
        'OrangeFox build: Fatal ERROR!',
        'PBRP build: Fatal ERROR!',
    ),
    (
        'You cannot build OrangeFox without patching',
        'You cannot build PitchBlack Recovery Project without patching',
    ),
    (
        'Your build system is not properly patched for OrangeFox.',
        'Your build system is not properly patched for PBRP.',
    ),
    (
        '  # copy installer bins and script\n  $CP -pr $INST_DIR/* .',
        '  # copy installer bins and script\n'
        '  $CP -pr $INST_DIR/* .\n'
        '  if [ -f META-INF/com/google/android/update-binary ]; then\n'
        '     sed -i -E \\\n'
        '       -e "/(ui_print|abort)/s/OrangeFox \\(RELEASE_VER\\)/PBRP (${PB_OUT_VER}-${PB_OUT_TYPE})/g" \\\n'
        '       -e "/(ui_print|abort)/s/OrangeFox/PitchBlack Recovery Project/g" \\\n'
        '       -e "/^# Description:/s/OrangeFox Recovery/PitchBlack Recovery Project/g" \\\n'
        '       META-INF/com/google/android/update-binary\n'
        '  fi',
    ),
]

applied = []
missing = []
for old, new in replacements:
    if old in text:
        text = text.replace(old, new)
        applied.append(old.splitlines()[0][:50])
    else:
        missing.append(old.splitlines()[0][:50])

if missing:
    sys.stderr.write(
        "PBRP vendor hook WARNING: unmatched upstream patterns: "
        + ", ".join(missing)
        + "\n"
    )

with open(dst_path, "w", encoding="utf-8", errors="surrogateescape") as f:
    f.write(text)
PY

chmod +x "$PATCHED_SCRIPT"

# Allow syntax/dry-run verification without executing upstream build steps.
if [ "${PBRP_VENDOR_HOOK_DRY_RUN:-0}" = "1" ]; then
    echo "$PATCHED_SCRIPT"
    bash -n "$PATCHED_SCRIPT"
    cp "$PATCHED_SCRIPT" "$PBRP_HOOK_TMP.out"
    rm -rf "$PBRP_HOOK_TMP"
    trap - EXIT
    echo "DRY_RUN_OUT=$PBRP_HOOK_TMP.out"
    exit 0
fi

bash "$PATCHED_SCRIPT" "$@"
