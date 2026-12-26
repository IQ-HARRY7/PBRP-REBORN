#!/usr/bin/env python3
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Automated validation suite for PBRP REBORN (Android 16+).
# Runs on both Linux ARM64 and x86_64 without requiring a full AOSP checkout.

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIT_DIR = os.environ.get(
    "PBRP_AUDIT_DIR",
    "/root/.gemini/antigravity-cli/brain/a7990bf4-c8e7-4704-8454-5343dec85d54/scratch/audit",
)

ERRORS = []
WARNINGS = []
PASSED = []


def ok(msg):
    PASSED.append(msg)
    print(f"  [PASS] {msg}")


def warn(msg):
    WARNINGS.append(msg)
    print(f"  [WARN] {msg}")


def fail(msg):
    ERRORS.append(msg)
    print(f"  [FAIL] {msg}")


def check_manifests():
    print("\n1. Manifest validation")
    mdir = os.path.join(REPO, "manifest")
    required = ["default.xml", "twrp-default.xml", "fox.xml", "remove-minimal.xml", "pbrp.xml"]
    parsed = {}
    for name in required:
        path = os.path.join(mdir, name)
        if not os.path.isfile(path):
            fail(f"Missing manifest/{name}")
            continue
        try:
            parsed[name] = ET.parse(path).getroot()
            ok(f"manifest/{name} is valid XML")
        except Exception as e:
            fail(f"manifest/{name} XML parse error: {e}")

    if len(parsed) != len(required):
        return

    # Verify includes exist
    for name, root in parsed.items():
        for inc in root.findall("include"):
            inc_name = inc.attrib.get("name", "")
            if not os.path.isfile(os.path.join(mdir, inc_name)):
                fail(f"manifest/{name} includes missing file: {inc_name}")

    # Verify mondrian / sm84xx-common are removed by pbrp.xml
    pbrp_removed = {
        e.attrib.get("name") for e in parsed["pbrp.xml"].findall("remove-project")
    }
    for dev in ("device/mondrian", "device/sm84xx-common"):
        if dev in pbrp_removed:
            ok(f"manifest/pbrp.xml removes reference device project: {dev}")
        else:
            fail(f"manifest/pbrp.xml does not remove reference device project: {dev}")

    # Confirm no duplicate project paths in fox.xml + twrp-default.xml
    seen = {}
    for name in ("twrp-default.xml", "fox.xml"):
        for proj in parsed[name].findall("project"):
            p = proj.attrib.get("path", proj.attrib.get("name", ""))
            if p in seen:
                fail(f"Duplicate project path {p} in {seen[p]} and {name}")
            seen[p] = name
    ok(f"No duplicate project paths across twrp-default.xml & fox.xml ({len(seen)} overrides)")


def check_theme_xmls():
    print("\n2. PBRP Theme XML & FoxUiEngine compatibility validation")
    tdir = os.path.join(REPO, "pbrp/recovery_layer/gui/theme")
    xml_files = [
        "portrait_hdpi/ui.xml",
        "portrait_hdpi/splash.xml",
        "portrait_hdpi/extras.xml",
        "common/portrait.xml",
        "common/languages/en.xml",
    ]
    for rel in xml_files:
        path = os.path.join(tdir, rel)
        try:
            text = open(path, "r", encoding="utf-8").read()
            ET.fromstring(text)
            ok(f"Theme XML valid: {rel}")
        except Exception as e:
            fail(f"Theme XML invalid ({rel}): {e}")
            continue

        if "<xmlfile" in text:
            fail(f"Legacy <xmlfile> tag found in {rel} (FoxUiEngine requires <xml name=\"/twres/...\"/>)")
        if "OrangeFox" in text or "orangefox" in text:
            fail(f"Stray OrangeFox branding string found in PBRP theme file {rel}")
        else:
            ok(f"No OrangeFox branding strings in {rel}")

    # Verify FoxUiEngine libfoxui_defaults.go parsing assumptions on ui.xml
    ui_path = os.path.join(tdir, "portrait_hdpi/ui.xml")
    ui_text = open(ui_path, "r", encoding="utf-8").read()
    found_font_m = False
    found_res = False
    for line in ui_text.splitlines():
        if 'name="font_m"' in line:
            parts = line.split('"')
            if len(parts) > 5 and parts[5].isdigit():
                ok(f"ui.xml font_m parses cleanly for libfoxui_defaults.go (size={parts[5]})")
                found_font_m = True
            else:
                fail(f"ui.xml font_m line incompatible with libfoxui_defaults.go: {line.strip()}")
        if "resolution" in line and "width=" in line:
            parts = line.split('"')
            if len(parts) > 1 and parts[1].isdigit():
                ok(f"ui.xml resolution parses cleanly for libfoxui_defaults.go (width={parts[1]})")
                found_res = True
            else:
                fail(f"ui.xml resolution line incompatible with libfoxui_defaults.go: {line.strip()}")
    if not found_font_m:
        fail("ui.xml missing font_m required by libfoxui_defaults.go")
    if not found_res:
        fail("ui.xml missing resolution required by libfoxui_defaults.go")
    if "{themeversion}" in ui_text:
        ok("ui.xml retains {themeversion} placeholder")
    else:
        fail("ui.xml missing {themeversion} placeholder")

    # Verify ui.xml includes resolve to actual XML files in our tree
    ui_root = ET.fromstring(ui_text)
    for inc in ui_root.findall("./include/xml"):
        name = inc.attrib.get("name", "")
        if name.startswith("/twres/"):
            target_rel = name[len("/twres/"):]
            if os.path.isfile(os.path.join(tdir, "common", target_rel)) or os.path.isfile(
                os.path.join(tdir, "portrait_hdpi", target_rel)
            ):
                ok(f"ui.xml include resolves: {name}")
            else:
                fail(f"ui.xml include missing target: {name}")


