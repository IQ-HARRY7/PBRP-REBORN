#!/usr/bin/env bash
set -euo pipefail
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Reproducible PBRP REBORN (Android 16+) source workspace assembler.
# Syncs the verified OrangeFox fox_16.0 / AOSP android-16.0.0_r1 foundation,
# overlays the integrated bootable/recovery/, vendor/pb/, and vendor/utils/
# trees directly from this repository, and applies the minimal build/make patch.
#
# NOTE: This script does NOT compile or build recovery images.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR=""
JOBS=4
VERIFY_ONLY=0
MODE="copy"

FOX_MANIFEST_URL="https://gitlab.com/OrangeFox/Manifest.git"
FOX_MANIFEST_BRANCH="fox_16.0"
FOX_MANIFEST_SHA="57c0eb5f6bba9474940d4009cb54388af89ad716"

usage() {
    cat <<EOF
Usage: $0 --path <absolute_path> [options]

Options:
  -p, --path <dir>     Absolute path for the Android 16 PBRP workspace (required)
  -j, --jobs <n>       repo sync concurrency (default: ${JOBS})
      --symlink        Symlink bootable/recovery, vendor/pb, and vendor/utils
                       from this checkout instead of copying (saves disk space)
      --verify-only    Print pinned revisions and check host prerequisites only
  -h, --help           Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--path) TARGET_DIR="${2:-}"; shift 2 ;;
        -j|--jobs) JOBS="${2:-}"; shift 2 ;;
        --symlink) MODE="symlink"; shift ;;
        --verify-only) VERIFY_ONLY=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "ERROR: Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
done

echo "=== PBRP REBORN Android 16+ Source Setup ==="
echo "Host arch:          $(uname -m)"
echo "OrangeFox baseline: ${FOX_MANIFEST_URL} (${FOX_MANIFEST_BRANCH} @ ${FOX_MANIFEST_SHA})"
echo "PBRP source root:   ${REPO_ROOT}"
echo "Overlay mode:       ${MODE}"

if [[ "$(uname -m)" != "x86_64" ]]; then
    echo "NOTE: Full AOSP 16.0 compilation targets linux-x86_64 hosts."
    echo "      Source sync and static validation work on ARM64; do not build locally."
fi

if [[ "$VERIFY_ONLY" -eq 1 ]]; then
    for tool in git repo python3 patch bash; do
        if command -v "$tool" >/dev/null 2>&1; then
            echo "  [OK] $tool -> $(command -v "$tool")"
        else
            echo "  [MISSING] $tool"
        fi
    done
    for dir in bootable/recovery vendor/pb vendor/utils manifest patches/build_make; do
        if [[ -d "${REPO_ROOT}/${dir}" ]]; then
            echo "  [OK] ${dir}"
        else
            echo "  [MISSING] ${dir}"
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

echo "--- Syncing upstream foundation repositories ---"
repo sync -c -j"$JOBS" --no-clone-bundle --no-tags

install_tree() {
    local rel="$1"
    rm -rf "${TARGET_DIR:?}/${rel}"
    mkdir -p "$(dirname "${TARGET_DIR}/${rel}")"
    if [[ "$MODE" == "symlink" ]]; then
        ln -s "${REPO_ROOT}/${rel}" "${TARGET_DIR}/${rel}"
        echo "  [LINKED] ${rel} -> ${REPO_ROOT}/${rel}"
    else
        cp -a "${REPO_ROOT}/${rel}" "${TARGET_DIR}/${rel}"
        echo "  [COPIED] ${rel}"
    fi
}

echo "--- Installing integrated PBRP trees ---"
install_tree "bootable/recovery"
install_tree "vendor/pb"
install_tree "vendor/utils"

echo "--- Applying minimal build/make hook patch ---"
PATCH_FILE="${REPO_ROOT}/patches/build_make/0001-pbrp-build-hooks.patch"
if git -C "$TARGET_DIR/build/make" apply --reverse --check "$PATCH_FILE" >/dev/null 2>&1; then
    echo "  [ALREADY APPLIED] build/make patch"
else
    git -C "$TARGET_DIR/build/make" apply --check "$PATCH_FILE"
    git -C "$TARGET_DIR/build/make" apply "$PATCH_FILE"
    echo "  [APPLIED] build/make patch"
fi

echo "=== Sync complete (no local build performed) ==="
echo "See ${REPO_ROOT}/PBRP_REBORN_SOURCE_SETUP.md for device tree setup and next steps."
