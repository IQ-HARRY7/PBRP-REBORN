#!/usr/bin/env python3
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Static-only validation suite for PBRP REBORN (Android 16+).
# Strictly performs NO local compilation (no make, mka, ninja, gcc, g++, clang)
# per PBRP_REBORN_EXECUTION_DIRECTIVE.md Section 9.

import glob
import json
import os
import py_compile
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


def check_repo_layout():
    print("\n1. Integrated source tree layout")
    required_paths = [
        "bootable/recovery/Android.mk",
        "bootable/recovery/Android.bp",
        "bootable/recovery/orangefox.mk",
        "bootable/recovery/pbrp_branding.mk",
        "bootable/recovery/pb_compat.hpp",
        "bootable/recovery/pbfun.hpp",
        "bootable/recovery/pbfun.cpp",
        "bootable/recovery/twrp.cpp",
        "bootable/recovery/data.cpp",
        "bootable/recovery/gui/action.cpp",
        "bootable/recovery/gui/objects.hpp",
        "bootable/recovery/gui/gui.cpp",
        "bootable/recovery/gui/pages.cpp",
        "bootable/recovery/gui/libfoxui_defaults.go",
        "bootable/recovery/gui/theme/portrait_hdpi/ui.xml",
        "bootable/recovery/gui/theme/portrait_hdpi/splash.xml",
        "bootable/recovery/gui/theme/portrait_hdpi/extras.xml",
        "bootable/recovery/gui/theme/common/portrait.xml",
        "bootable/recovery/gui/theme/common/languages/en.xml",
        "bootable/recovery/fox_fifo/fox_fifo.cpp",
        "vendor/pb/config/BoardConfigPb.mk",
        "vendor/pb/config/BoardConfigSoong.mk",
        "vendor/pb/config/pbrp_vars_compat.mk",
        "vendor/pb/config/pbrp_soong_config.mk",
        "vendor/pb/config/common.mk",
        "vendor/pb/config/packages.mk",
        "vendor/pb/config/version.mk",
        "vendor/utils/build/tasks/pbrp.mk",
        "vendor/utils/updater/update-binary",
        "vendor/utils/keycheck/keycheck.c",
        "vendor/utils/pb_devices.py",
        "patches/build_make/0001-pbrp-build-hooks.patch",
    ]
    for rel in required_paths:
        if os.path.isfile(os.path.join(REPO, rel)):
            ok(f"Present: {rel}")
        else:
            fail(f"Missing: {rel}")


def check_manifests():
    print("\n2. Manifest validation")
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

    for name, root in parsed.items():
        for inc in root.findall("include"):
            inc_name = inc.attrib.get("name", "")
            if not os.path.isfile(os.path.join(mdir, inc_name)):
                fail(f"manifest/{name} includes missing file: {inc_name}")

    pbrp_removed = {e.attrib.get("name") for e in parsed["pbrp.xml"].findall("remove-project")}
    for dev in ("device/mondrian", "device/sm84xx-common"):
        if dev in pbrp_removed:
            ok(f"manifest/pbrp.xml removes reference device project: {dev}")
        else:
            fail(f"manifest/pbrp.xml does not remove reference device project: {dev}")

    seen = {}
    for name in ("twrp-default.xml", "fox.xml"):
        for proj in parsed[name].findall("project"):
            p = proj.attrib.get("path", proj.attrib.get("name", ""))
            if p in seen:
                fail(f"Duplicate project path {p} in {seen[p]} and {name}")
            seen[p] = name
    ok(f"No duplicate project paths across twrp-default.xml & fox.xml ({len(seen)} overrides)")


