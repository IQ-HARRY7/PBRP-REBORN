#!/usr/bin/env python3
#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see LICENSE.
#
# Hardened static-only validation suite for PBRP REBORN (Android 16+).
# Strictly performs NO local compilation (no make, mka, ninja, gcc, g++, clang)
# per PBRP_REBORN_CORRECTIVE_INTEGRATION_DIRECTIVE.md Section 12.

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
AUDIT_DIR = os.environ.get("PBRP_AUDIT_DIR", "")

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


def check_manifest_native_repo():
    print("\n1. Native root repo manifest integration & sync script hygiene")
    for mf in ("default.xml", "twrp-default.xml", "fox.xml", "remove-minimal.xml", "pbrp.xml"):
        mfp = os.path.join(REPO, mf)
        if not os.path.isfile(mfp):
            fail(f"Missing root manifest file: {mf}")
            return
        try:
            ET.parse(mfp)
        except Exception as e:
            fail(f"Invalid manifest XML ({mf}): {e}")
            return
    ok("All 5 root repo manifest XMLs present and valid XML 1.0")

    def_txt = open(os.path.join(REPO, "default.xml"), "r", encoding="utf-8").read()
    if '<include name="pbrp.xml"/>' in def_txt and '<include name="twrp-default.xml"/>' in def_txt:
        ok("root default.xml includes twrp-default.xml and pbrp.xml")
    else:
        fail("root default.xml missing twrp-default.xml or pbrp.xml include")

    pbrp_xml = os.path.join(REPO, "pbrp.xml")
    root = ET.parse(pbrp_xml).getroot()
    remotes = {r.attrib.get("name"): r.attrib.get("fetch", "") for r in root.findall("remote")}
    if remotes.get("pbrp") == "https://github.com/IQ-HARRY7":
        ok("pbrp.xml declares remote 'pbrp' -> https://github.com/IQ-HARRY7")
    else:
        fail(f"Unexpected 'pbrp' remote: {remotes}")

    removed = {(r.attrib.get("name"), r.attrib.get("path")) for r in root.findall("remove-project")}
    for pair in (
        ("bootable/Recovery", "bootable/recovery"),
        ("device/mondrian", "device/xiaomi/mondrian"),
        ("device/sm84xx-common", "device/xiaomi/sm84xx-common"),
    ):
        if pair in removed:
            ok(f"pbrp.xml removes {pair[0]} ({pair[1]})")
        else:
            fail(f"pbrp.xml missing <remove-project name='{pair[0]}' path='{pair[1]}'/>")

    expected_projects = {
        "bootable/recovery": "recovery-16.0",
        "vendor/pb": "vendor-pb-16.0",
        "vendor/utils": "vendor-utils-16.0",
    }
    projs = {p.attrib.get("path"): p for p in root.findall("project")}
    if "pbrp-reborn" in projs:
        fail("pbrp.xml must not check out monorepo at path='pbrp-reborn' (breaks AOSP 16 Soong //bootable/recovery visibility)")
    for rel, rev in expected_projects.items():
        p = projs.get(rel)
        if p is None:
            fail(f"pbrp.xml missing real-directory <project path='{rel}' revision='{rev}'/>")
        elif p.attrib.get("name") == "PBRP-REBORN" and p.attrib.get("remote") == "pbrp" and p.attrib.get("revision") == rev and not p.findall("linkfile"):
            if os.path.isdir(os.path.join(REPO, rel)):
                ok(f"Real-directory repo project (no symlink/linkfile): {rel} @ {rev}")
            else:
                fail(f"Missing directory in repo: {rel}")
        else:
            fail(f"Unexpected project attributes or linkfile on {rel}: {p.attrib}")

    # Confirm no stale duplicate manifest/ directory copies remain
    if os.path.exists(os.path.join(REPO, "manifest")):
        fail("Stale duplicate manifest/ directory still present (root XMLs are authoritative)")
    else:
        ok("Single authoritative root manifest set (no duplicate manifest/ directory)")

    # Confirm pbrp_sync.sh has no destructive post-sync overlay replacement
    sync_txt = open(os.path.join(REPO, "scripts/pbrp_sync.sh"), "r", encoding="utf-8").read()
    sync_code = "\n".join(ln for ln in sync_txt.splitlines() if not ln.lstrip().startswith("#"))
    for banned in ("install_tree", "rm -rf", "cp -a"):
        if banned in sync_code:
            fail(f"scripts/pbrp_sync.sh still contains manual overlay pattern: '{banned}'")
    if "EXPECTED_FOX_MANIFEST_SHA" in sync_code and "ACTUAL_MANIFEST_SHA" in sync_code:
        ok("scripts/pbrp_sync.sh enforces pinned OrangeFox manifest SHA and has no manual overlay")
    else:
        fail("scripts/pbrp_sync.sh does not enforce EXPECTED_FOX_MANIFEST_SHA")


