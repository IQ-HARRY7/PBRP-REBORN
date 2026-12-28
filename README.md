# PBRP REBORN — Android 16+

Manifest-native **PitchBlack Recovery Project (PBRP)** source integration targeting **Android 16+** on top of **OrangeFox Recovery `fox_16.0`** (`android-16.0.0_r1`).

`IQ-HARRY7/PBRP-REBORN` is a direct Android `repo` manifest repository (root [`default.xml`](default.xml), [`twrp-default.xml`](twrp-default.xml), [`fox.xml`](fox.xml), [`remove-minimal.xml`](remove-minimal.xml), [`pbrp.xml`](pbrp.xml)) matching the official **PBRP** (`manifest_pb`) and **OrangeFox** (`Manifest`) sync workflow. It checks out `bootable/recovery` (`recovery-16.0`), `vendor/pb` (`vendor-pb-16.0`), and `vendor/utils` (`vendor-utils-16.0`) as **real directories** (no symlinks / no `pbrp-reborn/` wrapper directory), so AOSP 16 Soong resolves `//bootable/recovery/...` visibility cleanly.

> **Just putting some personal efforts to bring up support for Modern devices.**

> **Current status**: Root `repo` manifest, real-directory Soong fix (`fix/soong-real-dirs-no-symlink` — fixes `//pbrp-reborn/bootable/recovery/...` visibility error against `//external/icu/icu4j:icu4j` and 18 other AOSP 16 visibility rules), and static validation **passed**. **Compilation, runtime, and device testing have NOT succeeded yet** (awaiting re-test on `x86_64` host after merging this fix). See [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md).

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

## 2. How to Sync (Standard `repo` Workflow)

Matches official PBRP and OrangeFox — just `repo init` and `repo sync` (no pre-cloning or wrapper scripts required):

```bash
mkdir -p ~/pbrp && cd ~/pbrp

# Initialize the manifest directly with repo
# (Use -b android-16.0 once PR #1 is merged)
repo init --depth=1 -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0

# Sync all 415 projects (~81 GB shallow)
repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags

# Apply the 3-hunk build/make hook (exports PB_* to twrpVarsPlugin and preserves breakfast())
git -C build/make apply ../../.repo/manifests/patches/build_make/0001-pbrp-build-hooks.patch
```

### Upgrading an Existing Symlink Workspace (`pbrp-reborn/` → Real Directories)

If you previously synced the old `pbrp-reborn` symlink layout (which failed Soong bootstrap with `//pbrp-reborn/bootable/recovery/tools/image_generator` visibility error):

```bash
cd ~/pbrp
rm -rf pbrp-reborn bootable/recovery vendor/pb vendor/utils
repo init -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0
repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags bootable/recovery vendor/pb vendor/utils
```

### Updating Later

```bash
cd ~/pbrp
repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags
```

Or sync only PBRP:
```bash
repo sync -c --no-clone-bundle --no-tags bootable/recovery vendor/pb vendor/utils
```

### Maintainer Note: Updating the Three Subtree Branches

`recovery-16.0`, `vendor-pb-16.0`, and `vendor-utils-16.0` are split from `android-16.0` with:
```bash
git subtree push origin --prefix=bootable/recovery recovery-16.0
git subtree push origin --prefix=vendor/pb vendor-pb-16.0
git subtree push origin --prefix=vendor/utils vendor-utils-16.0
```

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

Some OrangeFox source code is used to build this; all OrangeFox license and copyright headers are preserved. Credits go to PitchBlack Recovery Project and OrangeFox Recovery Project. See [LICENSE](LICENSE), [NOTICE](NOTICE), and [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) (including items marked `UNRESOLVED` pending verification before redistribution).

## AI-Assisted Development Notice

Agentic AI (Antigravity) was used to assist with parts of this Android 16+ integration — including manifest modernization, C++ porting, build-graph and UI cross-reference auditing, static validation scripts, and documentation — under project direction. All AI-assisted changes remain subject to human code review, full `x86_64` compilation, runtime testing, device validation, and final license verification before release.
