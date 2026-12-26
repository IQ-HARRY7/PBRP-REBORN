#!/usr/bin/env python3
#
# Python script for PBRP's Official Devices (offline-safe).
#
# Copyright (C) 2018 PitchBlack Recovery Project <pitchblackrecovery@gmail.com>
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#

import json
import os
import sys
import urllib.request

DEFAULT_URL = "https://raw.githubusercontent.com/PitchBlackRecoveryProject/vendor_utils/pb/pb_devices.json"
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
LOCAL_JSON = os.path.join(SCRIPT_DIR, "pb_devices.json")


def invalid_arguments():
    raise SystemExit(
        "PB_DEVICES.PY: Use proper arguments.\n\n"
        "Available Commands:\n"
        "  pb_devices.py verify <vendor> <codename> [maintainer]\n"
        "  pb_devices.py print_all [--fetch]\n"
    )


def load_devices(fetch=False):
    if fetch:
        with urllib.request.urlopen(DEFAULT_URL, timeout=15) as response:
            return json.loads(response.read().decode("utf-8"))
    for candidate in (LOCAL_JSON, "/tmp/pb_devices.json"):
        if os.path.isfile(candidate):
            with open(candidate, "r", encoding="utf-8") as f:
                return json.load(f)
    return {}


def print_all_official(fetch=False):
    data = load_devices(fetch=fetch)
    for vendor_devices in data.values():
        if isinstance(vendor_devices, dict):
            for codename in vendor_devices:
                print(codename)
    return 0


def verify_device(vendor, codename, show_maintainer=False):
    data = load_devices(fetch=False)
    if not isinstance(data, dict):
        return 1

    matched_vendor = None
    matched_codename = None

    if vendor.casefold() != "all":
        for v in data:
            if v.casefold() == vendor.casefold():
                matched_vendor = v
                break
        if matched_vendor is None:
            return 1
        for c in data.get(matched_vendor, {}):
            if c.casefold() == codename.casefold():
                matched_codename = c
                break
        if matched_codename is None:
            return 1
    else:
        for v, devices in data.items():
            if not isinstance(devices, dict):
                continue
            for c in devices:
                if c.casefold() == codename.casefold():
                    matched_vendor = v
                    matched_codename = c
                    break
            if matched_codename is not None:
                break
        if matched_codename is None:
            return 1

    if show_maintainer:
        entry = data[matched_vendor][matched_codename]
        print(entry.get("maintainer", "Unofficial") if isinstance(entry, dict) else "Unofficial")
    return 0


def main(argv):
    if len(argv) >= 2 and argv[1] == "print_all":
        return print_all_official(fetch=("--fetch" in argv[2:]))
    if len(argv) < 4 or argv[1] != "verify":
        invalid_arguments()

    vendor = argv[2]
    codename = argv[3]
    show_maintainer = len(argv) >= 5 and argv[4].lower() in ("1", "true", "yes")
    if not show_maintainer:
        print("PB_DEVICES: Detected Codename:", codename)
        print("PB_DEVICES: Detected Vendor:", vendor)
    return verify_device(vendor, codename, show_maintainer=show_maintainer)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
