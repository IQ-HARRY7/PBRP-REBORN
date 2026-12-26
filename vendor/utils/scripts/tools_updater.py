#!/usr/bin/env python3
#
# Copyright (C) 2020-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#
# Modernized PBRP Tools Updater (dry-run by default, SHA-256 verification gate,
# no automatic git push, no embedded tokens).

import argparse
import hashlib
import json
import os
import re
import sys
import urllib.request

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
VENDOR_UTILS_DIR = os.path.dirname(SCRIPT_DIR)
DEFAULT_TOOLS_JSON = os.path.join(VENDOR_UTILS_DIR, "pb_tools.json")
DEFAULT_OUT_DIR = os.path.join(VENDOR_UTILS_DIR, "PBRP", "tools")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def load_manifest(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def resolve_release_asset(entry, timeout=20):
    repo = entry["gh_repo"]
    tag = entry["tag_name"]
    api_url = f"https://api.github.com/repos/{repo}/releases/tags/{tag}"
    req = urllib.request.Request(api_url, headers={"Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    pattern = entry["asset_name"].replace("{tag}", re.escape(tag))
    is_regex = str(entry.get("regex", "false")).lower() == "true"
    for asset in data.get("assets", []):
        name = asset.get("name", "")
        if (is_regex and re.fullmatch(pattern, name)) or (not is_regex and name == entry["asset_name"].replace("{tag}", tag)):
            return asset.get("browser_download_url"), name
    return None, None


def main(argv=None):
    parser = argparse.ArgumentParser(description="Inspect or fetch pinned PBRP external tools with license/SHA-256 gates.")
    parser.add_argument("--manifest", default=DEFAULT_TOOLS_JSON)
    parser.add_argument("--out-dir", default=DEFAULT_OUT_DIR)
    parser.add_argument("--download", action="store_true", help="Actually download assets (requires expected sha256 in manifest)")
    args = parser.parse_args(argv)

    tools = load_manifest(args.manifest)
    if not isinstance(tools, list):
        raise SystemExit("ERROR: pb_tools.json must be a JSON array")

    os.makedirs(args.out_dir, exist_ok=True) if args.download else None
    rc = 0
    for entry in tools:
        name = entry.get("name", "unknown")
        zip_name = entry.get("zip_name", "")
        expected_sha = entry.get("sha256", "")
        status = entry.get("redistribution_status", "unknown")
        lic = entry.get("license", "unverified")
        print(f"- {name}: {entry.get('gh_repo')}@{entry.get('tag_name')} -> {zip_name} [license={lic}, status={status}]")
        if not args.download:
            continue
        if not expected_sha:
            print(f"  [SKIP] {name}: missing pinned 'sha256' in manifest (required for verified download)")
            rc = 1
            continue
        if "verify" in lic.lower() or "isolated" in status.lower():
            print(f"  [SKIP] {name}: license/redistribution gate unresolved")
            rc = 1
            continue
        url, asset_name = resolve_release_asset(entry)
        if not url:
            print(f"  [ERROR] {name}: matching asset not found in upstream release")
            rc = 1
            continue
        dst = os.path.join(args.out_dir, zip_name)
        urllib.request.urlretrieve(url, dst)
        actual_sha = sha256_file(dst)
        if actual_sha.lower() != expected_sha.lower():
            os.unlink(dst)
            print(f"  [ERROR] {name}: SHA-256 mismatch for {asset_name} (expected {expected_sha}, got {actual_sha})")
            rc = 1
        else:
            print(f"  [OK] {name}: verified {dst} ({actual_sha})")
    return rc


if __name__ == "__main__":
    sys.exit(main())
