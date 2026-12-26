# PBRP REBORN — Architecture

## Why `bootable/recovery/`, `vendor/pb/`, and `vendor/utils/` Live Directly in This Repo

Per `PBRP_REBORN_EXECUTION_DIRECTIVE.md` Section 8, upstream repos are not vendored unnecessarily unless the architecture requires it. Here:

- `https://github.com/IQ-HARRY7/PBRP-REBORN.git` is the **single authorized destination repository** (no separate GitHub org repositories exist for `PBRP-REBORN`).
- PBRP's customized recovery (`bootable/recovery/`), `vendor/pb/`, and `vendor/utils/` are the core PBRP deliverables and must be directly inspectable, diffable, and ready to link into an Android 16 workspace.
- Unmodified AOSP `android-16.0.0_r1` and OrangeFox `fox_16.0` supporting repositories (~360 projects: `bionic`, `build/soong`, `system/*`, `hardware/*`, `external/*`, `prebuilts/*`, `vendor/twrp`, `vendor/recovery`) are **not** duplicated here; they are synced reproducibly from upstream via `manifest/` and `scripts/pbrp_sync.sh`.

## Source Layer Boundaries

```
IQ-HARRY7/PBRP-REBORN (branch: android-16.0)
├── bootable/recovery/        OrangeFox fox_16.0 recovery foundation (39d5a53c...)
│   │                         + PBRP Heart (pbfun.{hpp,cpp}), pb_compat.hpp,
│   │                           pbrp_branding.mk, C++ ports (gui/action.cpp,
│   │                           gui/gui.cpp, gui/pages.cpp, gui/objects.hpp,
│   │                           gui/libfoxui_defaults.go, data.cpp, twrp.cpp,
│   │                           twrp-functions.{hpp,cpp}, openrecoveryscript.cpp,
│   │                           twrpinstall/twinstall.cpp, Android.mk,
│   │                           orangefox.mk, orscmd/Android.mk, variables.h)
│   └── gui/theme/            Authentic PBRP android-14.0 theme (196 files:
│                             161 PNGs, 7 TTFs, 27 valid XML 1.0 files incl.
│                             23 languages), migrated to FoxUiEngine includes
├── vendor/pb/                PBRP BoardConfig, Soong bridge, PB_* -> FOX_*/OF_*
│                             compat layer (126 mappings), common/packages/version,
│                             sepolicy, offline-safe vendorsetup.sh
├── vendor/utils/             mka pbrp packager (recovery/vendor_boot/init_boot/
│                             ramdisk-recovery.cpio), update-binary, keycheck,
│                             offline-safe pb_devices.py, pb_tools.json
├── manifest/                 OrangeFox fox_16.0 manifest + pbrp.xml overlay
│                             (removes hardcoded mondrian/sm84xx-common)
├── patches/build_make/       Minimal 2-hunk hook for OrangeFox build/make
└── scripts/                  pbrp_sync.sh + static-only validate_pbrp.py
```

## Compatibility Rules

1. **`PB_*` public namespace**: `vendor/pb/config/pbrp_vars_compat.mk` mirrors 126 `PB_*` flags into `FOX_*`/`OF_*` only when set and not already overridden (`?=`).
2. **`TW_*` preserved untouched**: Zero TWRP variables are renamed or redefined.
3. **OrangeFox internals preserved**: `fox_fifo/`, `orangefox.cpp`, `libfoxui` engine, `vendor/twrp`, and `vendor/recovery` remain intact so Android 16 dynamic partitions, `fastbootd`, AVB, FBE, and Keymint v36 continue working.
4. **OEM/SoC-agnostic**: No hardcoded device tree (`mondrian`/`sm84xx-common` removed from default sync). Add device trees via `.repo/local_manifests/`.

For full history of every change, see [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md).