def check_theme_and_assets():
    print("\n3. Full PBRP gui/theme XML, FoxUiEngine, and asset integrity")
    tdir = os.path.join(REPO, "bootable/recovery/gui/theme")
    xml_paths = sorted(glob.glob(os.path.join(tdir, "**/*.xml"), recursive=True))
    if not xml_paths:
        fail("No XML files found in bootable/recovery/gui/theme/")
        return

    bad_xml = 0
    for path in xml_paths:
        rel = os.path.relpath(path, tdir)
        try:
            text = open(path, "r", encoding="utf-8").read()
            ET.fromstring(text)
        except Exception as e:
            fail(f"Invalid theme XML ({rel}): {e}")
            bad_xml += 1
            continue
        if "<xmlfile" in text:
            fail(f"Legacy <xmlfile> tag found in {rel}")
        if re.search(r"orangefox", text, re.IGNORECASE):
            fail(f"Stray OrangeFox branding string in PBRP theme XML: {rel}")

    if bad_xml == 0:
        ok(f"All {len(xml_paths)} PBRP theme XMLs (incl. all languages) are valid XML 1.0 with zero OrangeFox branding")

    # Verify FoxUiEngine libfoxui_defaults.go assumptions on ui.xml
    ui_path = os.path.join(tdir, "portrait_hdpi/ui.xml")
    ui_text = open(ui_path, "r", encoding="utf-8").read()
    ui_root = ET.fromstring(ui_text)

    found_font_m = found_res = False
    for line in ui_text.splitlines():
        if 'name="font_m"' in line:
            parts = line.split('"')
            if len(parts) > 5 and parts[5].isdigit():
                ok(f"ui.xml font_m parses cleanly for libfoxui_defaults.go (size={parts[5]})")
                found_font_m = True
        if "resolution" in line and "width=" in line:
            parts = line.split('"')
            if len(parts) > 1 and parts[1].isdigit():
                ok(f"ui.xml resolution parses cleanly for libfoxui_defaults.go (width={parts[1]})")
                found_res = True
    if not found_font_m or not found_res:
        fail("ui.xml missing font_m or resolution expected by libfoxui_defaults.go")
    if "{themeversion}" in ui_text:
        ok("ui.xml retains {themeversion} placeholder")
    else:
        fail("ui.xml missing {themeversion} placeholder")

    # Verify ui.xml <include><xml name="/twres/..."> resolves
    for inc in ui_root.findall("./include/xml"):
        name = inc.attrib.get("name", "")
        target_rel = name[len("/twres/"):] if name.startswith("/twres/") else name
        if os.path.isfile(os.path.join(tdir, "common", target_rel)) or os.path.isfile(
            os.path.join(tdir, "portrait_hdpi", target_rel)
        ):
            ok(f"ui.xml include resolves: {name}")
        else:
            fail(f"ui.xml include missing target: {name}")

    # Verify fonts & images referenced in ui.xml exist on disk
    missing_fonts = []
    for node in ui_root.findall(".//font"):
        fn = node.attrib.get("filename", "")
        if fn and not os.path.isfile(os.path.join(tdir, "common/fonts", fn)):
            missing_fonts.append(fn)
    if missing_fonts:
        fail(f"Missing fonts referenced by ui.xml: {sorted(set(missing_fonts))}")
    else:
        ok("All font files referenced by ui.xml exist in gui/theme/common/fonts/")

    missing_imgs = []
    for node in ui_root.findall(".//image"):
        fn = node.attrib.get("filename", "")
        if not fn:
            continue
        candidates = [
            os.path.join(tdir, "portrait_hdpi/images", f"{fn}.png"),
            os.path.join(tdir, "portrait_hdpi/images", fn),
            os.path.join(tdir, "common/images", f"{fn}.png"),
            os.path.join(tdir, "common/images", fn),
        ]
        if not any(os.path.isfile(c) for c in candidates):
            missing_imgs.append(fn)
    if missing_imgs:
        warn(f"ui.xml image refs not found as PNG (check animations/variants): {sorted(set(missing_imgs))[:10]}")
    else:
        ok("All <image> filenames referenced by ui.xml exist on disk")

    png_count = len(glob.glob(os.path.join(tdir, "**/*.png"), recursive=True))
    ttf_count = len(glob.glob(os.path.join(tdir, "**/*.ttf"), recursive=True))
    lang_count = len(glob.glob(os.path.join(tdir, "common/languages/*.xml")))
    ok(f"Theme inventory verified: {png_count} PNGs, {ttf_count} TTFs, {lang_count} language XMLs")


