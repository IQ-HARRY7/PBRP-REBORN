#!/usr/bin/env bash
set -euo pipefail
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Optional Android repo helper for PBRP REBORN (Android 16+).
# Standard usage needs NO script — run directly:
#   repo init --depth=1 -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0
#   repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags
#
# Checks out bootable/recovery, vendor/pb, and vendor/utils as REAL repo
# directories (branches recovery-16.0, vendor-pb-16.0, vendor-utils-16.0) — NOT
# symlinks — so AOSP 16 Soong (FollowSymlinks=false) resolves
# //bootable/recovery/... visibility rules cleanly.
#
# This script does NOT compile or build recovery images.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR=""
JOBS=4
VERIFY_ONLY=0
PROJECT_ONLY=0
SKIP_BUILD_MAKE_PATCH=0
LOCAL_MANIFEST_SRC="${REPO_ROOT}/pbrp.xml"
PBRP_PROJECT_PATHS=("bootable/recovery" "vendor/pb" "vendor/utils")

FOX_MANIFEST_URL="https://gitlab.com/OrangeFox/Manifest.git"
FOX_MANIFEST_BRANCH="fox_16.0"
EXPECTED_FOX_MANIFEST_SHA="57c0eb5f6bba9474940d4009cb54388af89ad716"
EXPECTED_PBRP_REMOTE="https://github.com/IQ-HARRY7/PBRP-REBORN"

if [[ -x "${HOME}/.local/bin/repo" ]] && ! command -v repo >/dev/null 2>&1; then
    export PATH="${HOME}/.local/bin:${PATH}"
fi

usage() {
    cat <<EOF
Usage: $0 --path <absolute_path> [options]

Options:
  -p, --path <dir>            Absolute path to new or existing PBRP repo workspace (required)
  -j, --jobs <n>              repo sync concurrency (default: ${JOBS})
      --project-only          Low-storage mode: sync only bootable/recovery, vendor/pb, vendor/utils
      --local-manifest <xml>  Override local manifest file (default: pbrp.xml)
      --skip-build-make-patch Do not apply patches/build_make/0001-pbrp-build-hooks.patch
      --verify-only           Check prerequisites and pinned manifest settings only
  -h, --help                  Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--path) TARGET_DIR="${2:-}"; shift 2 ;;
        -j|--jobs) JOBS="${2:-}"; shift 2 ;;
        -j[0-9]*) JOBS="${1#-j}"; shift ;;
        --project-only) PROJECT_ONLY=1; shift ;;
        --local-manifest) LOCAL_MANIFEST_SRC="${2:-}"; shift 2 ;;
        --skip-build-make-patch) SKIP_BUILD_MAKE_PATCH=1; shift ;;
        --verify-only) VERIFY_ONLY=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "ERROR: Unknown argument: $1" >&2; usage; exit 1 ;;
    esac
done

echo "=== PBRP REBORN Manifest-Native Repo Sync ==="
echo "Host arch:                 $(uname -m)"
echo "OrangeFox manifest:        ${FOX_MANIFEST_URL}"
echo "OrangeFox branch:          ${FOX_MANIFEST_BRANCH}"
echo "Expected manifest SHA:     ${EXPECTED_FOX_MANIFEST_SHA}"
echo "PBRP local manifest:       ${LOCAL_MANIFEST_SRC}"
echo "PBRP project paths:        ${PBRP_PROJECT_PATHS[*]}"
echo "Mode:                      $([[ "$PROJECT_ONLY" -eq 1 ]] && echo project-only || echo full-sync)"

if [[ ! -f "$LOCAL_MANIFEST_SRC" ]]; then
    echo "ERROR: Local manifest not found: ${LOCAL_MANIFEST_SRC}" >&2
    exit 1
fi

if [[ "$VERIFY_ONLY" -eq 1 ]]; then
    missing=0
    for tool in git repo python3 patch bash; do
        if command -v "$tool" >/dev/null 2>&1; then
            echo "  [OK] ${tool} -> $(command -v "$tool")"
        else
            echo "  [MISSING] ${tool}"
            missing=1
        fi
    done
    exit "$missing"
fi

