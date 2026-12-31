# PBRP REBORN — Change Record

This file is the durable, chronological engineering record of **PBRP REBORN** (`https://github.com/IQ-HARRY7/PBRP-REBORN.git`), targeting **Android 16+** on top of the verified **OrangeFox Recovery `fox_16.0`** foundation using **PitchBlack Recovery Project `android-14.0`** as the functional reference for PBRP-specific behaviour.

Per `PBRP_REBORN_EXECUTION_DIRECTIVE.md`, every meaningful modification, port, exclusion, license decision, and validation result is recorded here. Earlier entries are never rewritten to hide intermediate decisions; corrections are appended as dated entries.

---

## Baseline Provenance (Verified 2026-12-26)

| Source | Repository | Branch | Exact Commit SHA |
|---|---|---|---|
| OrangeFox Manifest | `https://gitlab.com/OrangeFox/Manifest.git` | `fox_16.0` | `57c0eb5f6bba9474940d4009cb54388af89ad716` |
| OrangeFox Recovery | `https://gitlab.com/OrangeFox/bootable/Recovery.git` | `fox_16.0` | `39d5a53cea572de18dbbfe0de0e19081287e4d20` |
| OrangeFox vendor/recovery | `https://gitlab.com/OrangeFox/vendor/recovery.git` | `main` | `1998cfcaca9bb247ea20d587e565676faa281de9` |
| OrangeFox vendor/twrp | `https://gitlab.com/OrangeFox/vendor/twrp.git` | `fox_16.0` | `3e0b71f4d1f624f7ea462507a1b974d80cc65627` |
| OrangeFox build/make | `https://gitlab.com/OrangeFox/build/make.git` | `fox_16.0` | `2709bd0baf0b2ae2299b5f5654bf5e1b46a26370` |
| PBRP Manifest (ref) | `https://github.com/PitchBlackRecoveryProject/manifest_pb.git` | `android-14.0` | `64fd80912e957bf3fb8cc373f4d1b63684b499bc` |
| PBRP Recovery (ref) | `https://github.com/PitchBlackRecoveryProject/android_bootable_recovery.git` | `android-14.0` | `4ea56986534da92b29c73ea1907e10e3c0d5ef50` |
| PBRP vendor_pb (ref) | `https://github.com/PitchBlackRecoveryProject/vendor_pb.git` | `pb-14.0` | `2124e85c72c4d4ff9ef18a7303950d0480257e34` |
| PBRP vendor_utils (ref) | `https://github.com/PitchBlackRecoveryProject/vendor_utils.git` | `pb` | `7876c9ba174dffd5acb7079da666998a423cee52` |

---

## 2026-12-26 — Entry 001: Initial Overlay, Manifest, Docs, and CI Baseline

- **Component / subsystem**: Repository scaffold, `manifest/`, `pbrp/vendor_pb/`, `pbrp/vendor_utils/`, `pbrp/recovery_layer/`, `pbrp/patches/`, `scripts/`, `tests/`, `.github/workflows/validate.yml`, `docs/`.
- **Commits**: `003bf3e`, `ce846d6`, `b594a8c`, `696f8fd`, `266cfbd` on branch `android-16.0`.
- **What changed**:
  - Imported verified OrangeFox `fox_16.0` manifest files (`default.xml`, `twrp-default.xml`, `fox.xml`, `remove-minimal.xml`) and added `manifest/pbrp.xml` removing Xiaomi `device/mondrian` and `device/sm84xx-common` from default sync.
  - Added `pbrp/vendor_pb/` (`BoardConfigPb.mk`, `BoardConfigSoong.mk`, `pbrp_vars_compat.mk` with 126 `PB_* -> FOX_*/OF_*` mappings, `pbrp_soong_config.mk`, `common.mk`, `packages.mk`, `version.mk`, `sepolicy/`, `vendorsetup.sh`).
  - Added `pbrp/vendor_utils/` (modernized `build/tasks/pbrp.mk`, `updater/update-binary` with `init_boot` support, `keycheck/` with `#include <time.h>`, offline-safe `pb_devices.py`, isolated `pb_tools.json` + `scripts/fetch_pbrp_tools.sh`).
  - Added `pbrp/recovery_layer/` (modernized `pbfun.{hpp,cpp}`, `pb_compat.hpp`, `pbrp_branding.mk`, sanitized 5 PBRP theme XMLs) and minimal patches against `OrangeFox/bootable/Recovery` and `OrangeFox/build/make`.
  - Added `docs/01_architecture.md` .. `docs/08_known_limitations.md`, `LICENSE`, `NOTICE`, `README.md`.
- **Why**: Initial bring-up of PBRP configuration layer, manifest, and documentation.
- **Validation (historical)**: `python3 scripts/validate_pbrp.py` passed 58/58 checks (note: that earlier run included host-side `g++`/`gcc` checks prior to the explicit no-local-build directive in `PBRP_REBORN_EXECUTION_DIRECTIVE.md`; all subsequent validation runs in this repo strictly exclude local compilation). GitHub Actions CI run on `696f8fd` passed in 17s.
- **Deficiency identified / correction required**: The initial milestone placed only an overlay/patchset under `pbrp/` rather than the actual `bootable/recovery/`, `vendor/pb/`, and `vendor/utils/` source trees, omitted PBRP's full `gui/theme/` binary/language assets (161 PNGs, 7 TTFs, 22 additional translation XMLs), and had not yet ported PBRP's `gui/action.cpp`, `data.cpp`, `twrp.cpp`, `twrp-functions.{cpp,hpp}`, and remaining recovery-core hooks. Entry 002+ addresses these directly per `PBRP_REBORN_EXECUTION_DIRECTIVE.md`.

---

## 2026-12-26 — Entry 002: Pre-Modification Directive Alignment & Full Tree Plan

- **Component / subsystem**: Root governance records (`PBRP_REBORN_CHANGELOG.md`, `PBRP_REBORN_STATUS.md`).
- **What changed**: Created `PBRP_REBORN_CHANGELOG.md` and `PBRP_REBORN_STATUS.md` prior to integrating the full `bootable/recovery/`, `vendor/pb/`, and `vendor/utils/` trees.
- **Why**: Required by `PBRP_REBORN_EXECUTION_DIRECTIVE.md` Section 11 and Section 16 (create changelog and status before substantive source modifications).
- **Local build policy change**: Enforcing **zero local builds** (no `make`, `m`, `mka`, `ninja`, `gcc`, `g++`, `clang` execution). Updating `scripts/validate_pbrp.py` to static-only checks by default.
- **Architectural decision (documented per Directive Section 8)**: Because `https://github.com/IQ-HARRY7/PBRP-REBORN.git` is the single authorized destination repository and PBRP's customized recovery (`bootable/recovery`), `vendor/pb`, and `vendor/utils` must be directly inspectable, maintainable, and sync-ready without requiring multiple new GitHub repos, the real integrated `bootable/recovery/`, `vendor/pb/`, and `vendor/utils/` trees will live directly at the top level of this repository, while unmodified AOSP `android-16.0.0_r1` and OrangeFox `fox_16.0` supporting repositories (~360 projects) continue to be synced reproducibly from upstream via `manifest/` and `scripts/pbrp_sync.sh`.
- **Related commit**: *(committed together with Entry 003 below)*

---

## 2026-12-26 — Entry 003: Full Integrated `bootable/recovery/`, Complete PBRP Theme, C++ Ports, and Standard Top-Level Layout

