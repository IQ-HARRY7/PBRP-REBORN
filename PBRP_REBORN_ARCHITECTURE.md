# PBRP REBORN — Architecture

## Native `repo` Project Integration

`IQ-HARRY7/PBRP-REBORN` is integrated as a **first-class Android `repo` project** — not a manual post-sync overlay:

- **Single authoritative root manifest set** (matching official PBRP `manifest_pb` and OrangeFox `Manifest`):
  - `default.xml` (includes `twrp-default.xml` -> `fox.xml` + `remove-minimal.xml`, and `pbrp.xml`).
  - Users sync directly via `repo init -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0 && repo sync` — no wrapper script or `.repo/local_manifests/` copy required.
  - Derived from `OrangeFox/Manifest` (`fox_16.0` @ `57c0eb5f6bba9474940d4009cb54388af89ad716`).
- **Real-directory `repo` checkouts (no symlinks / no `pbrp-reborn/` wrapper dir)**:
  - AOSP 16 Soong sets `FollowSymlinks: config.environ.IsEnvTrue("ALLOW_BP_UNDER_SYMLINKS")` (`build/soong/ui/build/finder.go:67`), so symlinking `bootable/recovery -> ../pbrp-reborn/bootable/recovery` causes Soong to load modules under `//pbrp-reborn/bootable/recovery/...`, breaking 19 upstream `//bootable/recovery...` visibility rules (starting with `//external/icu/icu4j:icu4j`).
  - `pbrp.xml` therefore checks out three `git subtree split` branches directly at their canonical AOSP paths:
    - `bootable/recovery` (`IQ-HARRY7/PBRP-REBORN`, branch `recovery-16.0`)
    - `vendor/pb` (`IQ-HARRY7/PBRP-REBORN`, branch `vendor-pb-16.0`)
    - `vendor/utils` (`IQ-HARRY7/PBRP-REBORN`, branch `vendor-utils-16.0`)
  - The root manifest + `patches/build_make/0001-pbrp-build-hooks.patch` live at `.repo/manifests/` after `repo init`.

## Layer Ownership Boundaries

```
Workspace (415 projects via repo)
├── bootable/recovery/            <- IQ-HARRY7/PBRP-REBORN (recovery-16.0) [REAL dir]
│   ├── OrangeFox fox_16.0 core, fox_fifo/, libfoxui engine (licenses preserved)
│   ├── PBRP Heart (pbfun.{hpp,cpp}), pb_compat.hpp, pbrp_branding.mk
│   ├── PBRP C++ ports (action.cpp, objects.hpp, gui.cpp, pages.cpp,
│   │   libfoxui_defaults.go, data.cpp, twrp.cpp, twrp-functions.{hpp,cpp},
│   │   partition.cpp, partitionmanager.cpp, orangefox.cpp,
│   │   openrecoveryscript.cpp, twinstall.cpp, orscmd/Android.mk)
│   └── gui/theme/                <- Complete authentic PBRP theme (196 files, 27 valid XMLs)
├── vendor/pb/                    <- IQ-HARRY7/PBRP-REBORN (vendor-pb-16.0) [REAL dir]
│   └── config/, build/{envsetup.sh,fingerprint.mk,tasks/cookies.mk}, sepolicy/
├── vendor/utils/                 <- IQ-HARRY7/PBRP-REBORN (vendor-utils-16.0) [REAL dir]
│   └── build/tasks/pbrp.mk, updater/, keycheck/, pb_devices.*, pb_tools.json, scripts/
├── .repo/manifests/              <- IQ-HARRY7/PBRP-REBORN (android-16.0: *.xml, patches/)
├── vendor/recovery/              <- OrangeFox/vendor/recovery (main) [upstream, unmodified]
├── vendor/twrp/                  <- OrangeFox/vendor/twrp (fox_16.0) [upstream, unmodified]
├── build/make/                   <- OrangeFox/build/make (fox_16.0) [+ minimal 3-hunk hook]
└── ...                           <- Unmodified AOSP android-16.0.0_r1 / fox_16.0 / lineage-23.2 repos
```

## Detailed Companion Audits

- [PBRP_REBORN_SOURCE_RECONCILIATION.md](PBRP_REBORN_SOURCE_RECONCILIATION.md) — Every PBRP Android 14 recovery path classified
- [PBRP_REBORN_DEPENDENCY_MATRIX.md](PBRP_REBORN_DEPENDENCY_MATRIX.md) — Every `pbrp-default.xml` project mapped to Android 16
- [PBRP_REBORN_UI_FEATURE_MATRIX.md](PBRP_REBORN_UI_FEATURE_MATRIX.md) — Every theme page and action mapped to `gui/action.cpp`
- [PBRP_REBORN_BUILD_GRAPH_AUDIT.md](PBRP_REBORN_BUILD_GRAPH_AUDIT.md) — Make/Soong, `vendor/pb`, `vendor/utils`, and `PB_*` variable audit
- [PBRP_REBORN_SYNC_VALIDATION.md](PBRP_REBORN_SYNC_VALIDATION.md) — Real targeted `repo sync` smoke test evidence
- [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md) — Append-only chronological record