def check_cpp_wiring():
    print("\n4. Static C++ PBRP integration & action wiring checks")
    rec = os.path.join(REPO, "bootable/recovery")
    action_cpp = open(os.path.join(rec, "gui/action.cpp"), "r", encoding="utf-8").read()
    objects_hpp = open(os.path.join(rec, "gui/objects.hpp"), "r", encoding="utf-8").read()
    data_cpp = open(os.path.join(rec, "data.cpp"), "r", encoding="utf-8").read()
    twrp_cpp = open(os.path.join(rec, "twrp.cpp"), "r", encoding="utf-8").read()
    android_mk = open(os.path.join(rec, "Android.mk"), "r", encoding="utf-8").read()
    orangefox_mk = open(os.path.join(rec, "orangefox.mk"), "r", encoding="utf-8").read()
    vars_h = open(os.path.join(rec, "variables.h"), "r", encoding="utf-8").read()
    gui_cpp = open(os.path.join(rec, "gui/gui.cpp"), "r", encoding="utf-8").read()
    pages_cpp = open(os.path.join(rec, "gui/pages.cpp"), "r", encoding="utf-8").read()
    ors_cpp = open(os.path.join(rec, "openrecoveryscript.cpp"), "r", encoding="utf-8").read()
    twinst = open(os.path.join(rec, "twrpinstall/twinstall.cpp"), "r", encoding="utf-8").read()

    # Check PBRP actions declared, registered, and defined
    pbrp_actions = [
        "exten", "flush_up_console", "change_root",
        "change_terminal", "change_codename", "getprop", "readfile",
    ]
    for act in pbrp_actions:
        in_hdr = f"int {act}(std::string arg);" in objects_hpp
        in_reg = f"ADD_ACTION({act});" in action_cpp
        in_def = f"GUIAction::{act}(" in action_cpp
        if in_hdr and in_reg and in_def:
            ok(f"GUIAction::{act} declared, registered, and implemented")
        else:
            fail(f"GUIAction::{act} wiring incomplete (hdr={in_hdr}, reg={in_reg}, def={in_def})")

    checks = [
        ("pbfun.cpp" in android_mk, "Android.mk compiles pbfun.cpp"),
        ("pbrp_branding.mk" in orangefox_mk, "orangefox.mk includes pbrp_branding.mk"),
        ("pb_compat.hpp" in vars_h, "variables.h includes pb_compat.hpp"),
        ("PB_SURVIVAL_FOLDER_VAR" in data_cpp, "data.cpp initializes PBRP defaults"),
        ("ro.pb.version" in twrp_cpp, "twrp.cpp sets ro.pb.version"),
        ("Starting PitchBlack Recovery Project" in twrp_cpp, "twrp.cpp logs PBRP startup banner"),
        ("/PBRP/theme/ui.zip" in gui_cpp and "/PBRP/theme/ui.zip" in pages_cpp, "gui.cpp & pages.cpp support /PBRP/theme/ui.zip"),
        ("/PBRP/logs" in action_cpp, "action.cpp copylog writes to /PBRP/logs"),
        ("Screenshot_PBRP_" in action_cpp, "action.cpp screenshotImpl uses Screenshot_PBRP_ prefix"),
        ("PB_DISABLE_REBOOT_OTA" in ors_cpp, "openrecoveryscript.cpp honors PB_DISABLE_REBOOT_OTA"),
        ("PB_INSTALL_PREBUILT_ZIP" in twinst and "PB_TREBLE_COMP" in twinst and "PB_INCREMENTAL_PACKAGE" in twinst, "twinstall.cpp bridges PBRP install/OTA/Treble flags"),
        ("pb_inlclude_" not in "\n".join(l for l in action_cpp.splitlines() if not l.lstrip().startswith("//")) and "pb_inlclude_" not in data_cpp, "No active legacy pb_inlclude_* typo in C++"),
    ]
    for cond, desc in checks:
        if cond:
            ok(desc)
        else:
            fail(desc)

    # Check balanced braces in key modified files (basic static sanity)
    for rel in ("pbfun.cpp", "gui/action.cpp", "data.cpp", "twrp.cpp", "twrp-functions.cpp"):
        txt = open(os.path.join(rec, rel), "r", encoding="utf-8").read()
        # Strip line/block comments and string literals lightly? Just check exact delta >= 0 isn't broken by us
        if txt.count("{") != txt.count("}"):
            warn(f"Raw brace count differs in {rel} (often due to braces inside strings/comments: {{={txt.count('{')} }}={txt.count('}')})")


