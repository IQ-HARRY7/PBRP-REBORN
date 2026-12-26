# 07 — Build Guide

## Host Requirements

### Full Android 16 Recovery Image Compilation
- **Architecture**: `x86_64` Linux (AOSP `android-16.0.0_r1` prebuilts in `prebuilts/clang/host/linux-x86`, `prebuilts/build-tools`, `prebuilts/go/linux-x86`, `prebuilts/bazel/linux-x86_64`, and `prebuilts/rust` target `linux-x86_64`).
- **RAM**: 16 GB minimum (32 GB+ recommended for Soong/Kati linking).
- **Disk**: ~60–100 GB free for shallow sync + `out/`.
- **Packages**: `git`, `repo`, `python3`, `patch`, `bash`, `zip`, `unzip`, `rsync`, `gcc`/`g++`, `clang`, `make`, `bison`, `flex`, `gperf`, `bc`, `cpio`, `lz4`, `xz-utils`, `zstd`, `libncurses5`/`libncurses6`, `openjdk-21-jdk`.

### Validation-Only / Integration Development (Linux ARM64 & x86_64)
- Works directly on **Linux ARM64** (including 2 vCPU / 7.3 GiB RAM containers):
  ```bash
  python3 scripts/validate_pbrp.py
  ```
- Also runs automatically on `ubuntu-latest` (`x86_64`) via `.github/workflows/validate.yml`.

## Step-by-Step Full Build (x86_64 Linux)

1. Sync and assemble the PBRP 16.0 tree:
   ```bash
   ./scripts/pbrp_sync.sh --path ~/pbrp-16 -j4
   ```
2. Add your Android 16-compatible device tree (and any required common/kernel trees) under `~/pbrp-16/.repo/local_manifests/<device>.xml` and run `repo sync`.
   - Ensure your device's product makefile inherits `vendor/pb/config/common.mk` (for `pb_<device>` targets) or keeps `twrp_<device>` while including `vendor/pb/config/BoardConfigPb.mk` from `BoardConfig.mk`.
3. Configure using PBRP's `PB_*` namespace (keep existing `TW_*` variables intact):
   ```bash
   cd ~/pbrp-16
   export PB_BUILD_DEVICE=<device>
   export ALLOW_MISSING_DEPENDENCIES=true
   source build/envsetup.sh
   lunch twrp_<device>-bp2a-eng   # or pb_<device>-bp2a-eng
   ```
4. Build the recovery image and flashable zip:
   ```bash
   mka recoveryimage   # or bootimage / vendorbootimage / initbootimage
   mka pbrp
   ```

## Environment-Specific Note (Bringing-Up Host)

Observed host during bring-up (2026-12-26): Ubuntu 24.04 `aarch64`, 2 vCPUs, 7.3 GiB RAM (1.7 GiB available), 8.0 GiB swap (4.5 GiB available), 154 GiB free disk. Because `linux-x86_64` prebuilts cannot execute natively on `aarch64` without emulation and available RAM is below AOSP 16 Soong requirements, full image compilation was **not** executed on this host.