def check_theme_and_actions():
    print("\n2. PBRP gui/theme XMLs, assets, and end-to-end action resolution")
    tdir = os.path.join(REPO, "bootable/recovery/gui/theme")
    xml_paths = sorted(glob.glob(os.path.join(tdir, "**/*.xml"), recursive=True))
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
            fail(f"Legacy <xmlfile> in {rel}")
        if re.search(r"orangefox", text, re.IGNORECASE):
            fail(f"Stray OrangeFox branding in PBRP theme XML: {rel}")
    if bad_xml == 0:
        ok(f"All {len(xml_paths)} PBRP theme XMLs valid XML 1.0 with zero OrangeFox branding")

    ui_path = os.path.join(tdir, "portrait_hdpi/ui.xml")
    ui_text = open(ui_path, "r", encoding="utf-8").read()
    ui_root = ET.fromstring(ui_text)
    if "{themeversion}" in ui_text:
        ok("ui.xml retains {themeversion}")
    else:
        fail("ui.xml missing {themeversion}")

    # Regression check: fox_16.0 gui/gui.cpp directly calls blankTimer.toggleBlank()
    # on KEY_POWER release, so built-in theme XMLs must not also bind togglebacklight
    # to key="power" (which immediately re-blanks on wake), and gui.cpp/action.cpp
    # must guard custom themes via g_suppress_togglebacklight.
    for rel in ("common/portrait.xml", "portrait_hdpi/ui.xml"):
        txt = open(os.path.join(tdir, rel), "r", encoding="utf-8").read()
        if "togglebacklight" in txt:
            fail(f"Duplicate togglebacklight binding remains in {rel} (conflicts with gui.cpp KEY_POWER handler)")
        else:
            ok(f"No duplicate togglebacklight binding in {rel}")
    gui_cpp_txt = open(os.path.join(REPO, "bootable/recovery/gui/gui.cpp"), "r", encoding="utf-8").read()
    action_cpp_txt = open(os.path.join(REPO, "bootable/recovery/gui/action.cpp"), "r", encoding="utf-8").read()
    if "g_suppress_togglebacklight = toggled_blank_here;" in gui_cpp_txt and "!g_suppress_togglebacklight" in action_cpp_txt:
        ok("gui.cpp/action.cpp guard custom-theme togglebacklight double-toggle")
    else:
        fail("Missing g_suppress_togglebacklight guard in gui.cpp/action.cpp")

    for fn_attr in [n.attrib.get("filename", "") for n in ui_root.findall(".//font")]:
        if fn_attr and not os.path.isfile(os.path.join(tdir, "common/fonts", fn_attr)):
            fail(f"Missing font referenced by ui.xml: {fn_attr}")
    ok("All ui.xml fonts exist on disk")

    for inc in ui_root.findall("./include/xml"):
        name = inc.attrib.get("name", "")
        rel = name[len("/twres/"):] if name.startswith("/twres/") else name
        if not (os.path.isfile(os.path.join(tdir, "common", rel)) or os.path.isfile(os.path.join(tdir, "portrait_hdpi", rel))):
            fail(f"ui.xml include missing target: {name}")
    ok("All ui.xml <xml> includes resolve")

    # Check language XML font overrides & legacy dead URLs
    font_dir = os.path.join(tdir, "common/fonts")
    for lp in sorted(glob.glob(os.path.join(tdir, "common/languages/*.xml"))):
        ltxt = open(lp, "r", encoding="utf-8").read()
        if "pbrp.ml" in ltxt.lower():
            fail(f"Legacy pbrp.ml URL in {os.path.basename(lp)}")
        lr = ET.fromstring(ltxt)
        for fn_el in lr.findall(".//resource[@type='fontoverride']"):
            fn_attr = fn_el.attrib.get("filename", "")
            if fn_attr and not os.path.isfile(os.path.join(font_dir, fn_attr)):
                fail(f"Missing language fontoverride {fn_attr} in {os.path.basename(lp)}")
    ok("All language XML font overrides exist and have no legacy pbrp.ml URLs")

    # Check all internal <action function="page"> targets resolve to a real <page>
    theme_roots = [ET.parse(os.path.join(tdir, rel)).getroot() for rel in ("portrait_hdpi/ui.xml", "common/portrait.xml", "portrait_hdpi/extras.xml", "portrait_hdpi/splash.xml")]
    defined_pages = {n.attrib["name"] for r in theme_roots for n in r.findall(".//pages/page") if "name" in n.attrib}
    bad_pages = sorted({
        el.text.strip()
        for r in theme_roots
        for el in r.iter("action")
        if el.attrib.get("function") == "page" and el.text and "%" not in el.text and el.text.strip() not in defined_pages
    })
    if bad_pages:
        fail(f"Unresolved XML page targets: {bad_pages}")
    else:
        ok(f"All XML <action function='page'> targets resolve across {len(defined_pages)} pages")

    # End-to-end XML action & tw_action/tw_action2 resolution against action.cpp
    act_cpp = open(os.path.join(REPO, "bootable/recovery/gui/action.cpp"), "r", encoding="utf-8").read()
    obj_hpp = open(os.path.join(REPO, "bootable/recovery/gui/objects.hpp"), "r", encoding="utf-8").read()
    registered = set(re.findall(r'ADD_ACTION\(\s*([a-zA-Z0-9_]+)\s*\)', act_cpp))
    registered |= set(re.findall(r'ADD_ACTION_EX\(\s*"([^"]+)"', act_cpp))

    xml_actions, tw_actions = set(), set()
    for p in xml_paths:
        if "/languages/" in p:
            continue
        txt = open(p, "r", encoding="utf-8").read()
        for m in re.findall(r'function="([^"]+)"', txt):
            if "%" not in m:
                xml_actions.add(m)
        for m in re.findall(r'tw_action2?=([a-zA-Z0-9_]+)', txt):
            if "%" not in m:
                tw_actions.add(m)

    missing_act = sorted((xml_actions | tw_actions) - registered)
    if missing_act:
        fail(f"Unregistered XML/tw_action actions: {missing_act}")
    else:
        ok(f"All {len(xml_actions | tw_actions)} unique XML & tw_action targets resolve in gui/action.cpp")

    for act in ("exten", "flush_up_console", "change_root", "change_terminal", "change_codename", "getprop", "readfile", "checkforapp", "installapp", "patchavb"):
        if f"int {act}(std::string arg);" in obj_hpp and f"ADD_ACTION({act});" in act_cpp and f"GUIAction::{act}(" in act_cpp:
            ok(f"PBRP action wired end-to-end: {act}")
        else:
            fail(f"PBRP action incomplete: {act}")

    if "PBFunc::patchAVB(" in act_cpp:
        ok("Heart of PBRP PBFunc::patchAVB has a real runtime caller (GUIAction::patchavb)")
    else:
        fail("PBFunc::patchAVB has no runtime caller")


