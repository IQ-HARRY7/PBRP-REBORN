#!/usr/bin/env bash
set -euo pipefail
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Manifest-native Android repo orchestrator for PBRP REBORN (Android 16+).
#
# This script does NOT perform post-sync rm -rf / copy / ad-hoc symlink
# overlays. PBRP-REBORN is declared as a first-class repo project in
# pbrp.xml (included by root default.xml) with directory <linkfile> entries managed directly by repo.
#
# This script does NOT compile or build recovery images.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR=""
JOBS=4
VERIFY_ONLY=0
PROJECT_ONLY=0
SKIP_BUILD_MAKE_PATCH=0
LOCAL_MANIFEST_SRC="${REPO_ROOT}/pbrp.xml"
PBRP_PROJECT_PATH="pbrp-reborn"

FOX_MANIFEST_URL="https://gitlab.com/OrangeFox/Manifest.git"
FOX_MANIFEST_BRANCH="fox_16.0"
EXPECTED_FOX_MANIFEST_SHA="57c0eb5f6bba9474940d4009cb54388af89ad716"
EXPECTED_PBRP_REMOTE="https://github.com/IQ-HARRY7/PBRP-REBORN"

# Ensure user-installed repo launcher is discoverable when present.
if [[ -x "${HOME}/.local/bin/repo" ]] && ! command -v repo >/dev/null 2>&1; then
    export PATH="${HOME}/.local/bin:${PATH}"
fi