- **Component / subsystem**: `bootable/recovery/`, `vendor/pb/`, `vendor/utils/`, `manifest/pbrp.xml`, `patches/build_make/`, `scripts/pbrp_sync.sh`, `scripts/validate_pbrp.py`, `.github/workflows/validate.yml`, `.gitignore`, `README.md`, and root governance docs.
- **Original source & baseline revisions**:
  - `OrangeFox/bootable/Recovery` (`fox_16.0` @ `39d5a53cea572de18dbbfe0de0e19081287e4d20`) — full recovery foundation (37 MB excl. `.git`).
  - `PitchBlackRecoveryProject/android_bootable_recovery` (`android-14.0` @ `4ea56986534da92b29c73ea1907e10e3c0d5ef50`) — exhaustive scan of all 21 PBRP-referencing files + full `gui/theme/` (196 files: 161 PNGs, 7 TTFs, 27 XMLs incl. 23 languages, `OFL.txt`).
  - `PitchBlackRecoveryProject/vendor_pb` (`pb-14.0` @ `2124e85c72c4d4ff9ef18a7303950d0480257e34`).
  - `PitchBlackRecoveryProject/vendor_utils` (`pb` @ `7876c9ba174dffd5acb7079da666998a423cee52`).
- **What changed**:
  1. **Full `bootable/recovery/` integrated**: Replaced patch-only overlay with the complete Android 16 `bootable/recovery/` tree built on verified OrangeFox `fox_16.0` (retaining `fox_fifo/`, `orangefox.*`, `libfoxui`, `crypto/`, `install/`, `minuitwrp/`, `twrpinstall/`, `NOTICE`, and all original copyright headers).
  2. **Complete authentic PBRP `gui/theme/` integrated**: Replaced OrangeFox's `gui/theme/` with all 196 files from PBRP `android-14.0` (`portrait_hdpi/images/` 161 PNGs, `common/fonts/` 7 TTFs + `OFL.txt`, all 23 language XMLs, `portrait.xml`, `ui.xml`, `splash.xml`, `extras.xml`). Fixed all 6 invalid XML 1.0 files (`ui.xml` header/bare `&`/`Profeject`/`<xmlfile>` -> FoxUiEngine `<xml name="/twres/...">`, `splash.xml` bare `&`, `extras.xml` header/bare `&`, `portrait.xml` header/`<contitions>`/`pb_inlclude_*`, `en.xml` `</strings>`/`pb_inlclude_*`, `de.xml` missing space in `"install_reboot"version="2"`). Confirmed zero `OrangeFox` branding strings across all 27 theme XMLs, and all font & image refs in `ui.xml` exist on disk.
  3. **Heart of PBRP & branding integrated**: Placed `pbfun.hpp`, `pbfun.cpp` (modernized `PBFunc::patchAVB`), `pb_compat.hpp`, `pbrp_branding.mk` (with `PB_TORCH_MAX_BRIGHTNESS` typo fix), `NOTICE.pbrp`, and `NOTICE.orangefox` directly in `bootable/recovery/`.
  4. **PBRP C++ & build-file ports applied directly in `bootable/recovery/`**:
     - `Android.mk`: compiles `pbfun.cpp`.
     - `orangefox.mk`: `-include $(LOCAL_PATH)/pbrp_branding.mk`.
     - `orscmd/Android.mk`: adds `PB_MAIN_BUILD` cflag (`-OFFICIAL`/`-BETA`/`-UNOFFICIAL`).
     - `variables.h`: `#if __has_include("pb_compat.hpp")` include.
     - `gui/libfoxui_defaults.go`: exports `PB_TORCH_PATH` and `PB_TORCH_MAX_BRIGHTNESS` (`-DPB_MAX_BRIGHT_VALUE`).
     - `gui/gui.cpp`: stores `pb_current_page` during ORS; checks `/PBRP/theme/ui.zip` before fallback theme paths.
     - `gui/pages.cpp`: checks `/PBRP/theme/ui.zip` before `/theme/ui.zip` on `RunReload()`.
     - `gui/objects.hpp` & `gui/action.cpp`: declared, registered, and implemented `exten`, `flush_up_console`, `change_root` (safe Android 16 dynamic-partition handler preserving `PB_MOUNT_SYSTEM_AS_ROOT`), `change_terminal` (delegating `cd ` to `changeterminal`), `change_codename`, `getprop`, and threaded `readfile`; updated `copylog` to save under `<storage>/PBRP/logs/` and honor `pb_include_logcat_logging` / `pb_include_dmesg_logging`; updated `screenshotImpl` to save `Screenshot_PBRP_%Y-%m-%d-%H-%M-%S.png` under `<storage>/PBRP/Screenshots/`; updated `flashlightImpl` to honor `PB_TORCH_PATH`, `PB_MAX_BRIGHT_VALUE`, `pb_bright_value`, `pb_torch_on`, `pb_torch_brightness_slider`, and `pb_flashlight_theme_support`.
     - `data.cpp`: initializes all PBRP runtime constants and defaults (`pb_home_path`, `PB_SURVIVAL_FOLDER_VAR`, `PB_SURVIVAL_BACKUP_NAME`, `PB_ACTUAL_BUILD_VAR`, `PB_TMP_SCRIPT_DIR`, `PB_COMPATIBILITY_DEVICE`, `PB_INSTALL_PREBUILT_ZIP`, `PB_CALL_DEACTIVATION`, `PB_DISABLE_SECURE_BOOT`, `PB_ADVANCED_STOCK_REPLACE`, `pb_bright_value`, `pb_torch_on`, `pb_include_logs_after_flash`, `PB_INCLUDE_DMESG_LOGGING`, `PB_INCLUDE_LOGCAT_LOGGING`, `pb_torch_brightness_slider`).
     - `twrp-functions.hpp` & `twrp-functions.cpp`: added safe `TWFunc::getprop()` wrapping `TWFunc::Fox_Property_Get()` (eliminates legacy shell concatenation).
     - `twrp.cpp`: sets `ro.pb.version`, `ro.pb.device`, `pb_ver`, `pb_info`, `pb_device_manufacturer`, `pb_device`, `pb_device_name`, `pb_maintainer`, `pb_build`, writes `/sdcard/PBRP/pbrp.info` when writable, and updates startup banner to PitchBlack Recovery Project (crediting the OrangeFox foundation).
     - `openrecoveryscript.cpp`: honors `PB_DISABLE_REBOOT_OTA` alongside `FOX_DISABLE_OTA_AUTO_REBOOT`.
     - `twrpinstall/twinstall.cpp`: bridges `PB_INSTALL_PREBUILT_ZIP`, `PB_TREBLE_COMP`, and `PB_INCREMENTAL_PACKAGE` into OrangeFox's existing install/OTA/Treble engine so PBRP UI toggles control real runtime behaviour.
  5. **Standard top-level layout**: Promoted `pbrp/vendor_pb/` -> `vendor/pb/`, `pbrp/vendor_utils/` -> `vendor/utils/`, `pbrp/patches/build_make/` -> `patches/build_make/`, and removed redundant `pbrp/`.
  6. **Manifest, sync, `.gitignore`, CI, and governance docs**:
     - Updated `manifest/pbrp.xml` and `scripts/pbrp_sync.sh` (adds `--symlink` mode) to link/copy `bootable/recovery`, `vendor/pb`, and `vendor/utils` directly from this repo.
     - Scoped `.gitignore` patterns to top-level paths so AOSP recovery test fixtures inside `bootable/recovery/` remain tracked.
     - Rewrote `scripts/validate_pbrp.py` and `.github/workflows/validate.yml` to be **strictly static-only** (zero `make`, `mka`, `ninja`, `gcc`, `g++`, `clang` execution) while expanding checks across layout, all 27 theme XMLs, font/image assets, C++ action wiring, `PB_*` bridge, `bash -n`, `py_compile`, JSON, `build/make` patch, licenses, and governance docs.
     - Created `PBRP_REBORN_ARCHITECTURE.md`, `PBRP_REBORN_SOURCE_SETUP.md`, and `PBRP_REBORN_LICENSE_AUDIT.md`, and updated `README.md`.