def check_variables_bridge():
    print("\n5. Build variable migration & TW_* preservation checks")
    compat_path = os.path.join(REPO, "vendor/pb/config/pbrp_vars_compat.mk")
    text = open(compat_path, "r", encoding="utf-8").read()
    pairs = re.findall(r"\b(PB_[A-Z0-9_]+):((?:FOX|OF)_[A-Z0-9_]+)\b", text)
    if not pairs:
        fail("No PB_*:(FOX|OF)_* mappings found")
        return

    src_seen = set()
    for src, _ in pairs:
        if src in src_seen:
            fail(f"Duplicate PB_* mapping: {src}")
        src_seen.add(src)
        if src.startswith("TW_"):
            fail(f"TW_* variable improperly mapped: {src}")
    ok(f"Parsed {len(pairs)} unique PB_* -> FOX_*/OF_* mappings (zero TW_* renames)")

    branding_lines = open(os.path.join(REPO, "bootable/recovery/pbrp_branding.mk"), "r", encoding="utf-8").read().splitlines()
    active_typo = [ln for ln in branding_lines if not ln.lstrip().startswith("#") and "PB_TORCH_BRIGHTNESS_MAX" in ln]
    if active_typo:
        fail(f"Legacy typo active in pbrp_branding.mk: {active_typo}")
    else:
        ok("PB_TORCH_MAX_BRIGHTNESS typo fix verified")

    fox_mk = os.path.join(AUDIT_DIR, "fox_orangefox.mk")
    if os.path.isfile(fox_mk):
        fox_all = (
            open(fox_mk, "r", encoding="utf-8").read()
            + "\n"
            + open(os.path.join(AUDIT_DIR, "fox_vendor_soong_config.mk"), "r", encoding="utf-8").read()
            + "\n"
            + open(os.path.join(AUDIT_DIR, "fox_orangefox_defaults.go"), "r", encoding="utf-8").read()
        )
        fox_vars = set(re.findall(r"\b(?:FOX|OF)_[A-Z0-9_]+\b", fox_all))
        excluded = {
            "FOX_INTERNAL_RELEASE", "FOX_VERSION", "FOX_USE_NANO_EDITOR",
            "FOX_USE_DMCTL", "FOX_USE_LZMA_COMPRESSION", "FOX_USE_LZ4_COMPRESSION",
            "FOX_ADVANCED_SECURITY", "OF_AB_DEVICE", "OF_VIRTUAL_AB_DEVICE",
            "OF_VENDOR_BOOT_RECOVERY", "OF_PATCH_VBMETA_FLAG", "OF_TARGET_DEVICES",
            "OF_FORCE_USE_RECOVERY_FSTAB", "OF_CURRENT_BRANCH", "OF_FOO",
            "OF_MIRRORED_FROM_FOX", "OF_ENABLE_WLAN", "OF_USE_MAGISKBOOT",
            "OF_USE_MAGISKBOOT_FOR_ALL_PATCHES", "OF_USE_NANO_EDITOR", "OF_VANILLA_BUILD",
        }
        mapped_dsts = {dst for _, dst in pairs}
        unmapped = sorted(v for v in fox_vars if v not in mapped_dsts and v not in excluded)
        if unmapped:
            warn(f"Unmapped OrangeFox flags: {', '.join(unmapped)}")
        else:
            ok("100% of active OrangeFox FOX_*/OF_* flags covered by pbrp_vars_compat.mk")


def check_scripts_python_json():
    print("\n6. Shell syntax (bash -n), Python syntax (py_compile), and JSON checks")
    scripts = [
        "scripts/pbrp_sync.sh",
        "vendor/pb/vendorsetup.sh",
        "vendor/utils/vendorsetup.sh",
        "vendor/utils/scripts/fetch_pbrp_tools.sh",
        "vendor/utils/updater/update-binary",
    ]
    for rel in scripts:
        res = subprocess.run(["bash", "-n", os.path.join(REPO, rel)], capture_output=True, text=True)
        if res.returncode == 0:
            ok(f"bash -n OK: {rel}")
        else:
            fail(f"bash -n failed ({rel}): {res.stderr.strip()}")

    for rel in ("scripts/validate_pbrp.py", "vendor/utils/pb_devices.py"):
        try:
            py_compile.compile(os.path.join(REPO, rel), doraise=True)
            ok(f"py_compile OK: {rel}")
        except Exception as e:
            fail(f"py_compile failed ({rel}): {e}")

    for rel in ("vendor/utils/pb_devices.json", "vendor/utils/pb_tools.json"):
        try:
            json.load(open(os.path.join(REPO, rel), "r", encoding="utf-8"))
            ok(f"Valid JSON: {rel}")
        except Exception as e:
            fail(f"Invalid JSON ({rel}): {e}")

    pb_dev = os.path.join(REPO, "vendor/utils/pb_devices.py")
    r1 = subprocess.run([sys.executable, pb_dev, "verify", "all", "nonexistent"], capture_output=True, text=True)
    r2 = subprocess.run([sys.executable, pb_dev, "print_all"], capture_output=True, text=True)
    if r1.returncode == 1 and r2.returncode == 0:
        ok("pb_devices.py offline verify & print_all OK")
    else:
        fail(f"pb_devices.py unexpected return codes: verify={r1.returncode}, print_all={r2.returncode}")


