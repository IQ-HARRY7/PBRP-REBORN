# PBRP REBORN — Source Setup & Sync Guide

This guide describes how to assemble a clean, reproducible **PBRP Android 16+** workspace using this repository together with the verified **OrangeFox `fox_16.0`** (`android-16.0.0_r1`) upstream foundation.

> **Important**: Full AOSP 16.0 compilation targets `linux-x86_64` hosts (16–32 GB+ RAM, ~60–100 GB free disk). Source checkout and static validation work on both `x86_64` and `aarch64` Linux. Do **not** compile locally on constrained ARM64 machines.

## Prerequisites

- `git`, `repo`, `python3`, `patch`, `bash`
- Internet access to `https://github.com`, `https://gitlab.com`, and `https://android.googlesource.com`
- ~60–100 GB free disk for the full shallow upstream sync (if performing a full sync)

## 1. Clone PBRP REBORN

```bash
git clone -b android-16.0 https://github.com/IQ-HARRY7/PBRP-REBORN.git ~/PBRP-REBORN
cd ~/PBRP-REBORN
```

## 2. Verify Prerequisites & Run Static Validation (No Build)

```bash
python3 scripts/validate_pbrp.py
./scripts/pbrp_sync.sh --verify-only
```

## 3. Initialize & Sync a Full Android 16 Workspace

Use `--symlink` to link `bootable/recovery`, `vendor/pb`, and `vendor/utils` from `~/PBRP-REBORN` without duplicating files on disk (or omit `--symlink` to copy them):

```bash
./scripts/pbrp_sync.sh --path ~/pbrp-16 --symlink -j4
```

What `pbrp_sync.sh` does:
1. Runs `repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0` (verified baseline `57c0eb5f6bba9474940d4009cb54388af89ad716`).
2. Installs `manifest/pbrp.xml` into `.repo/local_manifests/pbrp.xml` (removes Xiaomi `mondrian`/`sm84xx-common` reference device trees).
3. Runs `repo sync -c -j4 --no-clone-bundle --no-tags`.
4. Links (or copies) `bootable/recovery`, `vendor/pb`, and `vendor/utils` from `~/PBRP-REBORN` into `~/pbrp-16/`.
5. Applies `patches/build_make/0001-pbrp-build-hooks.patch` to `build/make` (verified against `2709bd0baf0b2ae2299b5f5654bf5e1b46a26370`).

## 4. Expected Workspace Layout

```
~/pbrp-16/
├── bootable/recovery/    <- PBRP REBORN (from ~/PBRP-REBORN)
├── vendor/pb/            <- PBRP REBORN (from ~/PBRP-REBORN)
├── vendor/utils/         <- PBRP REBORN (from ~/PBRP-REBORN)
├── vendor/recovery/      <- OrangeFox vendor/recovery (main)
├── vendor/twrp/          <- OrangeFox vendor/twrp (fox_16.0)
├── build/make/           <- OrangeFox build/make (fox_16.0 + minimal PBRP hook)
├── build/soong/          <- OrangeFox build/soong (fox_16.0)
└── ...                   <- Remaining AOSP android-16.0.0_r1 / fox_16.0 projects
```

## 5. Adding a Device Tree (For Future Builds on an x86_64 Host)

Place your Android 16-compatible device tree in `~/pbrp-16/.repo/local_manifests/<device>.xml` and run `repo sync`. Include `vendor/pb/config/BoardConfigPb.mk` from `BoardConfig.mk` and inherit `vendor/pb/config/common.mk` in the device product makefile. Configure PBRP flags with `PB_*` while keeping existing `TW_*` variables unchanged.