- **Why**: To deliver the actual integrated PBRP Android 16+ `bootable/recovery/`, `vendor/pb/`, and `vendor/utils/` source tree per `PBRP_REBORN_EXECUTION_DIRECTIVE.md` instead of a patch-only overlay.
- **Behaviour before vs after**: Previously only a 4-hunk patch, 5 theme XMLs, and overlay dirs existed; now the full `bootable/recovery/` tree, authentic 196-file PBRP theme, all audited PBRP C++ actions/defaults/bridges, and top-level `vendor/pb/` + `vendor/utils/` are integrated and static-validated.
- **License/attribution handling**: Retained all upstream AOSP, TWRP, OrangeFox, PBRP, CyanogenMod, and font notices; documented font-pack license verification follow-up and excluded `PBRP/tools/*.zip` + `updater/awk` in `PBRP_REBORN_LICENSE_AUDIT.md`.
- **Deliberate exclusions / follow-ups**:
  - `partition.cpp` (`PB_RUN_SURVIVAL_BACKUP` quiet logging) and `partitionmanager.cpp` / `twrpTar.cpp` cosmetic guards: deferred until full Android 16 `x86_64` build verification because OrangeFox's `fox_16.0` OTA survival path (`TWinstall_Run_OTA_BAK`) already handles dynamic partitions.
  - Local compilation/builds were **not** executed per Section 9 of `PBRP_REBORN_EXECUTION_DIRECTIVE.md`.
  - Prebuilt `vendor_utils/PBRP/tools/*.zip` archives and `updater/awk` remain excluded pending license/checksum audit.
- **Validation**: `python3 scripts/validate_pbrp.py` (static-only; zero compiler invocations) — see final commit output.
- **Related commit**: `962adaf` (manifest/ci/docs), `f30e732` (vendor/patches promotion), `3fd2169` (full integrated `bootable/recovery/` — 1,977 tracked files).

---

## 2026-12-26 — Entry 004: Corrective Manifest-Native `repo` Integration, Real Sync Validation, Missing PBRP Ports & Audits

- **Branch**: `fix/manifest-native-source-integration` (branched from `android-16.0` @ `0684c59295cbc7fff0cac7dc6c79d247ed23fff2`).
- **Correction of earlier claim**: Entry 003 overstated completion while still relying on a manual post-sync `rm -rf`/`cp -a` overlay script, retaining stale duplicate manifest XML files, leaving `checkforapp`/`installapp` unregistered, leaving `PBFunc::patchAVB` uncalled, omitting `PB_RUN_SURVIVAL_BACKUP` checks in `partition.cpp`, omitting `vendor/pb/build/{envsetup.sh,fingerprint.mk,tasks/cookies.mk}` and `vendor/utils/scripts/tools_updater.py`, marking unresolved TTF fonts as `"Compliant"`, and lacking the full reconciliation/dependency/UI/build-graph/sync-validation audit deliverables. This entry records the exact source-level corrections.
- **Component & exact files changed**:
  1. **Native first-class `repo` project & single manifest source of truth**:
     - `manifest/pbrp.xml`: declared `<remote name="pbrp" fetch="https://github.com/IQ-HARRY7"/>`, exact `<remove-project name="bootable/Recovery" path="bootable/recovery"/>` plus Xiaomi reference device removals, and `<project name="PBRP-REBORN" path="pbrp-reborn" remote="pbrp" revision="android-16.0">` with directory `<linkfile>`s for `bootable/recovery`, `vendor/pb`, and `vendor/utils`.
     - Removed redundant unused duplicate files: `manifest/default.xml`, `manifest/twrp-default.xml`, `manifest/fox.xml`, `manifest/remove-minimal.xml`. Updated `manifest/README.md`.
     - `scripts/pbrp_sync.sh`: removed `install_tree()`, all `rm -rf`/`cp -a`/ad-hoc `ln -s` tree replacements; added non-empty unrelated directory guard, enforced `EXPECTED_FOX_MANIFEST_SHA` (`57c0eb5f6bba9474940d4009cb54388af89ad716`), added `--project-only` low-storage mode, fixed `-j[0-9]*` flag parsing, fixed `--project-only` pinned manifest generation (avoids `repo manifest -r` crashing on the 412 unsynced upstream projects while still running full `repo manifest -r` in full-sync mode), and emitted `pbrp_sync_report.json`.
  2. **Missing PBRP recovery ports fixed in `bootable/recovery/`**:
     - `gui/objects.hpp` & `gui/action.cpp`: ported `checkforapp` (caller-thread), `installapp` (threaded; checks `/system/bin/me.twrp.twrpapp.apk` and fixes legacy PBRP 14.0 missing-argument `LOGERR` format bug), and `patchavb` (threaded; wires Heart of PBRP `PBFunc::patchAVB(arg.c_str())` to a real callable action).
     - `partition.cpp`: updated `Restore()`, `Backup_Image()`, and `Backup_Dump_Image()` quiet-log guards to check both `FOX_RUN_SURVIVAL_BACKUP` and `PB_RUN_SURVIVAL_BACKUP`.
     - `data.cpp`: initialized `PB_RUN_SURVIVAL_BACKUP`, `pb_verify_incremental_ota_signature`, `pb_enable_dmesg_logging`, and `pb_enable_logging`.
  3. **`vendor/pb/` & `vendor/utils/` completion**:
     - Added `vendor/pb/build/tasks/cookies.mk` (fixed legacy empty `$(shell md5sum)` bug), `vendor/pb/build/fingerprint.mk`, and `vendor/pb/build/envsetup.sh` (`breakfast`, `pushboot`). Wired `vendor/pb/vendorsetup.sh` to source `build/envsetup.sh` and alias `twrppick` to `vendor/twrp/build/tools/repopick.py`.
     - Added `vendor/utils/scripts/tools_updater.py` (dry-run by default, SHA-256 + license gate, no secrets or auto-push) and `vendor/utils/README.md` documenting retired/isolated legacy files (`PBRP/tools/*.zip`, `updater/awk`, `build.sh`, `pb_deploy.sh`, `telegram.py`, `update_tools.sh`, `tools_updater.yml`).
  4. **Hardened static-only validator & CI**:
     - `scripts/validate_pbrp.py`: checks native `<project>`/`<remove-project>`/`<linkfile>` manifest structure, absence of manual overlay patterns in `pbrp_sync.sh`, end-to-end resolution of ALL XML `<action>` and `tw_action`/`tw_action2` targets, `PBFunc::patchAVB` runtime caller, `vendor/pb` + `vendor/utils` additions, zero hardcoded `/root/` paths or credential tokens, dry-run `tools_updater.py`, all 10 `PBRP_REBORN_*.md` deliverables, and explicit `UNRESOLVED` license markers. Local compilation strictly disabled.
     - `.github/workflows/validate.yml`: added `fix/**` branch push trigger.
  5. **Complete audit & evidence deliverables (all 10 root Markdown files)**:
     - Added `PBRP_REBORN_SOURCE_RECONCILIATION.md` (all 2,011 PBRP 14.0 paths + 81 REBORN-only paths; 0 unclassified).
     - Added `PBRP_REBORN_DEPENDENCY_MATRIX.md` (all 30 `pbrp-default.xml` entries + 8 `fox_16.0` deps).
     - Added `PBRP_REBORN_UI_FEATURE_MATRIX.md` (all 99 pages, 66 actions, 0 missing).
     - Added `PBRP_REBORN_BUILD_GRAPH_AUDIT.md` (all 43 `vendor_pb` files, 34 `vendor_utils` files, 126 `PB_*` mappings).
     - Added `PBRP_REBORN_SYNC_VALIDATION.md` (isolated `--project-only` `repo sync` smoke-test evidence: exit `0`, 413 projects validated, symlinks verified, idempotent second sync exit `0`, `73M` workspace).
     - Corrected `PBRP_REBORN_LICENSE_AUDIT.md` (TTF fonts & prebuilt APK/7za marked `UNRESOLVED`; root GPL-3.0 does not flatten per-file Apache-2.0/BSD licenses).
     - Updated `PBRP_REBORN_ARCHITECTURE.md`, `PBRP_REBORN_SOURCE_SETUP.md`, `PBRP_REBORN_STATUS.md`, and `README.md`.