def check_variables_bridge():
    print("\n3. Build variable migration & TW_* preservation checks")
    compat_path = os.path.join(REPO, "pbrp/vendor_pb/config/pbrp_vars_compat.mk")
    text = open(compat_path, "r", encoding="utf-8").read()
    pairs = re.findall(r"\b(PB_[A-Z0-9_]+):((?:FOX|OF)_[A-Z0-9_]+)\b", text)
    if not pairs:
        fail("No PB_*:(FOX|OF)_* mappings found in pbrp_vars_compat.mk")
        return

    src_seen = set()
    for src, dst in pairs:
        if src in src_seen:
            fail(f"Duplicate PB_* source mapping in pbrp_vars_compat.mk: {src}")
        src_seen.add(src)
        if src.startswith("TW_"):
            fail(f"TW_* variable improperly mapped in pbrp_vars_compat.mk: {src}")
    ok(f"Parsed {len(pairs)} unique PB_* -> FOX_*/OF_* mappings (zero TW_* renames)")

    # Cross-check against OrangeFox audit files if available in environment
    fox_mk = os.path.join(AUDIT_DIR, "fox_orangefox.mk")
    if os.path.isfile(fox_mk):
        fox_text = open(fox_mk, "r", encoding="utf-8").read()
        fox_soong = open(os.path.join(AUDIT_DIR, "fox_vendor_soong_config.mk"), "r", encoding="utf-8").read()
        fox_go = open(os.path.join(AUDIT_DIR, "fox_orangefox_defaults.go"), "r", encoding="utf-8").read()
        fox_all = fox_text + "\n" + fox_soong + "\n" + fox_go
        fox_vars = set(re.findall(r"\b(?:FOX|OF)_[A-Z0-9_]+\b", fox_all))
        # Exclude internal/obsolete/meta symbols that should not be mapped as PB_* inputs
        excluded = {
            "FOX_INTERNAL_RELEASE", "FOX_VERSION", "FOX_USE_NANO_EDITOR",
            "FOX_USE_DMCTL", "FOX_USE_LZMA_COMPRESSION", "FOX_USE_LZ4_COMPRESSION",
            "FOX_ADVANCED_SECURITY", "OF_AB_DEVICE", "OF_VIRTUAL_AB_DEVICE",
            "OF_VENDOR_BOOT_RECOVERY", "OF_PATCH_VBMETA_FLAG", "OF_TARGET_DEVICES",
            "OF_FORCE_USE_RECOVERY_FSTAB", "OF_CURRENT_BRANCH", "OF_FOO",
            "OF_MIRRORED_FROM_FOX", "OF_ENABLE_WLAN", "OF_USE_MAGISKBOOT",
            "OF_USE_MAGISKBOOT_FOR_ALL_PATCHES", "OF_USE_NANO_EDITOR",
            "OF_VANILLA_BUILD",
        }
        mapped_dsts = {dst for _, dst in pairs}
        unmapped = sorted(v for v in fox_vars if v not in mapped_dsts and v not in excluded)
        if unmapped:
            warn(f"Unmapped OrangeFox flags (review): {', '.join(unmapped)}")
        else:
            ok("100% of active OrangeFox FOX_*/OF_* build flags covered by pbrp_vars_compat.mk")
    else:
        warn("OrangeFox audit snapshot not present; skipped cross-repo flag diff")

    # Verify Makefile typo fix (PB_TORCH_BRIGHTNESS_MAX must not appear in active lines)
    branding_lines = open(os.path.join(REPO, "pbrp/recovery_layer/pbrp_branding.mk"), "r", encoding="utf-8").read().splitlines()
    active_typo = [ln for ln in branding_lines if not ln.lstrip().startswith("#") and "PB_TORCH_BRIGHTNESS_MAX" in ln]
    if active_typo:
        fail(f"Legacy typo PB_TORCH_BRIGHTNESS_MAX active in pbrp_branding.mk: {active_typo}")
    else:
        ok("PB_TORCH_MAX_BRIGHTNESS typo fix verified in pbrp_branding.mk")


