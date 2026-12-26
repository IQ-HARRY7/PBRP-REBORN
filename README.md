# PBRP REBORN — Android 16+

Real, integrated **PitchBlack Recovery Project (PBRP)** source tree targeting **Android 16+** on top of the verified **OrangeFox Recovery `fox_16.0`** foundation (`android-16.0.0_r1`), with PBRP's authentic UI/UX, Heart of PBRP (`pbfun`), C++ recovery ports, `vendor/pb`, `vendor/utils`, `PB_*` variable compatibility layer, preserved `TW_*` semantics, and reproducible Android 16 `repo` manifest.

> **Execution status**: Source integration and static validation complete. **No local build was performed** (per `PBRP_REBORN_EXECUTION_DIRECTIVE.md`). See [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md) and [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md).

## Repository Layout

- **`bootable/recovery/`** — Complete PBRP Android 16+ recovery source tree built on verified OrangeFox `fox_16.0` (`39d5a53cea572de18dbbfe0de0e19081287e4d20`), including:
  - Authentic PBRP `gui/theme/` (all 196 files: 161 PNGs, 7 TTFs, 27 validated XML 1.0 files across 23 languages) migrated to FoxUiEngine (`<xml name="/twres/...">`).
  - Heart of PBRP (`pbfun.{hpp,cpp}`), `pb_compat.hpp`, `pbrp_branding.mk`, and ported PBRP C++ hooks in `gui/action.cpp`, `gui/objects.hpp`, `gui/gui.cpp`, `gui/pages.cpp`, `gui/libfoxui_defaults.go`, `data.cpp`, `twrp.cpp`, `twrp-functions.{hpp,cpp}`, `openrecoveryscript.cpp`, `twrpinstall/twinstall.cpp`, `Android.mk`, `orangefox.mk`, `orscmd/Android.mk`, and `variables.h`.
- **`vendor/pb/`** — `BoardConfigPb.mk`, `BoardConfigSoong.mk`, `pbrp_vars_compat.mk` (126 `PB_* -> FOX_*/OF_*` mappings, zero `TW_*` renames), `pbrp_soong_config.mk`, `common.mk`, `packages.mk`, `version.mk`, `sepolicy/`, offline-safe `vendorsetup.sh`.
- **`vendor/utils/`** — Modernized `mka pbrp` packager (`recovery.img`, `vendor_boot.img`, `init_boot.img`, `ramdisk-recovery.cpio`), `updater/update-binary`, `keycheck/`, offline-safe `pb_devices.py`, and isolated `pb_tools.json` + `scripts/fetch_pbrp_tools.sh`.
- **`manifest/`** — Complete Android 16 manifest (`default.xml`, `twrp-default.xml`, `fox.xml`, `remove-minimal.xml`, `pbrp.xml` removing hardcoded Xiaomi `mondrian`/`sm84xx-common`).
- **`patches/build_make/`** — Minimal 2-hunk hook patch for `OrangeFox/build/make` (`2709bd0baf0b2ae2299b5f5654bf5e1b46a26370`).
- **`scripts/`** — `pbrp_sync.sh` and static-only `validate_pbrp.py`.

## Governance Documents

- [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md) — Chronological engineering change record
- [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md) — Live component status and validation labels
- [PBRP_REBORN_ARCHITECTURE.md](PBRP_REBORN_ARCHITECTURE.md) — Layer boundaries and integration design
- [PBRP_REBORN_SOURCE_SETUP.md](PBRP_REBORN_SOURCE_SETUP.md) — Clean checkout & `repo` sync guide
- [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) — Licensing, notices, and excluded archives

## Quick Start

```bash
# Static validation (no local build)
python3 scripts/validate_pbrp.py

# Clean Android 16 workspace sync (x86_64 host for future builds)
./scripts/pbrp_sync.sh --path ~/pbrp-16 --symlink -j4
```

## Licensing

See [LICENSE](LICENSE) (GPL-3.0) and [NOTICE](NOTICE). All upstream AOSP, TWRP, OrangeFox, PBRP, CyanogenMod, and font copyright notices are preserved.
