#!/usr/bin/env bash
set -euo pipefail
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Reproducible PBRP REBORN (Android 16+) source tree assembler.
# Uses the verified OrangeFox fox_16.0 manifest baseline as the recovery
# foundation, layers PBRP's vendor_pb, vendor_utils, recovery_layer,
# theme XMLs + pinned binary assets, and applies minimal scoped patches.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR=""
JOBS=4
VERIFY_ONLY=0
SKIP_ASSETS=0

# Pinned upstream baselines verified during bring-up (2026-12-26)
FOX_MANIFEST_URL="https://gitlab.com/OrangeFox/Manifest.git"
FOX_MANIFEST_BRANCH="fox_16.0"
FOX_MANIFEST_SHA="57c0eb5f6bba9474940d4009cb54388af89ad716"
PBRP_RECOVERY_URL="https://github.com/PitchBlackRecoveryProject/android_bootable_recovery.git"
PBRP_RECOVERY_BRANCH="android-14.0"
PBRP_RECOVERY_SHA="4ea56986534da92b29c73ea1907e10e3c0d5ef50"

usage() {
    cat <<EOF
Usage: $0 --path <absolute_path> [options]

Options:
  -p, --path <dir>     Absolute path for the Android 16 PBRP workspace (required)
  -j, --jobs <n>       repo sync concurrency (default: ${JOBS})
      --skip-assets    Do not fetch PNG/TTF theme assets from PBRP android-14.0
      --verify-only    Print pinned revisions and validate host prerequisites only
  -h, --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--path) TARGET_DIR="${2:-}"; shift 2 ;;
        -j|--jobs) JOBS="${2:-}"; shift 2 ;;
        --skip-assets) SKIP_ASSETS=1; shift ;;
        --verify-only) VERIFY_ONLY=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "ERROR: Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
done

echo "=== PBRP REBORN Android 16+ Sync ==="
echo "Host arch:          $(uname -m)"
echo "OrangeFox baseline: ${FOX_MANIFEST_URL} (${FOX_MANIFEST_BRANCH} @ ${FOX_MANIFEST_SHA})"
echo "PBRP asset ref:     ${PBRP_RECOVERY_URL} (${PBRP_RECOVERY_BRANCH} @ ${PBRP_RECOVERY_SHA})"

if [[ "$(uname -m)" != "x86_64" ]]; then
    echo "WARNING: AOSP 16.0 host prebuilts target linux-x86_64."
    echo "         Full compilation requires an x86_64 Linux build host."
fi

if [[ "$VERIFY_ONLY" -eq 1 ]]; then
    for tool in git repo python3 patch bash; do
        if command -v "$tool" >/dev/null 2>&1; then
            echo "  [OK] $tool -> $(command -v "$tool")"
        else
            echo "  [MISSING] $tool"
        fi
    done
    exit 0
fi

if [[ -z "$TARGET_DIR" || "${TARGET_DIR:0:1}" != "/" ]]; then
    echo "ERROR: --path must be an absolute directory path." >&2
    exit 1
fi

command -v repo >/dev/null 2>&1 || {
    echo "ERROR: 'repo' tool is not installed. See https://source.android.com/docs/setup/reference/repo" >&2
    exit 1
}

mkdir -p "$TARGET_DIR/.repo/local_manifests"
cd "$TARGET_DIR"

echo "--- Initializing OrangeFox fox_16.0 base manifest (shallow) ---"
repo init --depth=1 -u "$FOX_MANIFEST_URL" -b "$FOX_MANIFEST_BRANCH"

echo "--- Installing PBRP OEM/SoC-agnostic local manifest ---"
cp -f "$REPO_ROOT/manifest/pbrp.xml" "$TARGET_DIR/.repo/local_manifests/pbrp.xml"

echo "--- Syncing repositories (this requires substantial disk and bandwidth) ---"
repo sync -c -j"$JOBS" --no-clone-bundle --no-tags

echo "--- Installing PBRP vendor_pb and vendor_utils overlays ---"
rm -rf "$TARGET_DIR/vendor/pb" "$TARGET_DIR/vendor/utils"
cp -a "$REPO_ROOT/pbrp/vendor_pb" "$TARGET_DIR/vendor/pb"
cp -a "$REPO_ROOT/pbrp/vendor_utils" "$TARGET_DIR/vendor/utils"