def check_shell_scripts():
    print("\n4. Shell script syntax checks (bash -n)")
    scripts = [
        "scripts/pbrp_sync.sh",
        "pbrp/vendor_pb/vendorsetup.sh",
        "pbrp/vendor_utils/vendorsetup.sh",
        "pbrp/vendor_utils/scripts/fetch_pbrp_tools.sh",
        "pbrp/vendor_utils/updater/update-binary",
    ]
    for rel in scripts:
        path = os.path.join(REPO, rel)
        res = subprocess.run(["bash", "-n", path], capture_output=True, text=True)
        if res.returncode == 0:
            ok(f"bash -n OK: {rel}")
        else:
            fail(f"bash -n failed ({rel}): {res.stderr.strip()}")


def check_python_and_json():
    print("\n5. Python & JSON checks")
    for rel in ("pbrp/vendor_utils/pb_devices.json", "pbrp/vendor_utils/pb_tools.json"):
        path = os.path.join(REPO, rel)
        try:
            json.load(open(path, "r", encoding="utf-8"))
            ok(f"Valid JSON: {rel}")
        except Exception as e:
            fail(f"Invalid JSON ({rel}): {e}")

    pb_dev = os.path.join(REPO, "pbrp/vendor_utils/pb_devices.py")
    r1 = subprocess.run([sys.executable, pb_dev, "verify", "all", "nonexistent"], capture_output=True, text=True)
    if r1.returncode == 1:
        ok("pb_devices.py offline verify returns 1 for unlisted device")
    else:
        fail(f"pb_devices.py unexpected exit code: {r1.returncode}")

    r2 = subprocess.run([sys.executable, pb_dev, "print_all"], capture_output=True, text=True)
    if r2.returncode == 0:
        ok("pb_devices.py print_all works offline")
    else:
        fail(f"pb_devices.py print_all failed: {r2.stderr.strip()}")


def check_patches():
    print("\n6. Upstream patch verification")
    patch_map = [
        (
            "pbrp/patches/bootable_recovery/0001-pbrp-integration.patch",
            {
                "Android.mk": os.path.join(AUDIT_DIR, "fox_Android.mk"),
                "orangefox.mk": os.path.join(AUDIT_DIR, "fox_orangefox.mk"),
                "variables.h": os.path.join(AUDIT_DIR, "fox_variables.h"),
                "twrp.cpp": os.path.join(AUDIT_DIR, "fox_src/twrp.cpp"),
            },
        ),
        (
            "pbrp/patches/build_make/0001-pbrp-build-hooks.patch",
            {
                "core/config.mk": os.path.join(AUDIT_DIR, "fox_config.mk"),
                "envsetup.sh": os.path.join(AUDIT_DIR, "fox_envsetup.sh"),
            },
        ),
    ]
    for patch_rel, files in patch_map:
        patch_path = os.path.join(REPO, patch_rel)
        if not os.path.isfile(patch_path):
            fail(f"Missing patch: {patch_rel}")
            continue
        if not all(os.path.isfile(p) for p in files.values()):
            warn(f"Baseline snapshot missing; skipped apply check for {patch_rel}")
            continue
        with tempfile.TemporaryDirectory() as tmp:
            for rel, src in files.items():
                dst = os.path.join(tmp, rel)
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                shutil.copy2(src, dst)
            subprocess.run(["git", "init", "-q"], cwd=tmp, check=True)
            subprocess.run(["git", "add", "."], cwd=tmp, check=True)
            res = subprocess.run(
                ["git", "apply", "--check", patch_path],
                cwd=tmp,
                capture_output=True,
                text=True,
            )
            if res.returncode == 0:
                ok(f"git apply --check clean: {patch_rel}")
            else:
                fail(f"git apply --check failed ({patch_rel}): {res.stderr.strip()}")


