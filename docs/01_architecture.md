# 01 — Architecture

## Design Goal

PBRP REBORN brings **PitchBlack Recovery Project (PBRP)** to **Android 16+** by layering PBRP's identity, build namespace, vendor utilities, Heart of PBRP (`pbfun`), and theme XMLs cleanly on top of the verified **OrangeFox Recovery `fox_16.0`** foundation (`android-16.0.0_r1` AOSP base).

It is **not** a cosmetic rebrand of OrangeFox and **not** a wholesale fork of OrangeFox's recovery engine.

## Three-Layer Separation

```
┌──────────────────────────────────────────────────────────┐
│  PBRP Project Layer  (pbrp/)                             │
│  • Identity & branding (pbrp_branding.mk, ro.pb.*)       │
│  • PB_* -> FOX_*/OF_* bridge (pbrp_vars_compat.mk)       │
│  • Soong bridge (pbrp_soong_config.mk, pbVarsPlugin)     │
│  • PBRP UI/UX theme XMLs (FoxUiEngine-compatible)        │
│  • Heart of PBRP (pbfun.{hpp,cpp}) & pb_compat.hpp       │
│  • Vendor utilities (mka pbrp, update-binary, keycheck)  │
├──────────────────────────────────────────────────────────┤
│  TWRP Compatibility Layer (Unchanged)                    │
│  • All TW_* variables retain original names & semantics  │
│  • vendor/twrp remains unmodified                        │
├──────────────────────────────────────────────────────────┤
│  OrangeFox fox_16.0 Foundation (Minimal Patch Hooks)     │
│  • Android 16.0.0_r1 AOSP base                           │
│  • Dynamic partitions, fastbootd, AVB, FBE/Keymint v36   │
│  • libfoxui (FoxUiEngine), fox_fifo, external/libvterm   │
│  • build/make, build/soong, bionic, system/*             │
└──────────────────────────────────────────────────────────┘
```

## Minimal Upstream Patch Footprint

Only two upstream repositories receive minimal, `git apply --check`-verified patches:

1. `bootable/recovery` (`pbrp/patches/bootable_recovery/0001-pbrp-integration.patch`)
   - `Android.mk`: conditionally compiles `pbfun.cpp` when present.
   - `orangefox.mk`: `-include $(LOCAL_PATH)/pbrp_branding.mk` before evaluating foundation flags.
   - `variables.h`: `#if __has_include("pb_compat.hpp")` guard to include PBRP constants.
   - `twrp.cpp`: sets `ro.pb.version`, `ro.pb.device`, and PBRP DataManager identity variables (`pb_ver`, `pb_info`, `pb_device`, `pb_maintainer`, `pb_build`) under `#ifdef PB_BUILD`.
2. `build/make` (`pbrp/patches/build_make/0001-pbrp-build-hooks.patch`)
   - `core/config.mk`: includes `vendor/pb/config/pbrp_soong_config.mk` immediately before `vendor/recovery/orangefox_soong_config.mk`.
   - `envsetup.sh`: mirrors `PB_BUILD_DEVICE` to `FOX_BUILD_DEVICE` if unset.

`vendor/twrp` and `vendor/recovery` require **zero** source patches.

## OEM- and SoC-Agnostic Architecture

OrangeFox's `fox.xml` includes Xiaomi-specific reference device trees (`device/xiaomi/mondrian`, `device/xiaomi/sm84xx-common`). PBRP's `manifest/pbrp.xml` removes both from default sync so the base manifest stays generic across OEMs and SoCs. Individual device trees belong in `.repo/local_manifests/`.