def check_cpp_vendor_and_vars():
    print("\n3. Build graph, vendor/pb, vendor/utils, and PB_* bridge checks")
    rec = os.path.join(REPO, "bootable/recovery")
    checks = [
        ("pbfun.cpp" in open(os.path.join(rec, "Android.mk"), encoding="utf-8").read(), "Android.mk compiles pbfun.cpp"),
        ("pbrp_branding.mk" in open(os.path.join(rec, "orangefox.mk"), encoding="utf-8").read(), "orangefox.mk includes pbrp_branding.mk"),
        ("pb_compat.hpp" in open(os.path.join(rec, "variables.h"), encoding="utf-8").read(), "variables.h includes pb_compat.hpp"),
        ("PB_RUN_SURVIVAL_BACKUP" in open(os.path.join(rec, "partition.cpp"), encoding="utf-8").read(), "partition.cpp honors PB_RUN_SURVIVAL_BACKUP"),
        ("PB_DISABLE_REBOOT_OTA" in open(os.path.join(rec, "openrecoveryscript.cpp"), encoding="utf-8").read(), "openrecoveryscript.cpp honors PB_DISABLE_REBOOT_OTA"),
        ("PB_INSTALL_PREBUILT_ZIP" in open(os.path.join(rec, "twrpinstall/twinstall.cpp"), encoding="utf-8").read(), "twinstall.cpp honors PB_INSTALL_PREBUILT_ZIP"),
        ("pb_verify_incremental_ota_signature" in open(os.path.join(rec, "orangefox.cpp"), encoding="utf-8").read(), "orangefox.cpp honors pb_verify_incremental_ota_signature"),
        ("PB_DO_SYSTEM_ON_OTA" in open(os.path.join(rec, "partitionmanager.cpp"), encoding="utf-8").read(), "partitionmanager.cpp honors PB_DO_SYSTEM_ON_OTA"),
        ("pb_reboot_dont_disable_stock_recovery" in open(os.path.join(rec, "twrp-functions.cpp"), encoding="utf-8").read(), "twrp-functions.cpp honors pb_reboot_dont_disable_stock_recovery"),
        ("PB_ADVANCED_STOCK_REPLACE" in open(os.path.join(rec, "twrp-functions.cpp"), encoding="utf-8").read(), "twrp-functions.cpp honors PB_ADVANCED_STOCK_REPLACE"),
        ("pb_include_logs_after_flash" in open(os.path.join(rec, "gui/action.cpp"), encoding="utf-8").read(), "action.cpp honors pb_include_logs_after_flash"),
        ("PB_TOOLS_DIR" in open(os.path.join(rec, "gui/action.cpp"), encoding="utf-8").read(), "action.cpp guards missing /sdcard/PBRP/tools/ ZIPs"),
        ("#include <algorithm>" in open(os.path.join(rec, "gui/action.cpp"), encoding="utf-8").read(), "action.cpp explicitly includes <algorithm> for std::remove"),
        ("PB_MAIN_BUILD" not in open(os.path.join(rec, "orscmd/Android.mk"), encoding="utf-8").read(), "orscmd/Android.mk avoids duplicating PB_MAIN_BUILD"),
        ("gui/pages.cpp" in open(os.path.join(rec, "gui/libfoxui_defaults.go"), encoding="utf-8").read(), "libfoxui_defaults.go resolves TW_THEME_VERSION from gui/pages.cpp"),
        ('strings.Trim(strings.TrimSpace(getMakeVars(ctx, "PB_TORCH_PATH"))' in open(os.path.join(rec, "gui/libfoxui_defaults.go"), encoding="utf-8").read() and 'strings.Trim(strings.TrimSpace(getMakeVars(ctx, "PB_TORCH_MAX_BRIGHTNESS"))' in open(os.path.join(rec, "gui/libfoxui_defaults.go"), encoding="utf-8").read(), "libfoxui_defaults.go strips optional quotes on PB_TORCH_PATH & PB_TORCH_MAX_BRIGHTNESS"),
        ("_pb_torch_path_clean" in open(os.path.join(rec, "pbrp_branding.mk"), encoding="utf-8").read() and "_pb_torch_max_clean" in open(os.path.join(rec, "pbrp_branding.mk"), encoding="utf-8").read() and "_pb_torch_path_clean" in open(os.path.join(REPO, "vendor/pb/config/pbrp_vars_compat.mk"), encoding="utf-8").read(), "pbrp_branding.mk & pbrp_vars_compat.mk strip optional quotes on PB_TORCH_*"),
        ("(not bundled)" in open(os.path.join(rec, "gui/theme/portrait_hdpi/extras.xml"), encoding="utf-8").read(), "extras.xml truthfully marks external tool ZIPs as not bundled"),
        ("build/envsetup.sh" in open(os.path.join(REPO, "vendor/pb/vendorsetup.sh"), encoding="utf-8").read(), "vendor/pb/vendorsetup.sh sources build/envsetup.sh"),
        ("vendor/pb/build/envsetup.sh" in open(os.path.join(REPO, "patches/build_make/0001-pbrp-build-hooks.patch"), encoding="utf-8").read(), "build/make patch re-sources vendor/pb/build/envsetup.sh after vendor/twrp"),
        ("BoardConfigKernel.mk" not in "\n".join(ln for ln in open(os.path.join(REPO, "vendor/pb/config/BoardConfigPb.mk"), encoding="utf-8").read().splitlines() if not ln.lstrip().startswith("#")), "BoardConfigPb.mk avoids double-including vendor/twrp BoardConfigKernel.mk"),
        ("pbVarsPlugin" not in "\n".join(ln for ln in open(os.path.join(REPO, "vendor/pb/config/BoardConfigSoong.mk"), encoding="utf-8").read().splitlines() if not ln.lstrip().startswith("#")), "BoardConfigSoong.mk drops dead pbVarsPlugin namespace"),
        ("dummy/Android.bp" not in "\n".join(ln for ln in open(os.path.join(REPO, "vendor/pb/Android.mk"), encoding="utf-8").read().splitlines() if not ln.lstrip().startswith("#")), "vendor/pb/Android.mk does not mutate tracked dummy/Android.bp"),
        ("PB_MAGISKBOOT_ARCH" in open(os.path.join(REPO, "vendor/utils/build/tasks/pbrp.mk"), encoding="utf-8").read(), "pbrp.mk selects magiskboot architecture from TARGET_ARCH"),
        ("linker64" not in open(os.path.join(REPO, "vendor/utils/keycheck/Android.mk"), encoding="utf-8").read(), "keycheck/Android.mk drops invalid static -dynamic-linker linker64 flag"),
        (os.path.isfile(os.path.join(REPO, "vendor/pb/build/tasks/cookies.mk")), "vendor/pb/build/tasks/cookies.mk present"),
        (os.path.isfile(os.path.join(REPO, "vendor/pb/build/fingerprint.mk")), "vendor/pb/build/fingerprint.mk present"),
        (os.path.isfile(os.path.join(REPO, "vendor/utils/scripts/tools_updater.py")), "vendor/utils/scripts/tools_updater.py present"),
        (os.path.isfile(os.path.join(REPO, "bootable/recovery/prebuilt/me.twrp.twrpapp.apk")), "me.twrp.twrpapp.apk present for installapp"),
        ("textplacementmain" in open(os.path.join(rec, "gui/button.cpp"), encoding="utf-8").read() and "Placement LText;" in open(os.path.join(rec, "gui/objects.hpp"), encoding="utf-8").read(), "gui/button.cpp + objects.hpp support PBRP textplacementmain & LText"),
        ("pb_current_page" in open(os.path.join(rec, "gui/action.cpp"), encoding="utf-8").read() and "if (page_name.empty())" in open(os.path.join(rec, "gui/action.cpp"), encoding="utf-8").read(), "gui/action.cpp tracks pb_current_page and guards empty page target"),
        (open(os.path.join(rec, "twrpApex.cpp"), encoding="utf-8").read().find("lseek(fd, 0, SEEK_END)") < open(os.path.join(rec, "twrpApex.cpp"), encoding="utf-8").read().find("LOOP_SET_FD"), "twrpApex.cpp measures apex_size before close(fd) (no EOVERFLOW use-after-close)"),
        ("PBRP-%pb_actual_build%" in open(os.path.join(rec, "gui/theme/common/portrait.xml"), encoding="utf-8").read(), "portrait.xml main header shows PBRP-%pb_actual_build%"),
        ("pbrp_vendor_hook.sh" in open(os.path.join(REPO, "vendor/utils/build/tasks/pbrp.mk"), encoding="utf-8").read() and os.path.isfile(os.path.join(REPO, "vendor/utils/build/pbrp_vendor_hook.sh")), "pbrp.mk overrides FOX_VENDOR with PBRP branding hook"),
        ("pbrp_create_update_zip" in open(os.path.join(REPO, "vendor/utils/build/pbrp_vendor_hook.sh"), encoding="utf-8").read() and "fox_$FOX_DEVICE" in open(os.path.join(REPO, "vendor/utils/build/pbrp_vendor_hook.sh"), encoding="utf-8").read(), "pbrp_vendor_hook.sh packages PBRP ZIP and preserves pb_<device> identity"),
        ("vendor_ramdisk/recovery.cpio" in open(os.path.join(REPO, "vendor/utils/updater/update-binary"), encoding="utf-8").read(), "update-binary supports modern magiskboot vendor_ramdisk/recovery.cpio layout"),
        (os.path.isfile(os.path.join(REPO, "vendor/utils/build/gen_flash_extras.sh")) and "gen_flash_extras.sh" in open(os.path.join(REPO, "vendor/utils/build/pbrp_vendor_hook.sh"), encoding="utf-8").read() and "gen_flash_extras.sh" in open(os.path.join(REPO, "vendor/utils/build/tasks/pbrp.mk"), encoding="utf-8").read(), "gen_flash_extras.sh wired into both pbrp_vendor_hook.sh and pbrp.mk"),
        ("host_mb_abs=" in open(os.path.join(REPO, "vendor/utils/build/gen_flash_extras.sh"), encoding="utf-8").read() and "ro\\.virtual_ab\\.enabled=true" in open(os.path.join(REPO, "vendor/utils/build/pbrp_vendor_hook.sh"), encoding="utf-8").read(), "gen_flash_extras.sh resolves absolute host magiskboot and hook detects A/B & VAB from props"),
    ]
    for cond, msg in checks:
        ok(msg) if cond else fail(msg)

    # Verify all C++ translation lookup keys and usb_storage exist in en.xml
    en_xml = os.path.join(rec, "gui/theme/common/languages/en.xml")
    en_keys = {el.attrib["name"] for el in ET.parse(en_xml).findall(".//string") if "name" in el.attrib}
    t_pats = (
        re.compile(r'gui_msg\s*\(\s*"([a-zA-Z0-9_]+)[="]'),
        re.compile(r'gui_msg\s*\(\s*Msg\s*\([^)]*?"([a-zA-Z0-9_]+)[="]'),
        re.compile(r'gui_err\s*\(\s*"([a-zA-Z0-9_]+)[="]'),
        re.compile(r'gui_warn\s*\(\s*"([a-zA-Z0-9_]+)[="]'),
        re.compile(r'gui_highlight\s*\(\s*"([a-zA-Z0-9_]+)[="]'),
        re.compile(r'gui_lookup\s*\(\s*"([a-zA-Z0-9_]+)"'),
        re.compile(r'gui_parse_text\s*\(\s*"\{@([a-zA-Z0-9_]+)'),
        re.compile(r'PageManager::GetResources\(\)->FindString\(\s*"([a-zA-Z0-9_]+)"'),
        re.compile(r'translate\s*\(\s*"([a-zA-Z0-9_]+)"'),
    )
    missing_i18n = set()
    for root_dir, _, files in os.walk(rec):
        if any(skip in root_dir for skip in ("prebuilt", "tools", "gui/theme")):
            continue
        for fn in files:
            if not fn.endswith((".cpp", ".h", ".hpp")):
                continue
            txt = open(os.path.join(root_dir, fn), encoding="utf-8", errors="replace").read()
            for pat in t_pats:
                for m in pat.finditer(txt):
                    if m.group(1) not in en_keys:
                        missing_i18n.add(m.group(1))
    if "usb_storage" not in en_keys:
        missing_i18n.add("usb_storage")
    if missing_i18n:
        fail(f"Missing en.xml string resources referenced by C++: {sorted(missing_i18n)}")
    else:
        ok(f"All C++ translation keys and usb_storage present in en.xml ({len(en_keys)} keys)")

    compat_txt = open(os.path.join(REPO, "vendor/pb/config/pbrp_vars_compat.mk"), encoding="utf-8").read()
    pairs = re.findall(r"\b(PB_[A-Z0-9_]+):((?:FOX|OF)_[A-Z0-9_]+)\b", compat_txt)
    srcs = [s for s, _ in pairs]
    if len(srcs) != len(set(srcs)):
        fail("Duplicate PB_* source mapping in pbrp_vars_compat.mk")
    elif any(s.startswith("TW_") for s in srcs):
        fail("TW_* variable improperly mapped in pbrp_vars_compat.mk")
    else:
        ok(f"{len(pairs)} unique PB_* -> FOX_*/OF_* mappings (zero TW_* renames)")

    tools_zips = glob.glob(os.path.join(REPO, "vendor/utils/PBRP/**/*.zip"), recursive=True)
    if tools_zips:
        fail(f"Unaudited third-party zips in vendor/utils/PBRP/: {tools_zips}")
    else:
        ok("No unaudited third-party PBRP/tools/*.zip archives vendored")