usage() {
    cat <<EOF
Usage: $0 --path <absolute_path> [options]

Options:
  -p, --path <dir>            Absolute path to new or existing PBRP repo workspace (required)
  -j, --jobs <n>              repo sync concurrency (default: ${JOBS})
      --project-only          Low-storage mode: sync only '${PBRP_PROJECT_PATH}' (no full AOSP sync)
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
echo "PBRP project path:         ${PBRP_PROJECT_PATH}"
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

# Guard against silently reusing an unrelated non-empty directory.
if [[ -d "$TARGET_DIR" ]]; then
    if [[ -n "$(ls -A "$TARGET_DIR" 2>/dev/null)" ]] && [[ ! -d "${TARGET_DIR}/.repo" ]]; then
        echo "ERROR: Target directory is non-empty and not a repo client: ${TARGET_DIR}" >&2
        exit 1
    fi
    if [[ -d "${TARGET_DIR}/.repo/manifests" ]]; then
        existing_url="$(git -C "${TARGET_DIR}/.repo/manifests" remote get-url origin 2>/dev/null || true)"
        if [[ -n "$existing_url" && "$existing_url" != "$FOX_MANIFEST_URL" ]]; then
            echo "ERROR: Existing repo client uses unexpected manifest URL: ${existing_url}" >&2
            exit 1
        fi
    fi
fi

command -v repo >/dev/null 2>&1 || {
    echo "ERROR: 'repo' tool is not installed or not in PATH." >&2
    exit 1
}

mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

if [[ ! -d ".repo/manifests" ]]; then
    echo "--- Initializing OrangeFox fox_16.0 manifest ---"
    repo init --depth=1 -u "$FOX_MANIFEST_URL" -b "$FOX_MANIFEST_BRANCH"
else
    echo "--- Reusing existing repo client at ${TARGET_DIR} ---"
fi

ACTUAL_MANIFEST_SHA="$(git -C .repo/manifests rev-parse HEAD)"
echo "Resolved manifest HEAD:    ${ACTUAL_MANIFEST_SHA}"
if [[ "$ACTUAL_MANIFEST_SHA" != "$EXPECTED_FOX_MANIFEST_SHA" ]]; then
    echo "ERROR: Manifest commit mismatch!" >&2
    echo "  Expected: ${EXPECTED_FOX_MANIFEST_SHA}" >&2
    echo "  Actual:   ${ACTUAL_MANIFEST_SHA}" >&2
    echo "Audit upstream OrangeFox/Manifest changes before updating EXPECTED_FOX_MANIFEST_SHA." >&2
    exit 1
fi

echo "--- Installing PBRP local manifest overlay ---"
mkdir -p ".repo/local_manifests"
cp -f "$LOCAL_MANIFEST_SRC" ".repo/local_manifests/pbrp.xml"

echo "--- Validating composed manifest (duplicate path & linkfile check) ---"
COMPOSED_MANIFEST="${TARGET_DIR}/pbrp_composed_manifest.xml"
repo manifest > "$COMPOSED_MANIFEST"

python3 - "$COMPOSED_MANIFEST" "$PBRP_PROJECT_PATH" <<'PY'
import sys, xml.etree.ElementTree as ET
manifest_path, pbrp_path = sys.argv[1], sys.argv[2]
root = ET.parse(manifest_path).getroot()
seen_paths = {}
pbrp_found = None
link_dests = {}
for proj in root.findall("project"):
    p = proj.attrib.get("path", proj.attrib.get("name", ""))
    if p in seen_paths:
        raise SystemExit(f"ERROR: Duplicate project path '{p}' ({seen_paths[p]} vs {proj.attrib.get('name')})")
    seen_paths[p] = proj.attrib.get("name", "")
    if p == pbrp_path:
        pbrp_found = proj
    for lf in proj.findall("linkfile"):
        dest = lf.attrib.get("dest", "")
        if dest in link_dests:
            raise SystemExit(f"ERROR: Duplicate linkfile dest '{dest}' ({link_dests[dest]} vs {p})")
        link_dests[dest] = p
if pbrp_found is None:
    raise SystemExit(f"ERROR: PBRP project '{pbrp_path}' missing from composed manifest!")
for req in ("bootable/recovery", "vendor/pb", "vendor/utils"):
    if req in seen_paths:
        raise SystemExit(f"ERROR: Workspace path '{req}' is still owned by project '{seen_paths[req]}'")
    if link_dests.get(req) != pbrp_path:
        raise SystemExit(f"ERROR: Expected linkfile dest '{req}' owned by '{pbrp_path}', got '{link_dests.get(req)}'")
print(f"Manifest validation OK: {len(seen_paths)} projects, '{pbrp_path}' owns bootable/recovery, vendor/pb, vendor/utils via linkfile.")
PY

echo "--- Running repo sync ---"
if [[ "$PROJECT_ONLY" -eq 1 ]]; then
    repo sync -c -j"$JOBS" --no-clone-bundle --no-tags "$PBRP_PROJECT_PATH"
else
    repo sync -c -j"$JOBS" --no-clone-bundle --no-tags
fi

echo "--- Verifying PBRP checkout and linkfiles ---"
if [[ ! -d "${TARGET_DIR}/${PBRP_PROJECT_PATH}/.git" ]] && [[ ! -f "${TARGET_DIR}/${PBRP_PROJECT_PATH}/.git" ]]; then
    echo "ERROR: Expected Git checkout missing at ${TARGET_DIR}/${PBRP_PROJECT_PATH}" >&2
    exit 1
fi

PBRP_HEAD="$(git -C "${TARGET_DIR}/${PBRP_PROJECT_PATH}" rev-parse HEAD)"
PBRP_REMOTE_URL="$(git -C "${TARGET_DIR}/${PBRP_PROJECT_PATH}" remote get-url pbrp 2>/dev/null || git -C "${TARGET_DIR}/${PBRP_PROJECT_PATH}" remote get-url origin 2>/dev/null || true)"
PBRP_BRANCH="$(git -C "${TARGET_DIR}/${PBRP_PROJECT_PATH}" branch --show-current || true)"

case "$PBRP_REMOTE_URL" in
    "${EXPECTED_PBRP_REMOTE}"|"${EXPECTED_PBRP_REMOTE}.git") ;;
    *)
        echo "ERROR: Unexpected PBRP remote URL: ${PBRP_REMOTE_URL}" >&2
        exit 1
        ;;