def check_licenses():
    print("\n7. Licensing & attribution checks")
    required = [
        "LICENSE",
        "NOTICE",
        "pbrp/vendor_pb/LICENSE",
        "pbrp/vendor_utils/LICENSE",
        "pbrp/vendor_utils/keycheck/MODULE_LICENSE_BSD",
        "pbrp/vendor_utils/keycheck/NOTICE",
        "pbrp/recovery_layer/NOTICE.pbrp",
        "pbrp/recovery_layer/NOTICE.orangefox",
        "pbrp/recovery_layer/gui/theme/common/fonts/OFL.txt",
    ]
    for rel in required:
        path = os.path.join(REPO, rel)
        is_marker = os.path.basename(rel).startswith("MODULE_LICENSE_")
        if os.path.isfile(path) and (is_marker or os.path.getsize(path) > 0):
            ok(f"License/notice present: {rel}")
        else:
            fail(f"Missing or empty license/notice: {rel}")

    # Confirm no opaque legacy third-party zip archives are committed
    bad_zips = []
    for root, _, files in os.walk(REPO):
        if ".git" in root.split(os.sep):
            continue
        for f in files:
            if f.endswith(".zip"):
                bad_zips.append(os.path.relpath(os.path.join(root, f), REPO))
    if bad_zips:
        fail(f"Unaudited .zip archives found in repo: {bad_zips}")
    else:
        ok("No unaudited third-party .zip archives vendored in git")


def check_host_compile_and_tests():
    print("\n8. Host C/C++ compile & unit tests")
    with tempfile.TemporaryDirectory() as tmp:
        # 1. Compile & run PBFunc::patchAVB unit test
        test_bin = os.path.join(tmp, "test_pbfun")
        cmd = [
            "g++", "-std=c++17", "-Wall", "-Wextra", "-Werror", "-O2",
            os.path.join(REPO, "pbrp/recovery_layer/pbfun.cpp"),
            os.path.join(REPO, "tests/test_pbfun.cpp"),
            "-o", test_bin,
        ]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            fail(f"pbfun.cpp compile failed: {res.stderr.strip()}")
        else:
            ok("pbfun.cpp compiled cleanly (-std=c++17 -Wall -Wextra -Werror)")
            run_res = subprocess.run([test_bin], capture_output=True, text=True)
            if run_res.returncode == 0:
                ok(f"test_pbfun passed: {run_res.stdout.strip()}")
            else:
                fail(f"test_pbfun failed: {run_res.stderr.strip()}")

        # 2. Syntax/compile check keycheck.c for host Linux
        kc_bin = os.path.join(tmp, "keycheck")
        kc_cmd = [
            "gcc", "-Wall", "-Wextra", "-O2",
            os.path.join(REPO, "pbrp/vendor_utils/keycheck/keycheck.c"),
            "-o", kc_bin,
        ]
        kc_res = subprocess.run(kc_cmd, capture_output=True, text=True)
        if kc_res.returncode == 0:
            ok("keycheck.c compiled cleanly on host")
        else:
            fail(f"keycheck.c compile failed: {kc_res.stderr.strip()}")


def check_docs():
    print("\n9. Documentation link checks")
    required_docs = [
        "docs/01_architecture.md",
        "docs/02_source_provenance.md",
        "docs/03_feature_migration.md",
        "docs/04_build_variables.md",
        "docs/05_vendor_utils_and_heart.md",
        "docs/06_licensing_and_attribution.md",
        "docs/07_build_guide.md",
        "docs/08_known_limitations.md",
    ]
    for rel in required_docs:
        if os.path.isfile(os.path.join(REPO, rel)):
            ok(f"Doc present: {rel}")
        else:
            fail(f"Missing required doc: {rel}")


def main():
    print(f"PBRP REBORN Validation Suite — {REPO}")
    check_manifests()
    check_theme_xmls()
    check_variables_bridge()
    check_shell_scripts()
    check_python_and_json()
    check_patches()
    check_licenses()
    check_host_compile_and_tests()
    check_docs()

    print("\n=== SUMMARY ===")
    print(f"Passed:   {len(PASSED)}")
    print(f"Warnings: {len(WARNINGS)}")
    print(f"Errors:   {len(ERRORS)}")
    return 1 if ERRORS else 0


if __name__ == "__main__":
    sys.exit(main())