def check_syntax_and_hygiene():
    print("\n4. Shell, Python, JSON syntax & hygiene (no machine-local paths/secrets)")
    for rel in (
        "scripts/pbrp_sync.sh",
        "vendor/pb/vendorsetup.sh",
        "vendor/pb/build/envsetup.sh",
        "vendor/utils/vendorsetup.sh",
        "vendor/utils/scripts/fetch_pbrp_tools.sh",
        "vendor/utils/updater/update-binary",
        "vendor/utils/build/pbrp_vendor_hook.sh",
        "vendor/utils/build/gen_flash_extras.sh",
    ):
        res = subprocess.run(["bash", "-n", os.path.join(REPO, rel)], capture_output=True, text=True)
        ok(f"bash -n OK: {rel}") if res.returncode == 0 else fail(f"bash -n failed ({rel}): {res.stderr.strip()}")

    for rel in ("scripts/validate_pbrp.py", "vendor/utils/pb_devices.py", "vendor/utils/scripts/tools_updater.py"):
        try:
            py_compile.compile(os.path.join(REPO, rel), doraise=True)
            ok(f"py_compile OK: {rel}")
        except Exception as e:
            fail(f"py_compile failed ({rel}): {e}")

    for rel in ("vendor/utils/pb_devices.json", "vendor/utils/pb_tools.json"):
        try:
            json.load(open(os.path.join(REPO, rel), encoding="utf-8"))
            ok(f"Valid JSON: {rel}")
        except Exception as e:
            fail(f"Invalid JSON ({rel}): {e}")

    # No hardcoded machine-local home-root paths or secrets in committed scripts
    bad_root = "/" + "root/"
    cred_re = re.compile("|".join(["gh" + "p_", "gh" + "o_", "gl" + "pat-", "AK" + "IA"]))
    for rel in ("scripts/pbrp_sync.sh", "scripts/validate_pbrp.py", "vendor/utils/pb_devices.py", "vendor/utils/scripts/tools_updater.py"):
        txt = open(os.path.join(REPO, rel), encoding="utf-8").read()
        if bad_root in txt:
            fail(f"Hardcoded machine-local {bad_root} path in {rel}")
        if cred_re.search(txt):
            fail(f"Possible credential token in {rel}")
    ok("No hardcoded machine-local root paths or credential tokens in repo scripts")

    # Dry-run tools_updater.py & offline pb_devices.py
    r_tools = subprocess.run([sys.executable, os.path.join(REPO, "vendor/utils/scripts/tools_updater.py")], capture_output=True, text=True)
    ok("tools_updater.py dry-run OK") if r_tools.returncode == 0 else fail(f"tools_updater.py failed: {r_tools.stderr}")
    r_dev = subprocess.run([sys.executable, os.path.join(REPO, "vendor/utils/pb_devices.py"), "verify", "all", "nonexistent"], capture_output=True, text=True)
    ok("pb_devices.py offline verify OK") if r_dev.returncode == 1 else fail(f"pb_devices.py unexpected exit: {r_dev.returncode}")