if [[ -z "$TARGET_DIR" || "${TARGET_DIR:0:1}" != "/" ]]; then
    echo "ERROR: --path must be an absolute directory path." >&2
    exit 1
fi

if [[ -d "$TARGET_DIR" ]]; then
    if [[ -n "$(ls -A "$TARGET_DIR" 2>/dev/null)" ]] && [[ ! -d "${TARGET_DIR}/.repo" ]]; then
        echo "ERROR: Target directory is non-empty and not a repo client: ${TARGET_DIR}" >&2
        exit 1
    fi
fi

command -v repo >/dev/null 2>&1 || {
    echo "ERROR: 'repo' tool is not installed or not in PATH." >&2
    exit 1
}

mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

if [[ ! -d ".repo/manifests" ]]; then
    repo init --depth=1 -u "$FOX_MANIFEST_URL" -b "$FOX_MANIFEST_BRANCH"
fi

ACTUAL_MANIFEST_SHA="$(git -C .repo/manifests rev-parse HEAD)"
echo "Resolved manifest HEAD:    ${ACTUAL_MANIFEST_SHA}"
if [[ "$ACTUAL_MANIFEST_SHA" != "$EXPECTED_FOX_MANIFEST_SHA" ]]; then
    echo "ERROR: Manifest commit mismatch (expected ${EXPECTED_FOX_MANIFEST_SHA}, got ${ACTUAL_MANIFEST_SHA})." >&2
    exit 1
fi

mkdir -p ".repo/local_manifests"
cp -f "$LOCAL_MANIFEST_SRC" ".repo/local_manifests/pbrp.xml"

COMPOSED_MANIFEST="${TARGET_DIR}/pbrp_composed_manifest.xml"
repo manifest > "$COMPOSED_MANIFEST"

python3 - "$COMPOSED_MANIFEST" <<'PY'
import sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
seen = {}
for proj in root.findall("project"):
    p = proj.attrib.get("path", proj.attrib.get("name", ""))
    if p in seen:
        raise SystemExit(f"ERROR: Duplicate project path '{p}' ({seen[p]} vs {proj.attrib.get('name')})")
    seen[p] = proj.attrib.get("name", "")
if "pbrp-reborn" in seen:
    raise SystemExit("ERROR: Legacy 'pbrp-reborn' monorepo checkout must not exist (breaks Soong visibility)")
for req in ("bootable/recovery", "vendor/pb", "vendor/utils"):
    if req not in seen:
        raise SystemExit(f"ERROR: Missing real-directory project '{req}'")
print(f"Manifest validation OK: {len(seen)} projects, real directories for bootable/recovery, vendor/pb, vendor/utils.")
PY

if [[ "$PROJECT_ONLY" -eq 1 ]]; then
    repo sync -c -j"$JOBS" --no-clone-bundle --no-tags "${PBRP_PROJECT_PATHS[@]}"
else
    repo sync -c -j"$JOBS" --no-clone-bundle --no-tags
fi

for rel in "${PBRP_PROJECT_PATHS[@]}"; do
    dest="${TARGET_DIR}/${rel}"
    if [[ -L "$dest" || ! -d "$dest" ]]; then
        echo "ERROR: Expected real directory (not symlink) at ${dest}" >&2
        exit 1
    fi
    head="$(git -C "$dest" rev-parse HEAD)"
    echo "  [OK] ${rel} (real dir) @ ${head}"
done

if [[ "$PROJECT_ONLY" -eq 0 && "$SKIP_BUILD_MAKE_PATCH" -eq 0 ]]; then
    PATCH_FILE="${REPO_ROOT}/patches/build_make/0001-pbrp-build-hooks.patch"
    if [[ -d "${TARGET_DIR}/build/make" ]]; then
        if git -C "${TARGET_DIR}/build/make" apply --reverse --check "$PATCH_FILE" >/dev/null 2>&1; then
            echo "  [ALREADY APPLIED] build/make hook patch"
        else
            git -C "${TARGET_DIR}/build/make" apply --check "$PATCH_FILE"
            git -C "${TARGET_DIR}/build/make" apply "$PATCH_FILE"
            echo "  [APPLIED] build/make hook patch"
        fi
    fi
fi

echo "=== Sync validation complete (no local build performed) ==="