echo "--- Installing PBRP recovery layer (Heart of PBRP + branding + theme XMLs) ---"
cp -f "$REPO_ROOT/pbrp/recovery_layer/pbfun.hpp" "$TARGET_DIR/bootable/recovery/pbfun.hpp"
cp -f "$REPO_ROOT/pbrp/recovery_layer/pbfun.cpp" "$TARGET_DIR/bootable/recovery/pbfun.cpp"
cp -f "$REPO_ROOT/pbrp/recovery_layer/pb_compat.hpp" "$TARGET_DIR/bootable/recovery/pb_compat.hpp"
cp -f "$REPO_ROOT/pbrp/recovery_layer/pbrp_branding.mk" "$TARGET_DIR/bootable/recovery/pbrp_branding.mk"

if [[ "$SKIP_ASSETS" -eq 0 ]]; then
    echo "--- Fetching PBRP portrait_hdpi PNG/TTF assets from pinned android-14.0 baseline ---"
    ASSET_TMP="$(mktemp -d)"
    trap 'rm -rf "$ASSET_TMP"' EXIT
    git clone --depth=1 --branch "$PBRP_RECOVERY_BRANCH" "$PBRP_RECOVERY_URL" "$ASSET_TMP/pbrp14"
    ACTUAL_SHA="$(git -C "$ASSET_TMP/pbrp14" rev-parse HEAD)"
    if [[ "$ACTUAL_SHA" != "$PBRP_RECOVERY_SHA" ]]; then
        echo "WARNING: PBRP android-14.0 HEAD moved ($ACTUAL_SHA != $PBRP_RECOVERY_SHA)."
        echo "         Verify new commits before shipping."
    fi
    rm -rf "$TARGET_DIR/bootable/recovery/gui/theme"
    cp -a "$ASSET_TMP/pbrp14/gui/theme" "$TARGET_DIR/bootable/recovery/gui/theme"
fi

echo "--- Overlaying sanitized FoxUiEngine-compatible PBRP theme XMLs ---"
mkdir -p "$TARGET_DIR/bootable/recovery/gui/theme/portrait_hdpi" \
         "$TARGET_DIR/bootable/recovery/gui/theme/common/languages" \
         "$TARGET_DIR/bootable/recovery/gui/theme/common/fonts"
cp -f "$REPO_ROOT/pbrp/recovery_layer/gui/theme/portrait_hdpi/"*.xml \
      "$TARGET_DIR/bootable/recovery/gui/theme/portrait_hdpi/"
cp -f "$REPO_ROOT/pbrp/recovery_layer/gui/theme/common/portrait.xml" \
      "$TARGET_DIR/bootable/recovery/gui/theme/common/portrait.xml"
cp -f "$REPO_ROOT/pbrp/recovery_layer/gui/theme/common/languages/en.xml" \
      "$TARGET_DIR/bootable/recovery/gui/theme/common/languages/en.xml"
cp -f "$REPO_ROOT/pbrp/recovery_layer/gui/theme/common/fonts/OFL.txt" \
      "$TARGET_DIR/bootable/recovery/gui/theme/common/fonts/OFL.txt"

echo "--- Applying minimal scoped patches ---"
apply_patch() {
    local dir="$1"
    local patch_file="$2"
    if git -C "$dir" apply --reverse --check "$patch_file" >/dev/null 2>&1; then
        echo "  [ALREADY APPLIED] $patch_file -> $dir"
    else
        git -C "$dir" apply --check "$patch_file"
        git -C "$dir" apply "$patch_file"
        echo "  [APPLIED] $patch_file -> $dir"
    fi
}

apply_patch "$TARGET_DIR/bootable/recovery" "$REPO_ROOT/pbrp/patches/bootable_recovery/0001-pbrp-integration.patch"
apply_patch "$TARGET_DIR/build/make" "$REPO_ROOT/pbrp/patches/build_make/0001-pbrp-build-hooks.patch"

echo "=== PBRP REBORN Android 16+ workspace ready at: $TARGET_DIR ==="
echo "Next: add your device tree under .repo/local_manifests/, then:"
echo "  cd $TARGET_DIR"
echo "  export PB_BUILD_DEVICE=<device>"
echo "  source build/envsetup.sh"
echo "  lunch twrp_<device>-bp2a-eng   # or pb_<device>-bp2a-eng"
echo "  mka pbrp"