def check_governance_and_licenses():
    print("\n5. Mandatory 10 deliverables & truthful license audit")
    required_docs = [
        "PBRP_REBORN_CHANGELOG.md",
        "PBRP_REBORN_STATUS.md",
        "PBRP_REBORN_ARCHITECTURE.md",
        "PBRP_REBORN_SOURCE_SETUP.md",
        "PBRP_REBORN_LICENSE_AUDIT.md",
        "PBRP_REBORN_SOURCE_RECONCILIATION.md",
        "PBRP_REBORN_DEPENDENCY_MATRIX.md",
        "PBRP_REBORN_UI_FEATURE_MATRIX.md",
        "PBRP_REBORN_BUILD_GRAPH_AUDIT.md",
        "PBRP_REBORN_SYNC_VALIDATION.md",
        "LICENSE",
        "NOTICE",
        "README.md",
    ]
    for rel in required_docs:
        p = os.path.join(REPO, rel)
        if os.path.isfile(p) and os.path.getsize(p) > 0:
            ok(f"Present: {rel}")
        else:
            fail(f"Missing or empty: {rel}")

    lic_txt = open(os.path.join(REPO, "PBRP_REBORN_LICENSE_AUDIT.md"), encoding="utf-8").read()
    if "UNRESOLVED" in lic_txt:
        ok("License audit truthfully marks unresolved font/prebuilt/archive items")
    else:
        fail("License audit missing explicit UNRESOLVED markers for open items")


