# PBRP REBORN — Source Setup & Sync Guide

This guide uses the **manifest-native Android `repo` workflow**. `IQ-HARRY7/PBRP-REBORN` is checked out by `repo` at `pbrp-reborn/` and linked into `bootable/recovery`, `vendor/pb`, and `vendor/utils` via standard `repo` directory `<linkfile>` entries.

> **Important**: Full AOSP 16.0 compilation targets `linux-x86_64` hosts (16–32 GB+ RAM, ~60–100 GB free disk). Do **not** compile locally on constrained ARM64 machines.

## Prerequisites

- `git`, `python3`, `patch`, `bash`, and Google [`repo`](https://storage.googleapis.com/git-repo-downloads/repo) (tested with launcher `v2.75`)
- Network access to `github.com`, `gitlab.com`, and (for full sync) `android.googlesource.com`

## 1. Clone PBRP REBORN (to obtain `manifest/pbrp.xml` and `scripts/pbrp_sync.sh`)

```bash
git clone -b android-16.0 https://github.com/IQ-HARRY7/PBRP-REBORN.git ~/PBRP-REBORN
cd ~/PBRP-REBORN
python3 scripts/validate_pbrp.py
./scripts/pbrp_sync.sh --verify-only
```

## 2A. Low-Storage Targeted Sync (PBRP Project Only — ~73 MB)

Verifies the manifest composition, enforces the exact OrangeFox manifest SHA (`57c0eb5f6bba9474940d4009cb54388af89ad716`), checks out `pbrp-reborn`, and creates the `bootable/recovery`, `vendor/pb`, and `vendor/utils` symlinks via `repo`:

```bash
./scripts/pbrp_sync.sh --path ~/pbrp-smoke --project-only -j2
```

## 2B. Full Android 16 Workspace Sync (x86_64 Build Host — ~60–100 GB)

```bash
./scripts/pbrp_sync.sh --path ~/pbrp-16 -j4
```

This runs:
1. `repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0` + verifies exact manifest `HEAD == 57c0eb5f6bba9474940d4009cb54388af89ad716`.
2. Copies `manifest/pbrp.xml` to `.repo/local_manifests/pbrp.xml` and checks for zero duplicate project paths or `<linkfile>` collisions.
3. Runs `repo sync -c -j4 --no-clone-bundle --no-tags`.
4. Verifies `pbrp-reborn` Git checkout, remote URL, and all three `repo`-managed directory symlinks (`bootable/recovery`, `vendor/pb`, `vendor/utils`).
5. Applies `patches/build_make/0001-pbrp-build-hooks.patch` to `build/make` (hooks `vendor/pb/config/pbrp_soong_config.mk` into `core/config.mk` after `BoardConfigTWRP.mk`, re-sources `vendor/pb/build/envsetup.sh` after `vendor/twrp/build/envsetup.sh`, and mirrors `PB_BUILD_DEVICE -> FOX_BUILD_DEVICE`).
6. Saves `repo manifest -r` to `~/pbrp-16/pbrp_pinned_manifest.xml` and writes `~/pbrp-16/pbrp_sync_report.json`.

## 3. Updating PBRP Later

```bash
cd ~/pbrp-16
repo sync -c --no-clone-bundle --no-tags pbrp-reborn
```

## 4. Adding a Device Tree (For Future Builds on an x86_64 Host)

Place your Android 16-compatible device tree in `~/pbrp-16/.repo/local_manifests/<device>.xml` and run `repo sync`. Include `vendor/pb/config/BoardConfigPb.mk` from `BoardConfig.mk` (do **not** manually re-include `vendor/twrp/config/BoardConfig{Kernel,Soong}.mk`, as `build/make/core/config.mk` already includes `BoardConfigTWRP.mk` afterward) and inherit `vendor/pb/config/common.mk` in `pb_<device>.mk`. Configure PBRP flags with `PB_*` while keeping existing `TW_*` variables unchanged.

## 5. Build Commands (x86_64 Host Only — Do Not Run on ARM64)

```bash
source build/envsetup.sh
breakfast <device> userdebug   # selects pb_<device>-bp2a-userdebug (fallback twrp_<device>-bp2a-userdebug)
mka pbrp                       # builds recovery/vendor_boot/init_boot image + PBRP-*.zip
```