- **Validation**:
  - `scripts/pbrp_sync.sh --path <scratch>/repo-smoke-test --project-only -j2` → `SYNC_EXIT=0`, `SECOND_SYNC_EXIT=0`, `repo list pbrp-reborn` = `pbrp-reborn : PBRP-REBORN`, all 3 symlinks verified.
  - `PBRP_AUDIT_DIR=<audit> python3 scripts/validate_pbrp.py` → `Passed: 68 | Warnings: 0 | Errors: 0` (static-only; includes `patches/build_make/0001-pbrp-build-hooks.patch` `git apply --check`).
  - `./scripts/pbrp_sync.sh --verify-only` → exit `0` (`git`, `repo`, `python3`, `patch`, `bash` all `[OK]`).
  - Local compilation: **not performed** (strictly prohibited).
- **Related commit**: `7236627` (manifest/sync), `c8cde7a` (recovery ports), `c8e10b2` (vendor/pb & vendor/utils), `e3604aa` (CI & 10 audit deliverables) on `fix/manifest-native-source-integration`.

---

## 2026-12-26 — Entry 005: Build-Graph Proof, Dead-Checkbox Wiring, Full 413-Project Shallow Sync & Corrective-Commit Verification

- **Branch**: `fix/manifest-native-source-integration` (keeps `android-16.0` @ `0684c59` untouched; PR to follow).
- **Build-graph & vendor defects found & fixed** (commit `069fb30`):
  - `patches/build_make/0001-pbrp-build-hooks.patch` & `vendor/pb/build/envsetup.sh`: fixed `build/make/envsetup.sh:1170` (`vendor/twrp/build/envsetup.sh`) silently clobbering PBRP's `breakfast()`/`pushboot()`; preserved `CUSTOM_DEVICES_ONLY`, `vendorsetup.sh` scan, `bib=breakfast`, and `userdebug` default. Verified `git apply --check` clean against live `OrangeFox/build/make` (`2709bd0baf0b2ae2299b5f5654bf5e1b46a26370`).
  - `vendor/pb/config/BoardConfigPb.mk`, `BoardConfigSoong.mk`, `pbrp_soong_config.mk`: dropped duplicate `vendor/twrp/config/BoardConfig{Kernel,Soong}.mk` includes (which reset `SOONG_CONFIG_twrpVarsPlugin :=`) and dead `pbVarsPlugin` namespace; routed all 10 `PB_EXPORT_TO_SOONG` vars through `pbrp_soong_config.mk` into `twrpVarsPlugin`.
  - `vendor/pb/Android.mk`: removed `LOCAL_POST_INSTALL_CMD` mutating tracked `dummy/Android.bp`.
  - `vendor/pb/build/tasks/cookies.mk`: guarded empty `PB_ROM_VERSION` (`$(TARGET_DEVICE)` fallback) and missing `INTERNAL_OTA_PACKAGE_TARGET`.
  - `vendor/utils/build/tasks/pbrp.mk`: selected `magiskboot` by `TARGET_ARCH` (`PB_MAGISKBOOT_ARCH`), added conditional `keycheck` prerequisite, and dropped excluded `updater/awk` copy line.
  - `vendor/utils/keycheck/Android.mk`: removed contradictory static-binary flag `-Wl,-dynamic-linker,/sbin/linker64`.
- **Recovery runtime & UI defects found & fixed** (commit `15b6ead`):
  - `bootable/recovery/gui/libfoxui_defaults.go`: added `gui/pages.cpp` fallback for `TW_THEME_VERSION` (`3`) so `{themeversion}` no longer resolves to `0`.
  - `bootable/recovery/orangefox.cpp`, `partitionmanager.cpp`, `twrp-functions.cpp`, `data.cpp`, `gui/action.cpp`: wired previously dead UI checkboxes `pb_verify_incremental_ota_signature`, `pb_include_system_survival` (`PB_DO_SYSTEM_ON_OTA`), `pb_reboot_dont_disable_stock_recovery`, `PB_ADVANCED_STOCK_REPLACE`, and `pb_include_logs_after_flash` (inside `flash_zip()` without nested `operation_start`/`operation_end`). Replaced unused string-ID keys `pb_enable_dmesg_logging`/`pb_enable_logging` in `data.cpp`.
  - `bootable/recovery/gui/action.cpp` (`queuezip`), `gui/theme/portrait_hdpi/extras.xml`, `gui/theme/common/languages/en.xml`: guarded missing `/sdcard/PBRP/tools/*.zip` archives with a clear warning and marked all 11 external tool confirmations `(not bundled)`.
- **Audits, validation & full upstream sync evidence** (commit `6dff57e` + this doc commit):
  - `scripts/validate_pbrp.py`: expanded to 82 static-only checks (0 warnings, 0 errors); CI run `51952163276` on `6dff57e` passed in 11s.
  - Exact corrective-commit project-only sync (`7d16bc7a3d17b2eb5821cdea94615ed284b2632c`): `SYNC1_RC=0`, `SYNC2_RC=0`, all 3 linkfiles valid inside workspace, pinned manifest records `7d16bc7`, `74M`.
  - Live `git ls-remote`: `413/413` composed-manifest projects reachable (`0` failures).
  - Full shallow 413-project upstream sync (`--depth=1 -c -j3 --no-clone-bundle --no-tags --force-sync`): `SYNC_RC=0`, `PIN_RC=0`, `32m04s`, `81G` (`74G` free), `413/413` pinned to 40-char SHAs, `0` missing dirs, `0` HEAD mismatches, `13/13` linkfiles valid, `31/31` required deps present, `build/make` patch `git apply --check` OK inside synced workspace.
  - Synced-workspace package scan: `14/20` standalone modules found + `lsof` via `external/toybox/Android.bp:336`; `5` (`htop`, `mount.exfat`, `openvpn`, `powertop`, `vim`) absent in minimal manifest (inherited verbatim from `vendor/twrp/config/packages.mk`, covered by `ALLOW_MISSING_DEPENDENCIES=true`). `system/extras/libfscrypt/Android.bp` verified `recovery_available: true`.
  - Local compilation: **not performed** (strictly prohibited).