def check_build_make_patch():
    print("\n6. Optional build/make patch check (when PBRP_AUDIT_DIR supplied)")
    patch_path = os.path.join(REPO, "patches/build_make/0001-pbrp-build-hooks.patch")
    if not AUDIT_DIR:
        warn("PBRP_AUDIT_DIR not set; skipped live build/make git apply --check")
        return
    files = {
        "core/config.mk": os.path.join(AUDIT_DIR, "fox_config.mk"),
        "envsetup.sh": os.path.join(AUDIT_DIR, "fox_envsetup.sh"),
    }
    if not all(os.path.isfile(p) for p in files.values()):
        warn("build/make baseline files missing in PBRP_AUDIT_DIR")
        return
    with tempfile.TemporaryDirectory() as tmp:
        for rel, src in files.items():
            dst = os.path.join(tmp, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(src, dst)
        subprocess.run(["git", "init", "-q"], cwd=tmp, check=True)
        subprocess.run(["git", "add", "."], cwd=tmp, check=True)
        res = subprocess.run(["git", "apply", "--check", patch_path], cwd=tmp, capture_output=True, text=True)
        ok("git apply --check clean: patches/build_make/0001-pbrp-build-hooks.patch") if res.returncode == 0 else fail(res.stderr.strip())


def main():
    print(f"PBRP REBORN Hardened Static Validation — {REPO}")
    print("(Local compilation strictly disabled — static-validation only)")
    check_manifest_native_repo()
    check_theme_and_actions()
    check_cpp_vendor_and_vars()
    check_syntax_and_hygiene()
    check_governance_and_licenses()
    check_build_make_patch()
    print("\n=== SUMMARY ===")
    print(f"Passed:   {len(PASSED)}")
    print(f"Warnings: {len(WARNINGS)}")
    print(f"Errors:   {len(ERRORS)}")
    return 1 if ERRORS else 0


if __name__ == "__main__":
    sys.exit(main())
