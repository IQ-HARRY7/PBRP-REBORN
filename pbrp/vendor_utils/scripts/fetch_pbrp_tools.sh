#!/usr/bin/env bash
set -euo pipefail
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#
# Optional helper to fetch external PBRP flashable tool archives defined in
# pb_tools.json into vendor/utils/PBRP/tools/. These third-party archives are
# intentionally NOT vendored in Git pending per-archive license and checksum
# verification (see docs/06_licensing_and_attribution.md).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOLS_JSON="${SCRIPT_DIR}/pb_tools.json"
OUT_DIR="${1:-${SCRIPT_DIR}/PBRP/tools}"

if [[ ! -f "$TOOLS_JSON" ]]; then
    echo "ERROR: Missing ${TOOLS_JSON}" >&2
    exit 1
fi

echo "Tool manifest: ${TOOLS_JSON}"
echo "Destination:   ${OUT_DIR}"
echo
python3 - "$TOOLS_JSON" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as f:
    tools = json.load(f)
for t in tools:
    print(f"- {t['name']} ({t['gh_repo']} @ {t['tag_name']}) -> {t['zip_name']} [{t.get('redistribution_status', 'unknown')}]")
PY
echo
echo "To avoid unverified third-party redistribution, download only the archives"
echo "you require directly from their canonical upstream release pages above,"
echo "verify their SHA-256 checksums, and place them in ${OUT_DIR}."