- **Related commits**: `069fb30`, `15b6ead`, `6dff57e`, `521231d` on `fix/manifest-native-source-integration` ([PR #1](https://github.com/IQ-HARRY7/PBRP-REBORN/pull/1)).

---

## 2026-12-26 — Entry 006: Full `bootable/recovery/` Recheck, Obsolete `docs/` Removal & `README.md` Build Guide

- **Full `bootable/recovery/` delta audit** (all 18 modified files vs `fox_16.0` + 6 added files + all 27 theme XMLs):
  - `bootable/recovery/gui/action.cpp`: added missing explicit `#include <algorithm>` for `std::remove()` in `change_codename()`.
  - `bootable/recovery/orscmd/Android.mk`: removed duplicate `-DPB_MAIN_BUILD` block (already emitted by `orangefox.mk` → `pbrp_branding.mk`).
  - `bootable/recovery/gui/libfoxui_defaults.go`: updated stale `pbVarsPlugin` comment to `twrpVarsPlugin`.
  - `bootable/recovery/gui/theme/common/portrait.xml`: fixed broken page target `pbrp_special` → `special_setting` (line 4594) and removed stray broken `<action function="page">partsdcardaction</action>` above `<actions>` (line 4910).
  - `bootable/recovery/gui/theme/common/languages/pl.xml`: replaced 3 missing `RobotoCondensed-Regular.ttf` overrides with `Roboto_Regular.ttf`.
  - `bootable/recovery/gui/theme/common/languages/{es,ko,ru}.xml`: replaced legacy `pbrp.ml/docs/tools` URL in `pb_tools_info` with accurate not-bundled guidance.
  - `bootable/recovery/gui/theme/portrait_hdpi/extras.xml`: removed unused stray `_install_built_in_zip=1`.
- **Markdown cleanup & `README.md` rewrite**:
  - Removed obsolete Entry 001 `docs/01_architecture.md`..`docs/08_known_limitations.md` (which referenced removed `pbrp/` overlay paths and outdated `"Pending Stage 2"` / `"Compliant"` claims).
  - Updated stale `docs/` comments in `vendor/pb/config/pbrp_vars_compat.mk` and `vendor/utils/scripts/fetch_pbrp_tools.sh`.
  - Rewrote `README.md` with complete sync instructions (script + manual), host requirements, device-tree layout & `AndroidProducts.mk`/`pb_<codename>.mk`/`BoardConfig.mk` templates, and exact `x86_64` build commands.
  - Trimmed redundant boilerplate in `PBRP_REBORN_SOURCE_SETUP.md` and updated `PBRP_REBORN_STATUS.md` and `PBRP_REBORN_UI_FEATURE_MATRIX.md`.
- **Minor non-blocking note**: `gui/theme/portrait_hdpi/ui.xml:9` references `<preview>preview.png</preview>` (absent in `portrait_hdpi/images/`; affects custom-theme ZIP preview only).
- **Local compilation**: **not performed**.

---

## 2026-12-26 — Entry 007: Copyright, Attribution & AI-Assisted Development Disclosures

- Updated `README.md`, `PBRP_REBORN_LICENSE_AUDIT.md`, and `NOTICE` with explicit upstream copyright attribution, PBRP REBORN integration copyright notice, and an honest AI-assisted development disclosure.
- Corrected stale `pbrp/` and `docs/06_licensing_and_attribution.md` paths in `NOTICE` and noted that per-font TTF license verification remains `UNRESOLVED`.

---

## 2026-12-26 — Entry 008: Root `repo` Manifest Matching Official PBRP & OrangeFox

- Moved `manifest/pbrp.xml` → root `pbrp.xml`, removed `manifest/`, and placed verified `OrangeFox/Manifest` (`fox_16.0` @ `57c0eb5f6bba9474940d4009cb54388af89ad716`) `default.xml`, `twrp-default.xml`, `fox.xml`, and `remove-minimal.xml` at repo root with `<include name="pbrp.xml"/>` in `default.xml`.
- Users can now initialize and sync directly with standard `repo init -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0 && repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags` — matching official PBRP (`manifest_pb`) and OrangeFox (`Manifest`) with no wrapper script or manual `.repo/local_manifests/` copy.
- Updated `scripts/validate_pbrp.py`, `scripts/pbrp_sync.sh`, `README.md`, `PBRP_REBORN_SOURCE_SETUP.md`, and `PBRP_REBORN_ARCHITECTURE.md`.

---

## 2026-12-28 — Entry 009: Fix Critical AOSP 16 Soong Bootstrap Visibility Failure (Remove `linkfile` Symlinks)

- **Reported build failure** (`out/error.txt` + `out/IMG_20261228_082345_910.jpg`, device `udon`, `breakfast udon userdebug && mka recoveryimage`):
  - `error: pbrp-reborn/bootable/recovery/tools/image_generator/Android.bp:24:1: module "RecoveryImageGenerator" variant "linux_glibc_common": depends on //external/icu/icu4j:icu4j which is not visible to this module`
  - `soong bootstrap failed with: exit status 1` (34s).
  - Note: `source build/envsetup.sh` and `breakfast udon userdebug` succeeded prior to Soong bootstrap.
- **Root cause (verified directly in AOSP 16 source)**:
  - `build/soong/ui/build/finder.go:67` sets `FollowSymlinks: config.environ.IsEnvTrue("ALLOW_BP_UNDER_SYMLINKS")` (default `false`).
  - Soong ignored symlink `bootable/recovery -> ../pbrp-reborn/bootable/recovery` and scanned real directory `pbrp-reborn/bootable/recovery/...` under package path `//pbrp-reborn/bootable/recovery/...`.
  - 19 `visibility:` entries across 11 upstream AOSP 16 repos (`external/icu/icu4j`, `external/boringssl`, `external/brotli`, `external/bsdiff`, `external/bzip2`, `external/mdnsresponder`, `external/zlib`, `external/zstd`, `packages/modules/adb`, `system/core/init`) require `//bootable/recovery...`.
- **Fix (real directories, zero symlinks, single GitHub repo)**:
  - Created 3 subtree branches in `IQ-HARRY7/PBRP-REBORN` with byte-identical tree SHAs from `android-16.0` (`afd1b7d`): `recovery-16.0` (`ef6539b`), `vendor-pb-16.0` (`4ef526f`), `vendor-utils-16.0` (`1800ccf`).
  - Updated `pbrp.xml` to remove `<project path="pbrp-reborn">` + `<linkfile>` entries and declare 3 real-directory `<project>` checkouts (`bootable/recovery`, `vendor/pb`, `vendor/utils`; workspace project count `413` → `415`).
  - Updated `scripts/validate_pbrp.py` to forbid `pbrp-reborn` / `<linkfile>` symlinks and enforce real-directory `<project>` entries.
  - Updated `scripts/pbrp_sync.sh`, `README.md` (incl. upgrade cleanup `rm -rf pbrp-reborn bootable/recovery vendor/pb vendor/utils` + `git -C build/make apply ../../.repo/manifests/patches/build_make/0001-pbrp-build-hooks.patch`), `PBRP_REBORN_SOURCE_SETUP.md`, `PBRP_REBORN_ARCHITECTURE.md`, and `PBRP_REBORN_STATUS.md`.
- **Local compilation**: **not performed** (re-run `mka recoveryimage` on `x86_64` host `udon` after merging fix).

---

## 2026-12-28 — Entry 010: Fix Real-Device `udon` UI Overlap, Console Errors, APEX Use-After-Close, and Build-End Branding

- **First real-device build & boot** (`out/recovery.log`, `out/dmesg.log`, `out/IMG_20261228_114529_555.jpg`, `out/IMG_20261228_192020_405.jpg`, `out/IMG_20261228_192020_597.jpg`; OnePlus `udon`, `1240x2772`, kernel `5.10.209-android12-9-o-g8ba99bedf63b`, built from `recovery-16.0` @ `ef6539b`):
  - Real-directory subtree layout succeeded end-to-end: Soong bootstrap passed, recovery compiled and booted on hardware!
- **Root causes found & fixed (generic, device-independent)**:
  1. **Text overlapping on Main screen (`gui/button.cpp`, `gui/objects.hpp`)**: `fox_16.0`'s `GUIButton` omitted PBRP's `textplacementmain`, `large` (`LText`), and `TOP_RIGHT`/`BOTTOM_LEFT`/`BOTTOM_RIGHT` positioning. All 6 main cards (`477x288`, icon `72x72`, `font_pb` `48px`) rendered titles at card center (`y+144`, `[+120, +168]`), colliding with description line 1 (`[+118, +156]`). Restored `LText`, `textplacementmain`, `large`, clamped `mIconX`, `SetPlacement(TOP_LEFT)`, `SetMaxWidth` overflow scaling, and exact vertical centering for `BOTTOM_LEFT`/`BOTTOM_RIGHT` (`TOP_RIGHT` leaves 13px clear gap above description line 1). Also updated `portrait.xml` header (`PBRP-%pb_actual_build%`) and `ui.xml` status bar (`%pb_actual_build%`) to display `PBRP-4.0-UNOFFICIAL` instead of `PBRP-R12.0` (`TW_VERSION_VAR` left untouched).
  2. **Build-end `OrangeFOX` banner & `OrangeFox-R12.0-Unofficial-udon.{img,zip}` filenames (`vendor/utils/build/pbrp_vendor_hook.sh`, `vendor/utils/build/tasks/pbrp.mk`)**: `build/make/core/config.mk:786` runs `vendor/recovery/OrangeFox_A16.sh` (`OrangeFox_vendor.sh`), whose `FOX_OUT_NAME`, `Files/FoxBanner`, progress lines, and zip `update-binary` `ui_print` strings still say OrangeFox. Overrode `FOX_VENDOR` lazily via `vendor/utils/build/tasks/pbrp.mk` (included by `build/make/core/Makefile:8112`) with `vendor/utils/build/pbrp_vendor_hook.sh`, which patches a temporary copy at runtime (keeping `vendor/recovery` prebuilts/libs/signing/props 100% intact with zero 69 MB binary fork!) to emit `vendor/utils/.pb.1`, `Finished building PitchBlack Recovery Project`, `PBRP-<PB_OUT_VER>-<PB_OUT_TYPE>-<device>.{img,zip}`, and PBRP-branded installer `ui_print` output.
  3. **Console / Logs errors**:
     - Added all **74 missing translation keys** (`72` from `fox_16.0` `en.xml` with PBRP branding on `fox_welcome`, `fox_websites`, `fox_internal_fatal_i1`, `fox_internal_q1`, plus `fox_incremental_ota_bak_skip` and `restore`) into `bootable/recovery/gui/theme/common/languages/en.xml` (eliminates all 21 red `E:String resource '...' not found` lines seen on boot plus `usb_storage`; 0 missing C++ translation keys remain).
     - Rebranded user-facing console defaults/URLs in `twrp-functions.cpp` (`Welcome_Message`, `of_run_process*`), `twrp.cpp`, `partitionmanager.cpp`, and `orangefox.cpp` to PitchBlack Recovery Project / PBRP (`https://pitchblackrecovery.com/`, `https://github.com/PitchBlackRecoveryProject`, `https://t.me/pbrpcom`).
     - **`E:Unable to locate page ()` ×5 (`gui/action.cpp`, `data.cpp`)**: `pb_current_page` was only set in `gui/gui.cpp:694` (ORS CLI path), never during GUI navigation. Ported `pb_current_page` tracking into `GUIAction::page()` (skipping transient/self transitions so keyboard toggle on `terminalcommand` doesn't overwrite it), guarded empty `page_name` → `"main"`, and initialized `pb_current_page` to `"main"` in `DataManager::SetDefaultValues()`.
     - **`E:failed to mount loop: /tmp/com.android.apex.cts.shim.apex: Value too large for defined data type` (`twrpApex.cpp`)**: fixed upstream use-after-close bug where `close(fd)` ran before `lseek(fd, 0, SEEK_END)` (casting `-1` to `UINT64_MAX` in `lo_sizelimit` → `EOVERFLOW`). Also fixed `num` vs `device_no` for `makedev(7, num)` and `loadApexImage()`, checked `num < 0` / `apex_size < 0`, and closed leaked fds on error paths.
     - **`I:=> device id not found, using 'serialno'` (`data.cpp`)**: added `ro.serialno` / `ro.boot.serialno` fallback for modern Android 12+ `bootconfig` devices (`udon` exposes `ro.boot.serialno=28805c76`).
- **Observed device-tree / ROM / upstream-behavior items NOT modified in generic recovery**:
  - `Unable to mount /data/media/.foxs` & `I:Unable to decrypt metadata encryption` on `udon`: `dmesg.log` confirms missing `/init.recovery.services.qcom_decrypt.rc` and `/init.recovery.services.qcom_decrypt.fbe.rc`, KeyMint service (`android.hardware.security.keymint-service-qti.rc`) vs `keymaster 4.x` fallback, and `Failed to unmount '/vendor' (Device or resource busy)`. These are `device_oneplus_udon` / vendor decrypt blob issues, not generic PBRP bugs. (`TW_SETTINGS_FILE` `.foxs` left untouched to preserve Fox settings/epoch-drift compatibility under the hood.)
  - `I:Failed to load image from indeterminate033, error -1`: expected end-of-sequence probe by `AnimationResource` (`gui/resources.cpp:495-507`); frames `indeterminate001..032` load cleanly.
  - `Atomic commit failed ret=-22` (`minuitwrp/graphics_drm.cpp:930`): OPlus `nt37705` quad-pipe DRM driver response during screen blank/unblank; not suppressed blindly.
  - `I:Switching packages (OrangeFox)`: internal theme package identifier retained so `gui/pages.cpp` theme loading stays intact.
- **Validation**: `scripts/validate_pbrp.py` updated with regression checks for all fixes above. **Local compilation**: **not performed**.
- **Subtree branch sync required**: `bootable/recovery` → `recovery-16.0`, `vendor/utils` → `vendor-utils-16.0`.

---

## 2026-12-29 — Entry 011: Normalize Optional Quotes on `PB_TORCH_PATH` / `PB_TORCH_MAX_BRIGHTNESS`

- **Reported build failure** (`out/building_ERROR.txt`, `pb_beryl-bp2a-eng`, `device_xiaomi_beryl_recovery` `BoardConfig.mk:241`: `PB_TORCH_PATH := "/tmp/flashlight"`):
  - `bootable/recovery/gui/action.cpp:2699:15: error: use of undeclared identifier 'tmp'`
  - `#define PB_TORCH_PATH ""/tmp/flashlight""`
- **Comparison with official PBRP `android-14.0`**:
  - PBRP 14.0 `gui/libguitwrp_defaults.go:200-205` passed `PB_TORCH_PATH` raw (`"-DPB_TORCH_PATH="+getMakeVars(...)`), so quoted values worked while unquoted values would fail.
  - PBRP REBORN's `gui/libfoxui_defaults.go:301` wrapped `PB_TORCH_PATH` in `"..."` unconditionally, producing `""/tmp/flashlight""` when a device tree quoted it.
  - Audit also caught the same latent double-quote bug in the Make path: `bootable/recovery/pbrp_branding.mk:54` (`-DPB_TORCH_PATH='"$(PB_TORCH_PATH)"'`) and `vendor/pb/config/pbrp_vars_compat.mk:205` (`OF_FL_PATH1 ?= $(PB_TORCH_PATH)` → `orangefox.mk:290` `-DOF_FL_PATH1='"$(OF_FL_PATH1)"'` → `data.cpp:1019`).
- **Fix (accepts quoted, single-quoted, and unquoted values cleanly)**:
  - `bootable/recovery/gui/libfoxui_defaults.go`: trim surrounding quotes (`strings.TrimSpace(strings.Trim(strings.TrimSpace(...), "\"'"))`) on both `PB_TORCH_PATH` (then wrap once in `"..."`) and `PB_TORCH_MAX_BRIGHTNESS` (unquoted numeric macro), skipping empty values.
  - `bootable/recovery/pbrp_branding.mk`: strip optional `"` / `'` via `$(strip $(subst ",,$(subst ',,...)))` before emitting `-DPB_MAX_BRIGHT_VALUE` and `-DPB_TORCH_PATH`.
  - `vendor/pb/config/pbrp_vars_compat.mk`: strip optional `"` / `'` when bridging `PB_TORCH_PATH` → `OF_FL_PATH1` so upstream `orangefox.mk` stays unmodified and emits `-DOF_FL_PATH1='"/path"'`.
  - `scripts/validate_pbrp.py`: added static regression checks for all three files.
- **Local compilation**: **not performed** (verified via static validation and quote-normalization checks).
- **Subtree branches updated**: `bootable/recovery` → `recovery-16.0`, `vendor/pb` → `vendor-pb-16.0`.

---

## 2026-12-30 — Entry 012: Make Final ZIP Package & Runtime Identity Pure PBRP (OrangeFox Kept Under the Hood)

- **Comparison of real `beryl` build outputs** (`out/(OUR)PBRP-4.0-UNOFFICIAL-beryl.zip` 92 MB vs `out/(official)PBRP-beryl-4.0-20261230-0910-UNOFFICIAL.zip` 61 MB; both `vendor_boot` v4 recovery ramdisks decompressed and diffed):
  - **Under-the-hood foundation (kept 100% intact)**: modern Android 16 libs/crypto, `prebuilt/arm64/{ksud,magiskboot,magiskboot_updated,keystore2_v36,libc++_v36.so,...}`, `FFiles/*`, `sbin/fox_list_apps` (apps manager), `sbin/mmgui` (KernelSU/SukiSU/Magisk module manager), `sbin/foxstart.sh`, `sbin/bash`, `sbin/nano`, `system/etc/fox.cfg`, `system/etc/terminfo/`, Wi-Fi/crypto stacks, `ro.orangefox.*` internal props, and `orangefox_soong_config.mk`.
  - **Why `(OUR)` still looked like OrangeFox**:
    1. `pbrp_vendor_hook.sh` still ran OrangeFox's `do_create_update_zip()`, bundling `INSTALL.txt` ("Installation of OrangeFox"), OrangeFox's 30 KB `update-binary`, `sdcard/Fox/FoxFiles/{AromaFM,Magisk,uninstall}.zip` + `fox.bashrc` (22 MB), `META-INF/debug/fox_build_vars.txt`, `flash-*.{sh,bat}`, renaming `vendor_boot.img` → `recovery.img` + 39 MB `vendor_ramdisk_recovery.cpio`, and using OrangeFox's filename format.
    2. `OrangeFox_vendor.sh:1839` ran `sed -i "s/$TARGET_PRODUCT/fox_$FOX_DEVICE/g" $DEFAULT_PROP`, overwriting `pb_beryl` with `fox_beryl` in `prop.default`.
    3. 18 remaining user-visible `OrangeFox` console/error strings inside `bootable/recovery/`.
- **Minimal changes applied (no architecture redesign)**:
  - `vendor/utils/build/pbrp_vendor_hook.sh`:
    - Disabled `OrangeFox_vendor.sh`'s `fox_$FOX_DEVICE` rewrite so `prop.default` preserves `pb_<device>`.
    - Replaced `do_create_update_zip` invocation with `pbrp_create_update_zip`, producing an authentic PBRP flashable ZIP (`PBRP-<device>-<ver>-<YYYYMMDD-HHMM>-<type>.zip` + `.md5`) with `META-INF/com/google/android/update-binary`, `update-script`, optional `META-INF/keycheck`, modern `magiskboot` from `vendor/recovery/prebuilt/<arch>/`, real partition payload (`vendor_boot.img` / `init_boot.img` / `recovery.img` / `ramdisk-recovery.cpio`), optional local `PBRP/tools/`, and safe AOSP testkey signing via `sign_zip.sh` (restores unsigned zip cleanly if signing fails).
  - `vendor/utils/updater/update-binary`: added `vendor_ramdisk/recovery.cpio` and `vendor_ramdisk/*.cpio` detection for compatibility with modern canary `magiskboot` alongside legacy `*.cpio`.
  - Rebranded the remaining 18 user-visible `OrangeFox` strings in `twrp-functions.cpp`, `twrpRepacker.cpp`, `partition.cpp`, `fox_fifo/fox_fifo.cpp`, and `gui/pages.cpp` to `PBRP` / `PitchBlack Recovery Project` (all internal props/APIs untouched).
  - Added static regression checks in `scripts/validate_pbrp.py`.
- **Local compilation**: **not performed** (verified via dry-run hook transformation, mock ZIP-packager simulation incl. signing-failure fallback, `bash -n`, and `validate_pbrp.py`).
- **Subtree branches updated**: `bootable/recovery` → `recovery-16.0`, `vendor/utils` → `vendor-utils-16.0`.

---

## 2026-12-30 — Entry 013: Add Dynamic PBRP `INSTALL.txt`, Real-Name Fastboot Scripts, and `vendor_ramdisk_recovery.cpio`

- **Comparison of real `beryl` outputs** (`out/OrangeFox-R12.0-Unofficial-beryl.zip` 99 MB vs `out/PBRP-beryl-4.0-20261230-1531-UNOFFICIAL.zip` 40 MB):
  - Verified Entry 012 succeeded on real CI: `prop.default` preserves `ro.product.system.name=pb_beryl`, `ro.build.flavor=pb_beryl-eng`, and `ro.pb.version=4.0-16-20261230-beryl-UNOFFICIAL`, with real `vendor_boot.img`, modern `magiskboot` (988,984 B), `META-INF/keycheck`, and clean AOSP testkey signature.
  - Noted two real bugs in OrangeFox's helper scripts not to repeat: `flash-ramdisk.{sh,bat}` echoed `"ramdisk.cpio.gz"` while flashing `vendor_ramdisk_recovery.cpio`, and `flash-whole-image.{sh,bat}` renamed `vendor_boot.img` to `recovery.img` and ran `fastboot flash vendor_boot recovery.img`.
- **Minimal changes applied (no architecture redesign, zero hardcoded device/partition names)**:
  - Added shared `vendor/utils/build/gen_flash_extras.sh` (PBRP GPL-3.0-or-later header):
    - On `vendor_boot` builds, extracts `vendor_ramdisk_recovery.cpio` (also checks `vendor_ramdisk/recovery.cpio` for canary `magiskboot` and `ramdisk.cpio` for v3) using host `vendor/recovery/tools/magiskboot unpack -n` inside a cleaned temp dir, and emits `flash-ramdisk.{sh,bat}` targeting `vendor_boot:recovery <ramdisk_name>` at `fastbootd`.
    - For all `.img` payloads (`vendor_boot.img`, `init_boot.img`, `boot.img`, `recovery.img`), emits `flash-whole-image.{sh,bat}` using the real partition name and real image filename (LF + `0755` for `.sh`, CRLF for `.bat`).
    - Emits dynamic `INSTALL.txt` tailored to device, version, build type, detected image type/header version, A/B layout, ZIP flashing instructions, bootloader `fastboot` whole-image instructions, and `fastbootd` ramdisk instructions (when extracted).
  - Wired `gen_flash_extras.sh` into both `vendor/utils/build/pbrp_vendor_hook.sh` and `vendor/utils/build/tasks/pbrp.mk`.
  - Added static regression check in `scripts/validate_pbrp.py`.
- **Local compilation**: **not performed** (verified via `gen_flash_extras.sh` test runs across all 4 partition modes, dry-run hook transformation, `bash -n`, and `validate_pbrp.py`).
- **Subtree branch updated**: `vendor/utils` → `vendor-utils-16.0`.

---

## 2026-12-31 — Entry 014: Fix Relative `host_magiskboot` Path (Missing `flash-ramdisk.{sh,bat}`) & A/B / VAB Detection

- **Reported issue** (`out/PBRP-beryl-4.0-20261231-0719-UNOFFICIAL.zip`, GitHub Actions run `52906968392`):
  1. `flash-ramdisk.sh`, `flash-ramdisk.bat`, and `vendor_ramdisk_recovery.cpio` were missing — exact CI log: `-- WARNING: magiskboot unpack failed; skipping vendor_ramdisk_recovery.cpio extraction`.
     - Root cause: `gen_flash_extras.sh` ran `(cd "$vb_tmp" && "$HOST_MAGISKBOOT" unpack -n tmp.img)` where `HOST_MAGISKBOOT` was the relative path `vendor/recovery/tools/magiskboot`, which didn't exist inside `/tmp/pbrp_vb.XXXXXX`.
  2. `INSTALL.txt` printed `A/B Device : No (non-A/B)` and `update-binary` got `IS_AB=false` even though `beryl`'s `prop.default` has `ro.build.ab_update=true` and `ro.virtual_ab.enabled=true` (and `system/etc/recovery.fstab` has 23 `slotselect` entries).
     - Root cause: `build/make/core/Makefile:1766` does not forward `AB_OTA_UPDATER`, `PRODUCT_VIRTUAL_AB_OTA`, `PB_*`, or `FOX_*` flags into `FOX_VENDOR`.
- **Minimal fix**:
  - `vendor/utils/build/gen_flash_extras.sh`: resolve `HOST_MAGISKBOOT` to an absolute path before `cd "$vb_tmp"`, stop swallowing `magiskboot` error output on failure, and support `--vab true|false` (`Yes (Virtual A/B)`).
  - `vendor/utils/build/pbrp_vendor_hook.sh`: prefer absolute `$PBRP_TOP_DIR/vendor/recovery/tools/magiskboot`, check `PB_AB_DEVICE` / `PB_VIRTUAL_AB_DEVICE` alongside `FOX_*` / `OF_*` / `AB_OTA_UPDATER` / `PRODUCT_VIRTUAL_AB_OTA`, and fall back to built `prop.default` (`ro.virtual_ab.enabled=true`, `ro.build.ab_update=true`) and `recovery.fstab` (`slotselect`).
  - `scripts/validate_pbrp.py`: added static regression check.
- **Note for future v5.0 `PB_*` env bridging**: `vendor/pb/config/pbrp_vars_compat.mk` already maps `PB_AB_DEVICE`, `PB_VIRTUAL_AB_DEVICE`, `PB_ENABLE_APP_MANAGER`, `PB_ENABLE_KERNELSU_SUPPORT`, `PB_ENABLE_KERNELSU_NEXT_SUPPORT`, and `PB_ENABLE_SUKISU_SUPPORT` to `FOX_*` for Make/Soong; shell-level forwarding into `OrangeFox_vendor.sh` (e.g., via `fox_env.sh` or `pbrp_vendor_hook.sh`) is not yet wired and noted as a clean future enhancement.
- **Local compilation**: **not performed**.
- **Subtree branch updated**: `vendor/utils` → `vendor-utils-16.0`.

---

## 2026-12-31 — Entry 015: Fix Power-Button Double-Toggle (`gui.cpp` vs Theme `togglebacklight`)

- **Reported issue** (`pbrp_16` on OnePlus `udon` / `ossi`, `out/recovery (1).log`, `out/dmesg (2).log`):
  - Pressing Power locked the screen; subsequent short Power presses left it stuck; holding Power ~5 s brought up the lock screen.
  - Also reported a "frozen frame" instead of pure black while blanked.
- **Root cause proven from logs & source**:
  1. **Confirmed generic bug (double `blankTimer.toggleBlank()` on `KEY_POWER` release)**:
     - OrangeFox `fox_16.0`'s `gui/gui.cpp` (`process_EV_KEY`, lines 522 & 531) calls `blankTimer.toggleBlank()` directly on `KEY_POWER` release and expects zero XML `<touch key="power"><action function="togglebacklight"/></action>` bindings (confirmed: `fox_16.0` theme XMLs have zero `togglebacklight` entries).
     - PBRP's ported theme XMLs retained 12 legacy `<touch key="power">` → `togglebacklight` bindings (`gui/theme/common/portrait.xml`: `reboot_secondary`, `lock`, `readfile`; `gui/theme/portrait_hdpi/ui.xml`: 9 templates).
     - When `lock` is active, a single short Power release calls `blankTimer.toggleBlank()` (unblank → `2497`, `recovery (1).log:1499,1501,1503`) and 5 lines later calls `kb->KeyUp(KEY_POWER)` → `lock`'s `togglebacklight()` → `blankTimer.toggleBlank()` a second time (immediate re-blank → `0`, `recovery (1).log:1500,1502,1504`).
  2. **Separate observation on frozen-frame symptom (NOT changed without device `dmesg` proof)**:
     - `recovery (1).log:139` prints `Atomic Commit succeedUsing drm graphics.` during `drm_init()`, proving `drm_blank()` logs to unbuffered `stdout` (`twrp.cpp:423`).
     - Yet `TW_SCREEN_BLANK_ON_BOOT` (`recovery (1).log:141-143`, `dmesg (2).log:10324-10331`) changed `<NT37705>` backlight `2497 -> 0 -> 2497` in 0.502 ms with **zero** `Atomic Commit` messages and **zero** panel-off/on DSI commands, and `recovery (1).log:1498-1505` likewise has zero `Atomic Commit` messages. That indicates `gr_fb_blank()` was skipped (`-DTW_NO_SCREEN_BLANK` active in that build's `libfoxui` flags), even though public `snowwolf725/device_oneplus_udon/pbrp-16.0/BoardConfig.mk` does not set `TW_NO_SCREEN_BLANK := true`. `dmesg (2).log` also ends at `39.775s`, before the power-button test.
     - No speculative changes were made to `graphics_drm.cpp` or `blanktimer.cpp`.
- **Minimal fix**:
  - Removed the 3 duplicate `<touch key="power">` → `togglebacklight` blocks from `bootable/recovery/gui/theme/common/portrait.xml` and all 9 from `bootable/recovery/gui/theme/portrait_hdpi/ui.xml` (keeping `hkey="power"`, `power+voldown`, and `hkey="volup"` intact).
  - Added `g_suppress_togglebacklight` (`gui/gui.hpp`, `gui/pages.cpp`, `gui/gui.cpp`, `gui/action.cpp`) mirroring `mime` so custom user themes (`/PBRP/theme/ui.zip`) that still bind `togglebacklight` to `key="power"` cannot double-toggle while `kb->KeyUp()` keeps `mKeys` maps clean and UI buttons calling `togglebacklight` continue to work.
  - Added static regression check in `scripts/validate_pbrp.py`.
- **Local compilation**: **not performed**.
- **Subtree branch updated**: `bootable/recovery` → `recovery-16.0`.