esac

for rel in "bootable/recovery" "vendor/pb" "vendor/utils"; do
    dest="${TARGET_DIR}/${rel}"
    expected_target="${TARGET_DIR}/${PBRP_PROJECT_PATH}/${rel}"
    if [[ ! -L "$dest" ]]; then
        echo "ERROR: Expected repo-managed symlink missing at ${dest}" >&2
        exit 1
    fi
    resolved="$(readlink -f "$dest")"
    expected_resolved="$(readlink -f "$expected_target")"
    if [[ "$resolved" != "$expected_resolved" ]]; then
        echo "ERROR: Symlink mismatch for ${dest}: resolved=${resolved}, expected=${expected_resolved}" >&2
        exit 1
    fi
    if [[ "$resolved" != "${TARGET_DIR}/"* ]]; then
        echo "ERROR: Symlink escapes repo workspace: ${resolved}" >&2
        exit 1
    fi
    echo "  [OK] ${rel} -> ${resolved}"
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

PINNED_MANIFEST="${TARGET_DIR}/pbrp_pinned_manifest.xml"
if [[ "$PROJECT_ONLY" -eq 1 ]]; then
    # In project-only mode the other ~412 upstream projects are intentionally
    # not checked out, so `repo manifest -r` cannot resolve their HEADs.
    # Emit a scoped pinned manifest recording the exact synced PBRP commit.
    python3 - "$COMPOSED_MANIFEST" "$PINNED_MANIFEST" "$PBRP_PROJECT_PATH" "$PBRP_HEAD" <<'PY'
import sys, xml.etree.ElementTree as ET
src, dst, pbrp_path, pbrp_head = sys.argv[1:]
tree = ET.parse(src)
root = tree.getroot()
for proj in root.findall("project"):
    if proj.attrib.get("path") == pbrp_path:
        upstream = proj.attrib.get("revision", "")
        if upstream:
            proj.attrib["upstream"] = upstream
        proj.attrib["revision"] = pbrp_head
tree.write(dst, encoding="UTF-8", xml_declaration=True)
PY
    PINNED_SCOPE="pbrp-reborn-only"
else
    repo manifest -r -o "$PINNED_MANIFEST"
    PINNED_SCOPE="full-manifest"
fi

REPORT_JSON="${TARGET_DIR}/pbrp_sync_report.json"
python3 - "$REPORT_JSON" "$TARGET_DIR" "$FOX_MANIFEST_URL" "$FOX_MANIFEST_BRANCH" "$ACTUAL_MANIFEST_SHA" "$PBRP_PROJECT_PATH" "$PBRP_REMOTE_URL" "$PBRP_BRANCH" "$PBRP_HEAD" "$PROJECT_ONLY" "$PINNED_SCOPE" <<'PY'
import json, sys, datetime
(out, target, fox_url, fox_branch, fox_sha, proj, pbrp_url, pbrp_branch, pbrp_head, proj_only, pinned_scope) = sys.argv[1:]
report = {
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
    "workspace": target,
    "mode": "project-only" if proj_only == "1" else "full-sync",
    "pinned_manifest_scope": pinned_scope,
    "orangefox_manifest": {
        "url": fox_url,
        "branch": fox_branch,
        "verified_sha": fox_sha,
    },
    "pbrp_project": {
        "path": proj,
        "remote_url": pbrp_url,
        "branch": pbrp_branch or "(detached)",
        "head_sha": pbrp_head,
        "linkfiles": ["bootable/recovery", "vendor/pb", "vendor/utils"],
    },
    "local_build_performed": False,
}
with open(out, "w", encoding="utf-8") as f:
    json.dump(report, f, indent=2)
    f.write("\n")
print(json.dumps(report, indent=2))
PY

echo "=== Sync validation complete ==="
echo "Pinned manifest saved to: ${PINNED_MANIFEST}"
echo "Sync report saved to:     ${REPORT_JSON}"
echo "Note: No local build was performed."
