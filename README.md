# PBRP REBORN — Android 16+

Manifest-native **PitchBlack Recovery Project (PBRP)** source integration targeting **Android 16+** on top of **OrangeFox Recovery `fox_16.0`** (`android-16.0.0_r1`).

`IQ-HARRY7/PBRP-REBORN` is registered as a first-class Android `repo` project (`pbrp-reborn`) via [`manifest/pbrp.xml`](manifest/pbrp.xml) and exposes `bootable/recovery`, `vendor/pb`, and `vendor/utils` through `repo`-managed directory `<linkfile>` entries.

> **Current status**: Manifest integration, isolated project-only `repo sync`, full 413-project shallow upstream `repo sync` (`--depth=1`, `81G`), and static validation **passed** on `fix/manifest-native-source-integration` ([PR #1](https://github.com/IQ-HARRY7/PBRP-REBORN/pull/1), awaiting review/merge into `android-16.0`). **Compilation, runtime, and device testing have NOT been performed** (AOSP 16 prebuilts require an `x86_64` Linux build host). See [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md).

---

## 1. Host Requirements

### Full Recovery Image Build (`linux-x86_64`)
- **CPU/Arch**: `x86_64` Linux (AOSP 16 prebuilts target `linux-x86_64`)
- **RAM**: 16 GB minimum (32 GB+ recommended for Soong/Kati)
- **Disk**: ~100–130 GB free (`81G` for shallow sync + build `out/`)
- **Packages** (Debian/Ubuntu):
  ```bash
  sudo apt update && sudo apt install -y \
    git python3 patch bash zip unzip rsync curl \
    gcc g++ clang make bison flex gperf bc cpio \
    lz4 xz-utils zstd libncurses6 openjdk-21-jdk
  ```
- **Google `repo` tool**:
  ```bash
  mkdir -p ~/.local/bin
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o ~/.local/bin/repo
  chmod +x ~/.local/bin/repo
  export PATH="$HOME/.local/bin:$PATH"
  ```

### Static Validation Only (ARM64 or x86_64)
Requires only `git`, `python3`, `bash`, and (for sync checks) `repo`.

---

## 2. How to Sync Properly

### Option A — Automated Sync Script (Recommended)

Clone this repository first to get `manifest/pbrp.xml`, `scripts/pbrp_sync.sh`, and `patches/build_make/0001-pbrp-build-hooks.patch`:

```bash
# Use -b android-16.0 after PR #1 is merged, or -b fix/manifest-native-source-integration before merge.
git clone -b fix/manifest-native-source-integration https://github.com/IQ-HARRY7/PBRP-REBORN.git ~/PBRP-REBORN
cd ~/PBRP-REBORN

# Full Android 16 workspace (~81 GB shallow)
./scripts/pbrp_sync.sh --path ~/pbrp-16 -j4
```

What `pbrp_sync.sh` does:
1. Initializes `OrangeFox/Manifest` (`fox_16.0`) with `--depth=1` and verifies pinned SHA `57c0eb5f6bba9474940d4009cb54388af89ad716`.
2. Installs `manifest/pbrp.xml` at `.repo/local_manifests/pbrp.xml` and verifies zero duplicate project paths or `<linkfile>` collisions across all 413 projects.
3. Runs `repo sync -c -j4 --no-clone-bundle --no-tags` (checks out `pbrp-reborn` and creates `bootable/recovery`, `vendor/pb`, and `vendor/utils` symlinks via `repo`).
4. Applies `patches/build_make/0001-pbrp-build-hooks.patch` to `build/make`.
5. Emits `pbrp_pinned_manifest.xml` (`repo manifest -r`) and `pbrp_sync_report.json`.

For a low-storage manifest/project check (~74 MB, no AOSP sync):
```bash
./scripts/pbrp_sync.sh --path ~/pbrp-smoke --project-only -j2
```

### Option B — Manual `repo` Sync

```bash
mkdir -p ~/pbrp-16 && cd ~/pbrp-16
repo init -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0 --depth=1 --no-clone-bundle
mkdir -p .repo/local_manifests
cp ~/PBRP-REBORN/manifest/pbrp.xml .repo/local_manifests/pbrp.xml
repo sync -c -j4 --no-clone-bundle --no-tags
git -C build/make apply ~/PBRP-REBORN/patches/build_make/0001-pbrp-build-hooks.patch
```

### Updating Later

```bash
cd ~/pbrp-16
repo sync -c --no-clone-bundle --no-tags pbrp-reborn
```

*(Note: `manifest/pbrp.xml` tracks `revision="android-16.0"`. To test an unmerged branch in a local sync, override `revision=` in your copy at `.repo/local_manifests/pbrp.xml`.)*

---

## 3. How & Where to Configure a Device Tree

Default sync removes Xiaomi reference trees (`device/xiaomi/mondrian`, `device/xiaomi/sm84xx-common`) so the workspace stays OEM- and SoC-agnostic.

### Where to Place Device Trees

Put your Android 16-compatible device tree (and any common/kernel trees) at:

```text
~/pbrp-16/device/<vendor>/<codename>/
```

Either clone it directly or declare it in `~/pbrp-16/.repo/local_manifests/<codename>.xml` and run `repo sync`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <project name="<org>/android_device_<vendor>_<codename>"
           path="device/<vendor>/<codename>"
           remote="github"
           revision="<branch>" />
</manifest>
```

### Required Device Tree Files

```text
device/<vendor>/<codename>/
├── AndroidProducts.mk      # Registers pb_<codename> product(s)
├── pb_<codename>.mk        # Product makefile inheriting vendor/pb/config/common.mk
├── BoardConfig.mk          # Includes vendor/pb/config/BoardConfigPb.mk + partition flags
├── recovery.fstab          # Android 16 partition layout (logical/dynamic, metadata, userdata)
└── prebuilt/               # Kernel/DTB/DTBO/modules (if using prebuilt kernel)
```

#### `AndroidProducts.mk`
```makefile
PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/pb_<codename>.mk

COMMON_LUNCH_CHOICES := \
    pb_<codename>-bp2a-userdebug \
    pb_<codename>-bp2a-eng
```

#### `pb_<codename>.mk`
```makefile
# Inherit base Android/AOSP product first (exact base depends on your tree)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# Inherit PBRP common configuration (adds zip, keycheck, version props, packages)
$(call inherit-product, vendor/pb/config/common.mk)

PRODUCT_DEVICE := <codename>
PRODUCT_NAME := pb_<codename>
PRODUCT_BRAND := <vendor>
PRODUCT_MODEL := <Model Name>
PRODUCT_MANUFACTURER := <vendor>
```

#### `BoardConfig.mk` (PBRP Integration Section)
```makefile
# Include PBRP BoardConfig wrapper (bridges PB_* -> FOX_*/OF_* and adds recovery sepolicy).
# IMPORTANT: Do NOT manually include vendor/twrp/config/BoardConfigKernel.mk or
# BoardConfigSoong.mk here — build/make/core/config.mk includes BoardConfigTWRP.mk
# unconditionally afterward, and double-inclusion resets twrpVarsPlugin.
include vendor/pb/config/BoardConfigPb.mk

# Required by orangefox.mk / recovery UI
BOARD_BOOT_HEADER_VERSION := 4       # Match your device's actual boot header version
TW_MAX_BRIGHTNESS := 4095            # Match /sys/class/backlight/.../max_brightness
TW_THEME := portrait_hdpi            # Or set TARGET_SCREEN_WIDTH / TARGET_SCREEN_HEIGHT

# Partition layout — set ONLY the flag matching your device:
# 1. Dedicated recovery partition (A-only or A/B): leave the three flags below unset.
# 2. Recovery in init_boot (Android 13-16 GKI):
#    BOARD_USES_INIT_BOOT_IMAGE := true
# 3. Recovery in vendor_boot:
#    BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
# 4. Recovery as boot:
#    BOARD_USES_RECOVERY_AS_BOOT := true

# Optional PBRP overrides (keep existing TW_* variables unchanged)
PB_MAINTAINER := <your_name>
PB_BUILD_TYPE := Unofficial          # Unofficial | Official | Beta
PB_DISABLE_DEFAULT_TREBLE_COMP := true
# PB_TORCH_PATH := /sys/class/leds/led:torch_0
# PB_TORCH_MAX_BRIGHTNESS := 200
```

> **Optional Soong/envsetup check**: Ensure `patches/build_make/0001-pbrp-build-hooks.patch` is applied to `build/make` so `PB_*` flags export into `twrpVarsPlugin` and `breakfast()` is not overwritten by `vendor/twrp/build/envsetup.sh`.

> **Official builds**: `PB_OFFICIAL=true` checks `vendor/utils/pb_devices.json`, which is intentionally `{}` in this repo until maintainers are added. Leave `PB_OFFICIAL` unset for unofficial builds.

---

## 4. How to Start Building (`x86_64` Linux Host)

```bash
cd ~/pbrp-16
export ALLOW_MISSING_DEPENDENCIES=true
export PB_BUILD_DEVICE=<codename>

source build/envsetup.sh
breakfast <codename> userdebug     # selects pb_<codename>-bp2a-userdebug (fallback twrp_<codename>-bp2a-userdebug)

# Build the flashable recovery ZIP (also builds the matching recovery/boot/vendor_boot/init_boot image)
mka pbrp
```

Or build only the raw image first:
```bash
mka recoveryimage      # dedicated recovery partition
mka vendorbootimage    # vendor_boot recovery
mka initbootimage      # init_boot GKI recovery
mka bootimage          # recovery-as-boot
```

### Build Outputs
- **Flashable ZIP**: `out/target/product/<codename>/PBRP-<codename>-<version>-<YYYYMMDD-HHMM>-<TYPE>.zip`
- **Raw image**: `out/target/product/<codename>/{recovery,vendor_boot,init_boot}.img` (or `ramdisk-recovery.cpio` for recovery-as-boot)

*(Do **not** use `mka cookies` for recovery ZIPs — `cookies` is a legacy ROM-OTA alias from `vendor_pb` targeting `INTERNAL_OTA_PACKAGE_TARGET`.)*

### External Tool ZIPs
Third-party archives formerly under `vendor/utils/PBRP/tools/*.zip` are **not pre-bundled** pending license and SHA-256 verification. At runtime, tapping a button in **Tools** expects a user-supplied ZIP at `/sdcard/PBRP/tools/<name>.zip` and warns cleanly if missing.

---

## 5. Static Validation

```bash
cd ~/PBRP-REBORN
python3 scripts/validate_pbrp.py
./scripts/pbrp_sync.sh --verify-only
```

---

## 6. Documentation & Audits

- [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md) — Current validation state & open blockers
- [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md) — Chronological engineering log
- [PBRP_REBORN_ARCHITECTURE.md](PBRP_REBORN_ARCHITECTURE.md) — Repo layout & layer boundaries
- [PBRP_REBORN_SOURCE_SETUP.md](PBRP_REBORN_SOURCE_SETUP.md) — Concise sync/setup reference
- [PBRP_REBORN_BUILD_GRAPH_AUDIT.md](PBRP_REBORN_BUILD_GRAPH_AUDIT.md) — Make/Soong inclusion chains, vendor reconciliation, `PB_*` map
- [PBRP_REBORN_UI_FEATURE_MATRIX.md](PBRP_REBORN_UI_FEATURE_MATRIX.md) — Theme pages, actions & end-to-end feature trace
- [PBRP_REBORN_DEPENDENCY_MATRIX.md](PBRP_REBORN_DEPENDENCY_MATRIX.md) — `pbrp-default.xml` → Android 16 mapping
- [PBRP_REBORN_SOURCE_RECONCILIATION.md](PBRP_REBORN_SOURCE_RECONCILIATION.md) — PBRP 14.0 → 16.0 recovery file reconciliation
- [PBRP_REBORN_SYNC_VALIDATION.md](PBRP_REBORN_SYNC_VALIDATION.md) — Recorded `repo sync` test evidence
- [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) — Per-component license status (incl. `UNRESOLVED` items)

## Copyright, Attribution & Licensing

Each upstream component retains its own original copyright notices and license — the root GPL-3.0 [LICENSE](LICENSE) does not replace or relicense individual Apache-2.0, BSD, or third-party files:

- **PitchBlack Recovery Project (PBRP)** — Copyright (C) 2018–2026 PitchBlack Recovery Project (`android-14.0` reference: Apache-2.0 / GPL-3.0)
- **OrangeFox Recovery Project** — Copyright (C) 2018–2026 The OrangeFox Recovery Project (`fox_16.0` foundation: GPL-3.0-or-later / Apache-2.0)
- **TeamWin Recovery Project (TWRP)** — Copyright (C) 2012–2026 TeamWin / Dees_Troy / bigbiff (Apache-2.0 / GPL-3.0)
- **Android Open Source Project (AOSP)** — `android-16.0.0_r1` (Apache-2.0)
- **CyanogenMod (`keycheck`)** — Copyright (C) 2010 AOSP, 2015–2016 The CyanogenMod Project (BSD / Apache-2.0)
- **PBRP REBORN integration layer & documentation** — Copyright (C) 2026 PBRP REBORN Contributors
## Just putting some personal efforts to bring up support for Modern devices. 


## Documentation & Audit Deliverables

See [LICENSE](LICENSE), [NOTICE](NOTICE), and [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) (including items marked `UNRESOLVED` pending verification before redistribution).

## AI-Assisted Development Notice

Portions of this Android 16+ integration — including manifest modernization, C++ porting, build-graph and UI cross-reference auditing, static validation scripts, and documentation — were developed with **AI assistance** under project direction. All AI-assisted changes remain subject to human code review, full `x86_64` compilation, runtime testing, device validation, and final license verification before release.
Each component keeps its own original license (Apache-2.0, GPL-3.0-or-later, BSD); see [LICENSE](LICENSE), [NOTICE](NOTICE), and [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) (including items marked `UNRESOLVED`).

## Copyright 
some OrangeFox Source code is used to build this. the OrangeFox licence & Copyright headers are preserved. All credits goes to Pitch Black recovery project & OrangeFox recovery project.

## AI Assisted development 
Agentic AI is used to build this. (Antigravity)