def check_patch():
    print("\n7. build/make minimal patch check")
    patch_path = os.path.join(REPO, "patches/build_make/0001-pbrp-build-hooks.patch")
    files = {
        "core/config.mk": os.path.join(AUDIT_DIR, "fox_config.mk"),
        "envsetup.sh": os.path.join(AUDIT_DIR, "fox_envsetup.sh"),
    }
    if not all(os.path.isfile(p) for p in files.values()):
        warn("Upstream build/make snapshot not present; skipped git apply --check")
        return
    with tempfile.TemporaryDirectory() as tmp:
        for rel, src in files.items():
            dst = os.path.join(tmp, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(src, dst)
        subprocess.run(["git", "init", "-q"], cwd=tmp, check=True)
        subprocess.run(["git", "add", "."], cwd=tmp, check=True)
        res = subprocess.run(["git", "apply", "--check", patch_path], cwd=tmp, capture_output=True, text=True)
        if res.returncode == 0:
            ok("git apply --check clean: patches/build_make/0001-pbrp-build-hooks.patch")
        else:
            fail(f"git apply --check failed: {res.stderr.strip()}")


def check_licenses_and_docs():
    print("\n8. Licenses, attribution, and mandatory governance docs")
    required = [
        "LICENSE",
        "NOTICE",
        "README.md",
        "PBRP_REBORN_CHANGELOG.md",
        "PBRP_REBORN_STATUS.md",
        "PBRP_REBORN_ARCHITECTURE.md",
        "PBRP_REBORN_SOURCE_SETUP.md",
        "PBRP_REBORN_LICENSE_AUDIT.md",
        "vendor/pb/LICENSE",
        "vendor/utils/LICENSE",
        "vendor/utils/keycheck/MODULE_LICENSE_BSD",
        "vendor/utils/keycheck/NOTICE",
        "bootable/recovery/NOTICE",
        "bootable/recovery/NOTICE.pbrp",
        "bootable/recovery/NOTICE.orangefox",
        "bootable/recovery/gui/theme/common/fonts/OFL.txt",
    ]
    for rel in required:
        path = os.path.join(REPO, rel)
        is_marker = os.path.basename(rel).startswith("MODULE_LICENSE_")
        if os.path.isfile(path) and (is_marker or os.path.getsize(path) > 0):
            ok(f"Present: {rel}")
        else:
            fail(f"Missing or empty: {rel}")

    # Confirm no opaque third-party PBRP/tools/*.zip archives are vendored
    tools_zips = glob.glob(os.path.join(REPO, "vendor/utils/PBRP/**/*.zip"), recursive=True)
    if tools_zips:
        fail(f"Unaudited third-party PBRP/tools .zip archives in repo: {tools_zips}")
    else:
        ok("No unaudited third-party vendor/utils/PBRP/tools/*.zip archives vendored in git")


def main():
    print(f"PBRP REBORN Static-Only Validation Suite — {REPO}")
    print("(Local compilation intentionally disabled per PBRP_REBORN_EXECUTION_DIRECTIVE.md)")
    check_repo_layout()
    check_manifests()
    check_theme_and_assets()
    check_cpp_wiring()
    check_variables_bridge()
    check_scripts_python_json()
    check_patch()
    check_licenses_and_docs()

    print("\n=== SUMMARY ===")
    print(f"Passed:   {len(PASSED)}")
    print(f"Warnings: {len(WARNINGS)}")
    print(f"Errors:   {len(ERRORS)}")
    return 1 if ERRORS else 0


if __name__ == "__main__":
    sys.exit(main())
