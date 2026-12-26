# PBRP REBORN — Build Graph, Vendor, and Variable Audit

> **Note**: This is a static build-graph audit. Local compilation (`make`/`mka`/`ninja`/`gcc`/`g++`/`clang`) was intentionally **not** executed per `PBRP_REBORN_EXECUTION_DIRECTIVE.md`.

## 1. Complete Build-Graph Inclusion Chains & Custom Target Proofs

Verified directly against upstream `OrangeFox/build/make` (`fox_16.0` @ `2709bd0baf0b2ae2299b5f5654bf5e1b46a26370`), `OrangeFox/vendor/twrp` (`fox_16.0` @ `3e0b71f4d1f624f7ea462507a1b974d80cc65627`), and `OrangeFox/vendor/recovery` (`main` @ `1998cfcaca9bb247ea20d587e565676faa281de9`).

| Target / Subsystem | 1. Defined In | 2. Inclusion Path (Proof) | 3. Activator | 4. Dependencies | 5. Expected Outputs | 6. Required Device Config |
|---|---|---|---|---|---|---|
| `pbrp` (flashable recovery ZIP) | `vendor/utils/build/tasks/pbrp.mk:98` | `build/make/core/Makefile:8112` executes `-include $(sort $(wildcard vendor/*/build/tasks/*.mk))` (when `dont_bother != true`) | `mka pbrp` | `$(pbrpimage)` (`INSTALLED_RECOVERYIMAGE_TARGET` / `INSTALLED_VENDOR_BOOTIMAGE_TARGET` / `INSTALLED_INIT_BOOTIMAGE_TARGET` / `INSTALLED_BOOTIMAGE_TARGET` + `RECOVERY_RESOURCE_ZIP`) + conditional `keycheck` (if in `PRODUCT_PACKAGES`) | `$(OUT)/PBRP-$(TARGET_DEVICE)-$(VERSION)-<UTC>-<TYPE>.zip` | `TARGET_DEVICE`, partition flags (`BOARD_USES_INIT_BOOT_IMAGE` / `BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT` / `BOARD_USES_RECOVERY_AS_BOOT` / `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT`), `AB_OTA_UPDATER` or `PRODUCT_VIRTUAL_AB_OTA` |
| `cookies` (legacy ROM-OTA alias) | `vendor/pb/build/tasks/cookies.mk:16` | `build/make/core/Makefile:8112` (`vendor/*/build/tasks/*.mk`) | `mka cookies` (NOT for recovery ZIP — use `mka pbrp`) | `$(INTERNAL_OTA_PACKAGE_TARGET)` | `$(PRODUCT_OUT)/pb-$(PB_EFFECTIVE_ROM_VERSION).zip` + `.md5sum` | Full ROM OTA product (`PB_ROM_VERSION` optional; falls back to `$(TARGET_DEVICE)`) |
| `breakfast` / `bib` / `pushboot` (envsetup) | `vendor/pb/build/envsetup.sh` | `build/make/envsetup.sh:1166` (`source_vendorsetup`) sources `vendor/pb/vendorsetup.sh`, then line `1170` sources `vendor/twrp/build/envsetup.sh` (which previously clobbered `breakfast`/`pushboot`!). Fixed by `patches/build_make/0001-pbrp-build-hooks.patch` re-sourcing `vendor/pb/build/envsetup.sh` right after line `1170`. | `source build/envsetup.sh` | `vendor/twrp/vars/aosp_target_release` (`bp2a`), `device/*/*/vendorsetup.sh` | `pb_<dev>-bp2a-<variant>` (fallback `twrp_<dev>-bp2a-<variant>`) | Device tree `AndroidProducts.mk` + `pb_<dev>.mk` (no fake `pb_generic` product) |
| Recovery build vars (`PB_*` -> `FOX_*/OF_*`) | `vendor/pb/config/pbrp_vars_compat.mk` + `bootable/recovery/pbrp_branding.mk` | Make path: `bootable/recovery/Android.mk` -> `orangefox.mk:24` -> `-include pbrp_branding.mk` -> `-include pbrp_vars_compat.mk`. Soong path: `build/make/core/config.mk:476` -> `vendor/twrp/config/BoardConfigTWRP.mk` -> `BoardConfigSoong.mk` (creates `twrpVarsPlugin`) -> patch hook -> `vendor/pb/config/pbrp_soong_config.mk` -> `add_soong_config_var,twrpVarsPlugin,$(PB_EXPORT_TO_SOONG)` -> `vendor/recovery/orangefox_soong_config.mk`. | Automatic when `0001-pbrp-build-hooks.patch` is applied | `vendor/pb/config/BoardConfigSoong.mk` (`PB_EXPORT_TO_SOONG` list) | `LOCAL_CFLAGS` (`-DPB_*`, `-DMTAINER`) + `twrpVarsPlugin` Soong config vars | Optional `PB_*` overrides in device `BoardConfig.mk`; `TW_*` unchanged |
| Vendor package config | `vendor/pb/config/common.mk` + `packages.mk` + `version.mk` | Inherited by device `pb_<device>.mk` (`$(call inherit-product, vendor/pb/config/common.mk)`) | Device tree product makefile | `external/zip`, `vendor/utils/keycheck`, and the 18 shared packages (identical to `vendor/twrp/config/packages.mk`) | `PRODUCT_PACKAGES`, `ro.modversion`, `ro.pb.version`, `ro.pb.build.type`, `ro.pb.fingerprint` | Device tree `pb_<device>.mk` |
| PBRP Soong namespace | `vendor/pb/config/pbrp_soong_config.mk` (exports into `twrpVarsPlugin`) | `build/make/core/config.mk:484` (patched hook) | Automatic with `0001-pbrp-build-hooks.patch` | `build/make/core/config.mk:476` creates `twrpVarsPlugin` | `PB_TORCH_PATH`, `PB_TORCH_MAX_BRIGHTNESS`, `PB_BUILD_TYPE`, `PB_BUILD_DEVICE`, `PB_OFFICIAL`, `PB_ENABLE_TREBLE_CHECK`, `PB_DISABLE_DEFAULT_TREBLE_COMP`, `PB_DISABLE_DEFAULT_DM_VERITY`, `PB_FORCE_DD_FLASH`, `PB_LANDSCAPE_MODE` | None (all default empty unless set) |
| `keycheck` | `vendor/utils/keycheck/Android.mk` | `vendor/utils/Android.mk:28` (`all-makefiles-under`) | `PRODUCT_PACKAGES += keycheck` (via `vendor/pb/config/common.mk`) or `mka keycheck` | `libc` static (`LOCAL_FORCE_STATIC_EXECUTABLE := true`; invalid `-Wl,-dynamic-linker,/sbin/linker64` removed!) | `$(TARGET_RECOVERY_ROOT_OUT)/sbin/keycheck` | Any arch (static); copied into ZIP `META-INF/` by `pbrp.mk` when present |
| `libfoxui` & PBRP theme install | `bootable/recovery/gui/Android.bp` + `gui/libfoxui_defaults.go` | Linked statically by `bootable/recovery/Android.mk:143` (`LOCAL_STATIC_LIBRARIES += libfoxui libvold`); `libfoxui` is the sole consumer in-tree | Building `recovery` | `external/libvterm`, `external/libpng`, `external/freetype`, `external/jsoncpp`, `libminuitwrp`, `libaosprecovery`; `libfoxui_defaults.go` now falls back to `gui/pages.cpp` for `TW_THEME_VERSION` (`3`) instead of writing `0`! | `libfoxui.a` + `$(OUT)/recovery/root/twres/` (196 PBRP theme files) | `TW_THEME` or `TARGET_SCREEN_WIDTH`/`HEIGHT` or `DEVICE_RESOLUTION` |
| Recovery image generation | `bootable/recovery/Android.mk` (`recovery`) + AOSP `build/make/core/Makefile` | Standard AOSP recovery/vendor_boot/init_boot/boot rules | `mka recoveryimage` / `vendorbootimage` / `initbootimage` / `bootimage` / `pbrp` | `pbfun.cpp`, `data.cpp`, `twrp.cpp`, `partition.cpp`, `partitionmanager.cpp`, `orangefox.cpp`, `openrecoveryscript.cpp`, `twrp-functions.cpp`, `libfoxui`, `libvold`, `orscmd`, `me.twrp.twrpapp.apk` | `recovery.img` / `vendor_boot.img` / `init_boot.img` / `ramdisk-recovery.cpio` | Standard Android 16 device `BoardConfig.mk` + `recovery.fstab` + `TW_MAX_BRIGHTNESS` + `BOARD_BOOT_HEADER_VERSION` |
| `twrp_soong` (legacy phony) | `vendor/pb/Android.mk` | `vendor/pb/Android.mk` | Explicit `mka twrp_soong` only (nothing depends on it) | `teamwin` | Phony only; `LOCAL_POST_INSTALL_CMD` mutating tracked `dummy/Android.bp` removed | None |

### Real Build-Graph Defects Found & Fixed in This Pass
1. **`vendor/pb/build/envsetup.sh` was clobbered** by `build/make/envsetup.sh:1170` sourcing `vendor/twrp/build/envsetup.sh` after `source_vendorsetup`. Fixed via `patches/build_make/0001-pbrp-build-hooks.patch` (re-sources `vendor/pb/build/envsetup.sh` after `vendor/twrp`) and preserved `CUSTOM_DEVICES_ONLY`, `vendorsetup.sh` scanning, `bib=breakfast`, and `userdebug` default variant.
2. **`BoardConfigPb.mk` / `BoardConfigSoong.mk` double-included `vendor/twrp/config/BoardConfig{Kernel,Soong}.mk`**, causing `vendor/twrp/config/BoardConfigSoong.mk:43` (`SOONG_CONFIG_twrpVarsPlugin :=`) to reset previously added vars, and created an unused **`pbVarsPlugin`** namespace that zero Go plugins read. Fixed: dropped duplicate includes and dead `pbVarsPlugin`; routed all 10 `PB_EXPORT_TO_SOONG` vars through `pbrp_soong_config.mk` into `twrpVarsPlugin`.
3. **`vendor/utils/keycheck/Android.mk`** combined `LOCAL_FORCE_STATIC_EXECUTABLE := true` with `-Wl,-dynamic-linker,/sbin/linker64` (invalid on static binaries and `arm64`-only). Removed `-Wl,-dynamic-linker,/sbin/linker64`.
4. **`vendor/utils/build/tasks/pbrp.mk`** hardcoded `vendor/recovery/prebuilt/arm64/magiskboot_updated`. Made architecture-aware (`PB_MAGISKBOOT_ARCH` from `TARGET_ARCH`; confirmed `OrangeFox/vendor/recovery` ships both `arm64/` and `arm/` prebuilts), added conditional `keycheck` prerequisite, and dropped the obsolete `updater/awk` copy line.
5. **`vendor/pb/build/tasks/cookies.mk`** emitted `pb-.zip` if `PB_ROM_VERSION` was unset on recovery-only products. Added fallback to `$(TARGET_DEVICE)` and explicit `INTERNAL_OTA_PACKAGE_TARGET` error guard.
6. **`vendor/pb/Android.mk`** mutated tracked `vendor/pb/dummy/Android.bp` on install. Removed the mutating `LOCAL_POST_INSTALL_CMD`.
7. **`bootable/recovery/gui/libfoxui_defaults.go`** failed to find `TW_THEME_VERSION` in `variables.h` (OrangeFox `fox_16.0` defines `#define TW_THEME_VERSION 3` in `gui/pages.cpp:66`), writing `<themeversion>0</themeversion>` into `ui.xml`/`splash.xml`. Added fallback parser reading `gui/pages.cpp`.

## 2. Functional Equivalence Basis for Omitted `vendor_pb` / `vendor_utils` Items

- `build/core/certs.mk`: **0 diff lines** (byte-identical to `vendor/twrp/build/core/certs.mk`).
- `build/soong/Android.bp` & `generator/{generator,variables}.go`: `vendor/twrp` uses Android 16 Soong API (`VisitDirectDepsProxyAllowDisabled`, `android.ModuleProxy`, `Enabled(ctx)`) and defines `generated_kernel_includes` (exact duplicate module name if `vendor_pb` copy were retained!).
- `build/soong/soong_config.mk`: legacy pre-A12 `_json_contents` `"Omnirom"` struct, obsolete in A16 `add_soong_config_var`.
- `build/core/qcom_{target,utils}.mk`: `vendor/twrp` equivalents match functionally; `vendor_pb` only added 3 legacy 2018-era board names (`sdm632`, `sm6150`, `sm8150`/`msmnile`), which belong in device trees.
- `build/tasks/dt_image.mk`: `vendor/twrp` equivalent retained; `vendor_pb`'s extra prebuilt-DT/LZ4-DT branches are legacy non-GKI `dt.img` support.
- `build/tasks/kernel.mk` (697 diff lines) & `config/BoardConfigKernel.mk` (287 diff lines) & `build/tools/roomservice.py` (693 diff lines): replaced by Android 16-updated `vendor/twrp` equivalents.
- `build/tools/repopick.py` (23 diff lines): functionally equivalent in `vendor/twrp` (changes remote name `pb` -> `TeamWin`).
- `build/tools/sdat2img.py`: Python 2.7 (`print >> sys.stderr`), obsolete and unreferenced in recovery builds.
- `build/tools/extract_utils.sh`, `vdexExtractor`, `smali/*.jar`: ROM blob-extraction tools, 0 references in `bootable/recovery`, `vendor_twrp`, or `build/make`.
- `libfscrypt/` (`libfscrypttwrp`): superseded by AOSP 16 `libfscrypt` (`bootable/recovery/prebuilt/Android.mk:71`, `libtar/Android.mk:48`); 0 references to `libfscrypttwrp`.
- `vendor_utils/{build.sh,pb_deploy.sh,scripts/telegram.py,scripts/update_tools.sh,.github/workflows/tools_updater.yml}`: retired CircleCI/deploy/auto-push scripts (hardcoded legacy maintainer email/push).
- `vendor_utils/updater/awk`: excluded; `update-binary` does not invoke `awk` and no license/source is bundled.
- `vendor_utils/PBRP/tools/*.zip` (12 archives): isolated (not vendored pending per-archive license & SHA-256 verification). `gui/action.cpp` (`queuezip`) now refuses missing `/sdcard/PBRP/tools/*` files cleanly, and `extras.xml` / `en.xml` no longer falsely advertise them as pre-bundled.

## 3. Lunch / Product Integration

- `pb_<device>` becomes a real `lunch` target only when an Android 16 device tree supplies `AndroidProducts.mk` + `pb_<device>.mk` inheriting `vendor/pb/config/common.mk`. No fake generic product target is invented.
- `patches/build_make/0001-pbrp-build-hooks.patch` verified clean with `git apply --check` directly against live `OrangeFox/build/make` (`2709bd0baf0b2ae2299b5f5654bf5e1b46a26370`) and inside the full 413-project synced Android 16 workspace.

## 4. Real Synced-Workspace Package Verification (`vendor/pb/config/{common,packages}.mk`)

Scanned `Android.bp` / `Android.mk` across the full 413-project `fox_16.0` workspace (`external/`, `system/`, `vendor/utils/`, `bootable/recovery/`):

- **Found standalone modules (14/20)**: `zip` (`external/zip/Android.bp`), `keycheck` (`vendor/utils/keycheck/Android.mk`), `bash`, `e2fsck`, `fsck.exfat`, `mke2fs`, `nano`, `tune2fs`, `mkfs.ntfs`, `mount.ntfs`, `fsck.ntfs`, `mkshrc_vendor`, `toybox_vendor`, `sh_vendor`.
- **Provided by toybox (1/20)**: `lsof` (`external/toybox/Android.bp:336`, `toys/pending/lsof.c`).
- **Absent in minimal manifest (5/20 — inherited verbatim from `OrangeFox/vendor/twrp/config/packages.mk`)**: `htop`, `mount.exfat`, `openvpn`, `powertop`, `vim` (relies on `ALLOW_MISSING_DEPENDENCIES=true` exported by `build/make/envsetup.sh`; Android 16 kernels mount exFAT natively alongside `external/exfatprogs`).
- **`libfscrypt`**: verified `system/extras/libfscrypt/Android.bp:21` declares `name: "libfscrypt"` with `recovery_available: true`.

## 3. Official `vendor_pb` (`pb-14.0`, 43 files) Reconciliation

| Official File | Present in `vendor/pb`? | Disposition |
|---|---|---|
| `.gitignore` | No | Legacy CI / repo metadata excluded |
| `Android.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `LICENSE` | Yes | Retained / modernized in `vendor/pb/` |
| `__sample.circleci.yml` | No | Legacy CI / repo metadata excluded |
| `build/core/certs.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/core/qcom_target.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/core/qcom_utils.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/envsetup.sh` | Yes | Retained / modernized in `vendor/pb/` |
| `build/fingerprint.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `build/soong/Android.bp` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/soong/android/variable.go` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/soong/generator/generator.go` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/soong/generator/variables.go` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/soong/soong_config.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/tasks/cookies.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `build/tasks/dt_image.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/tasks/kernel.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/tools/Darwin/vdexExtractor` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `build/tools/Linux/vdexExtractor` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `build/tools/extract_utils.sh` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `build/tools/repopick.py` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/tools/roomservice.py` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `build/tools/sdat2img.py` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `build/tools/smali/NOTICE` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `build/tools/smali/baksmali.jar` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `build/tools/smali/smali.jar` | No | Legacy extraction/smali binary tools excluded (unneeded for recovery build; licensing unverified) |
| `config/BoardConfigKernel.mk` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `config/BoardConfigPb.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `config/BoardConfigSoong.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `config/common.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `config/packages.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `config/version.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `dummy/Android.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `libfscrypt/.clang-format` | No | Superseded by AOSP 16 `system/extras/libfscrypt` / `system/vold` (`fox_16.0`) |
| `libfscrypt/Android.bp` | No | Superseded by AOSP 16 `system/extras/libfscrypt` / `system/vold` (`fox_16.0`) |
| `libfscrypt/MODULE_LICENSE_APACHE2` | No | Superseded by AOSP 16 `system/extras/libfscrypt` / `system/vold` (`fox_16.0`) |
| `libfscrypt/NOTICE` | No | Superseded by AOSP 16 `system/extras/libfscrypt` / `system/vold` (`fox_16.0`) |
| `libfscrypt/fscrypt.cpp` | No | Superseded by AOSP 16 `system/extras/libfscrypt` / `system/vold` (`fox_16.0`) |
| `libfscrypt/include/fscrypt/fscrypt.h` | No | Superseded by AOSP 16 `system/extras/libfscrypt` / `system/vold` (`fox_16.0`) |
| `repopick.py` | No | Superseded by `OrangeFox/vendor/twrp` (`fox_16.0`) |
| `sepolicy/public/twrp.te` | Yes | Retained / modernized in `vendor/pb/` |
| `sepolicy/sepolicy.mk` | Yes | Retained / modernized in `vendor/pb/` |
| `vendorsetup.sh` | Yes | Retained / modernized in `vendor/pb/` |

## 4. Official `vendor_utils` (`pb`, 34 files) Reconciliation

| Official File | Present in `vendor/utils`? | Disposition |
|---|---|---|
| `.github/workflows/tools_updater.yml` | No | Retired legacy CI/deploy script (see `vendor/utils/README.md`) |
| `.pb.1` | Yes | Retained / modernized in `vendor/utils/` |
| `Android.mk` | Yes | Retained / modernized in `vendor/utils/` |
| `LICENSE` | Yes | Retained / modernized in `vendor/utils/` |
| `PBRP/tools/alloverlays.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/appdel.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/enablehal3.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/fpscan.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/magisk.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/magiskmanagerrecovery.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/magiskmanagerrecoverycli.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/mtp.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/noverity.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/overlays.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/rmpass.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `PBRP/tools/unrootmagisk.zip` | No | Isolated (not vendored pending per-archive license & SHA-256 verification; see `pb_tools.json`) |
| `build.sh` | No | Retired legacy CI/deploy script (see `vendor/utils/README.md`) |
| `build/tasks/pbrp.mk` | Yes | Retained / modernized in `vendor/utils/` |
| `keycheck/Android.mk` | Yes | Retained / modernized in `vendor/utils/` |
| `keycheck/MODULE_LICENSE_BSD` | Yes | Retained / modernized in `vendor/utils/` |
| `keycheck/NOTICE` | Yes | Retained / modernized in `vendor/utils/` |
| `keycheck/keycheck.c` | Yes | Retained / modernized in `vendor/utils/` |
| `keycheck/keycheck.h` | Yes | Retained / modernized in `vendor/utils/` |
| `pb_deploy.sh` | No | Retired legacy CI/deploy script (see `vendor/utils/README.md`) |
| `pb_devices.json` | Yes | Retained / modernized in `vendor/utils/` |
| `pb_devices.py` | Yes | Retained / modernized in `vendor/utils/` |
| `pb_tools.json` | Yes | Retained / modernized in `vendor/utils/` |
| `scripts/telegram.py` | No | Retired legacy CI/deploy script (see `vendor/utils/README.md`) |
| `scripts/tools_updater.py` | Yes | Retained / modernized in `vendor/utils/` |
| `scripts/update_tools.sh` | No | Retired legacy CI/deploy script (see `vendor/utils/README.md`) |
| `updater/awk` | No | Excluded (`update-binary` does not call `awk`; source/license unbundled) |
| `updater/update-binary` | Yes | Retained / modernized in `vendor/utils/` |
| `updater/update-script` | Yes | Retained / modernized in `vendor/utils/` |
| `vendorsetup.sh` | Yes | Retained / modernized in `vendor/utils/` |

## 5. `PB_*` -> `FOX_*/OF_*` Compatibility Map (126 Pairs, Zero `TW_*` Renames)

Precedence: all mappings use `?=` (one-way mirror from `PB_*` to foundation variable only when `PB_*` is non-empty and the foundation variable is unset). All `TW_*` variables remain untouched.

| `PB_*` Variable | Foundation Variable | Semantics |
|---|---|---|
| `PB_BUILD_DEVICE` | `FOX_BUILD_DEVICE` | One-way `?=` mirror |
| `PB_BUILD_TYPE` | `FOX_BUILD_TYPE` | One-way `?=` mirror |
| `PB_DEVICE_MODEL` | `FOX_DEVICE_MODEL` | One-way `?=` mirror |
| `PB_MAINTAINER_PATCH_VERSION` | `FOX_MAINTAINER_PATCH_VERSION` | One-way `?=` mirror |
| `PB_VARIANT` | `FOX_VARIANT` | One-way `?=` mirror |
| `PB_TARGET_DEVICES` | `FOX_TARGET_DEVICES` | One-way `?=` mirror |
| `PB_CURRENT_DEV_STR` | `FOX_CURRENT_DEV_STR` | One-way `?=` mirror |
| `PB_BUGGED_AOSP_ARB_WORKAROUND` | `FOX_BUGGED_AOSP_ARB_WORKAROUND` | One-way `?=` mirror |
| `PB_AB_DEVICE` | `FOX_AB_DEVICE` | One-way `?=` mirror |
| `PB_AB_DEVICE_WITH_RECOVERY_PARTITION` | `OF_AB_DEVICE_WITH_RECOVERY_PARTITION` | One-way `?=` mirror |
| `PB_VIRTUAL_AB_DEVICE` | `FOX_VIRTUAL_AB_DEVICE` | One-way `?=` mirror |
| `PB_VENDOR_BOOT_RECOVERY` | `FOX_VENDOR_BOOT_RECOVERY` | One-way `?=` mirror |
| `PB_RECOVERY_AB_FULL_REFLASH_RAMDISK` | `OF_RECOVERY_AB_FULL_REFLASH_RAMDISK` | One-way `?=` mirror |
| `PB_VANILLA_BUILD` | `FOX_VANILLA_BUILD` | One-way `?=` mirror |
| `PB_DYNAMIC_FULL_SIZE` | `OF_DYNAMIC_FULL_SIZE` | One-way `?=` mirror |
| `PB_DYNAMIC_SAMSUNG_FIX` | `FOX_DYNAMIC_SAMSUNG_FIX` | One-way `?=` mirror |
| `PB_FORCE_PREBUILT_KERNEL` | `OF_FORCE_PREBUILT_KERNEL` | One-way `?=` mirror |
| `PB_SKIP_PREBUILT_MODULES` | `OF_SKIP_PREBUILT_MODULES` | One-way `?=` mirror |
| `PB_FORCE_CHECK_RAMDISK_CHECKSUM` | `OF_FORCE_CHECK_RAMDISK_CHECKSUM` | One-way `?=` mirror |
| `PB_NO_REFLASH_CURRENT_PBRP` | `OF_NO_REFLASH_CURRENT_ORANGEFOX` | One-way `?=` mirror |
| `PB_PATCH_VBMETA_FLAG` | `FOX_PATCH_VBMETA_FLAG` | One-way `?=` mirror |
| `PB_PATCH_AVB20` | `OF_PATCH_AVB20` | One-way `?=` mirror |
| `PB_SUPPORT_VBMETA_AVB2_PATCHING` | `OF_SUPPORT_VBMETA_AVB2_PATCHING` | One-way `?=` mirror |
| `PB_USE_LZMA_COMPRESSION` | `OF_USE_LZMA_COMPRESSION` | One-way `?=` mirror |
| `PB_USE_LZ4_COMPRESSION` | `OF_USE_LZ4_COMPRESSION` | One-way `?=` mirror |
| `PB_USE_LZ4_BINARY` | `FOX_USE_LZ4_BINARY` | One-way `?=` mirror |
| `PB_USE_UPDATED_MAGISKBOOT` | `FOX_USE_UPDATED_MAGISKBOOT` | One-way `?=` mirror |
| `PB_FORCE_MAGISKBOOT_BOOT_PATCH_MIUI` | `OF_FORCE_MAGISKBOOT_BOOT_PATCH_MIUI` | One-way `?=` mirror |
| `PB_KEEP_DM_VERITY` | `OF_KEEP_DM_VERITY` | One-way `?=` mirror |
| `PB_KEEP_FORCED_ENCRYPTION` | `OF_KEEP_FORCED_ENCRYPTION` | One-way `?=` mirror |
| `PB_KEEP_DM_VERITY_FORCED_ENCRYPTION` | `OF_KEEP_DM_VERITY_FORCED_ENCRYPTION` | One-way `?=` mirror |
| `PB_DONT_PATCH_ENCRYPTED_DEVICE` | `OF_DONT_PATCH_ENCRYPTED_DEVICE` | One-way `?=` mirror |
| `PB_DONT_PATCH_ON_FRESH_INSTALLATION` | `OF_DONT_PATCH_ON_FRESH_INSTALLATION` | One-way `?=` mirror |
| `PB_NO_TREBLE_COMPATIBILITY_CHECK` | `OF_NO_TREBLE_COMPATIBILITY_CHECK` | One-way `?=` mirror |
| `PB_CHECK_OVERWRITE_ATTEMPTS` | `OF_CHECK_OVERWRITE_ATTEMPTS` | One-way `?=` mirror |
| `PB_BLOCK_OPERATIONS_AFTER_ROM_FLASH` | `OF_BLOCK_OPERATIONS_AFTER_ROM_FLASH` | One-way `?=` mirror |
| `PB_DONT_SUBSTITUTE_PERMISSIONS` | `OF_DONT_SUBSTITUTE_PERMISSIONS` | One-way `?=` mirror |
| `PB_WORKAROUND_BACKUP_BUG` | `OF_WORKAROUND_BACKUP_BUG` | One-way `?=` mirror |
| `PB_MASK_GET_FOLDER_SIZE_READ_ERRORS` | `OF_MASK_GET_FOLDER_SIZE_READ_ERRORS` | One-way `?=` mirror |
| `PB_REPORT_HARMLESS_MOUNT_ISSUES` | `OF_REPORT_HARMLESS_MOUNT_ISSUES` | One-way `?=` mirror |
| `PB_SKIP_FBE_DECRYPTION` | `OF_SKIP_FBE_DECRYPTION` | One-way `?=` mirror |
| `PB_SKIP_FBE_DECRYPTION_SDKVERSION` | `OF_SKIP_FBE_DECRYPTION_SDKVERSION` | One-way `?=` mirror |
| `PB_FBE_METADATA_MOUNT_IGNORE` | `OF_FBE_METADATA_MOUNT_IGNORE` | One-way `?=` mirror |
| `PB_REDUCE_DECRYPTION_TIMEOUT` | `OF_REDUCE_DECRYPTION_TIMEOUT` | One-way `?=` mirror |
| `PB_DEFAULT_KEYMASTER_VERSION` | `OF_DEFAULT_KEYMASTER_VERSION` | One-way `?=` mirror |
| `PB_NO_KEYMASTER_VER_4X` | `OF_NO_KEYMASTER_VER_4X` | One-way `?=` mirror |
| `PB_FIX_DECRYPTION_ON_DATA_MEDIA` | `OF_FIX_DECRYPTION_ON_DATA_MEDIA` | One-way `?=` mirror |
| `PB_SKIP_DECRYPTED_ADOPTED_STORAGE` | `OF_SKIP_DECRYPTED_ADOPTED_STORAGE` | One-way `?=` mirror |
| `PB_UNBIND_SDCARD_F2FS` | `OF_UNBIND_SDCARD_F2FS` | One-way `?=` mirror |
| `PB_BIND_MOUNT_SDCARD_ON_FORMAT` | `OF_BIND_MOUNT_SDCARD_ON_FORMAT` | One-way `?=` mirror |
| `PB_REFRESH_ENCRYPTION_PROPS_BEFORE_FORMAT` | `OF_REFRESH_ENCRYPTION_PROPS_BEFORE_FORMAT` | One-way `?=` mirror |
| `PB_WIPE_METADATA_AFTER_DATAFORMAT` | `OF_WIPE_METADATA_AFTER_DATAFORMAT` | One-way `?=` mirror |
| `PB_FORCE_DATA_FORMAT_F2FS` | `OF_FORCE_DATA_FORMAT_F2FS` | One-way `?=` mirror |
| `PB_FORCE_DATA_FORMAT_EXT4` | `OF_FORCE_DATA_FORMAT_EXT4` | One-way `?=` mirror |
| `PB_FORCE_CASEFOLDING` | `OF_FORCE_CASEFOLDING` | One-way `?=` mirror |
| `PB_ENABLE_FS_COMPRESSION` | `OF_ENABLE_FS_COMPRESSION` | One-way `?=` mirror |
| `PB_DISPLAY_FORMAT_FILESYSTEMS_DEBUG_INFO` | `OF_DISPLAY_FORMAT_FILESYSTEMS_DEBUG_INFO` | One-way `?=` mirror |
| `PB_UNMOUNT_SDCARDS_BEFORE_REBOOT` | `OF_UNMOUNT_SDCARDS_BEFORE_REBOOT` | One-way `?=` mirror |
| `PB_LOOP_DEVICE_ERRORS_TO_LOG` | `OF_LOOP_DEVICE_ERRORS_TO_LOG` | One-way `?=` mirror |
| `PB_BUILD_BASH` | `FOX_BUILD_BASH` | One-way `?=` mirror |
| `PB_EXCLUDE_NANO_EDITOR` | `FOX_EXCLUDE_NANO_EDITOR` | One-way `?=` mirror |
| `PB_EXCLUDE_ZIP` | `FOX_EXCLUDE_ZIP` | One-way `?=` mirror |
| `PB_ENABLE_LPTOOLS` | `OF_ENABLE_LPTOOLS` | One-way `?=` mirror |
| `PB_ENABLE_ALL_PARTITION_TOOLS` | `OF_ENABLE_ALL_PARTITION_TOOLS` | One-way `?=` mirror |
| `PB_ENABLE_USB_STORAGE` | `OF_ENABLE_USB_STORAGE` | One-way `?=` mirror |
| `PB_ENABLE_APP_MANAGER` | `FOX_ENABLE_APP_MANAGER` | One-way `?=` mirror |
| `PB_ENABLE_FRP_ADDON` | `OF_ENABLE_FRP_ADDON` | One-way `?=` mirror |
| `PB_ENABLE_LAB` | `OF_ENABLE_LAB` | One-way `?=` mirror |
| `PB_USE_DMSETUP` | `FOX_USE_DMSETUP` | One-way `?=` mirror |
| `PB_USE_DMCTL` | `OF_USE_DMCTL` | One-way `?=` mirror |
| `PB_SUPPORT_OZIP_DECRYPTION` | `OF_SUPPORT_OZIP_DECRYPTION` | One-way `?=` mirror |
| `PB_DELETE_MAGISK_ADDON` | `FOX_DELETE_MAGISK_ADDON` | One-way `?=` mirror |
| `PB_DELETE_INITD_ADDON` | `FOX_DELETE_INITD_ADDON` | One-way `?=` mirror |
| `PB_MOVE_MAGISK_INSTALLER_TO_RAMDISK` | `FOX_MOVE_MAGISK_INSTALLER_TO_RAMDISK` | One-way `?=` mirror |
| `PB_ENABLE_KERNELSU_SUPPORT` | `FOX_ENABLE_KERNELSU_SUPPORT` | One-way `?=` mirror |
| `PB_ENABLE_KERNELSU_NEXT_SUPPORT` | `FOX_ENABLE_KERNELSU_NEXT_SUPPORT` | One-way `?=` mirror |
| `PB_ENABLE_SUKISU_SUPPORT` | `FOX_ENABLE_SUKISU_SUPPORT` | One-way `?=` mirror |
| `PB_MAINTAINER` | `OF_MAINTAINER` | One-way `?=` mirror |
| `PB_ADVANCED_SECURITY` | `OF_ADVANCED_SECURITY` | One-way `?=` mirror |
| `PB_SETTINGS_ROOT_DIRECTORY` | `OF_SETTINGS_ROOT_DIRECTORY` | One-way `?=` mirror |
| `PB_MISCELLANEOUS_ROOT_DIRECTORY` | `OF_MISCELLANEOUS_ROOT_DIRECTORY` | One-way `?=` mirror |
| `PB_USE_DATA_RECOVERY_FOR_SETTINGS` | `OF_USE_DATA_RECOVERY_FOR_SETTINGS` | One-way `?=` mirror |
| `PB_ALLOW_EARLY_SETTINGS_LOAD` | `OF_ALLOW_EARLY_SETTINGS_LOAD` | One-way `?=` mirror |
| `PB_DEFAULT_TIMEZONE` | `OF_DEFAULT_TIMEZONE` | One-way `?=` mirror |
| `PB_USE_LEGACY_TIME_FIXUP` | `OF_USE_LEGACY_TIME_FIXUP` | One-way `?=` mirror |
| `PB_USE_LEGACY_BATTERY_SERVICES` | `OF_USE_LEGACY_BATTERY_SERVICES` | One-way `?=` mirror |
| `PB_USE_SAMSUNG_HAPTICS` | `OF_USE_SAMSUNG_HAPTICS` | One-way `?=` mirror |
| `PB_USE_MEIZU_TOUCH_MAPPING` | `OF_USE_MEIZU_TOUCH_MAPPING` | One-way `?=` mirror |
| `PB_VIBRATION_DEFAULTS` | `OF_VIBRATION_DEFAULTS` | One-way `?=` mirror |
| `PB_NO_BLANK_DT2W` | `FOX_NO_BLANK_DT2W` | One-way `?=` mirror |
| `PB_NO_REBOOT_FASTBOOT` | `OF_NO_REBOOT_FASTBOOT` | One-way `?=` mirror |
| `PB_DISABLE_ORS_AUTO_REBOOT` | `OF_DISABLE_ORS_AUTO_REBOOT` | One-way `?=` mirror |
| `PB_VAB_ORS_WIPE_DATA_IS_FORMAT` | `OF_VAB_ORS_WIPE_DATA_IS_FORMAT` | One-way `?=` mirror |
| `PB_DONT_KEEP_LOG_HISTORY` | `OF_DONT_KEEP_LOG_HISTORY` | One-way `?=` mirror |
| `PB_FLASHLIGHT_ENABLE` | `OF_FLASHLIGHT_ENABLE` | One-way `?=` mirror |
| `PB_FL_PATH1` | `OF_FL_PATH1` | One-way `?=` mirror |
| `PB_FL_PATH2` | `OF_FL_PATH2` | One-way `?=` mirror |
| `PB_CLASSIC_LEDS_FUNCTION` | `OF_CLASSIC_LEDS_FUNCTION` | One-way `?=` mirror |
| `PB_USE_GREEN_LED` | `OF_USE_GREEN_LED` | One-way `?=` mirror |
| `PB_USE_LOCKSCREEN_BUTTON` | `OF_USE_LOCKSCREEN_BUTTON` | One-way `?=` mirror |
| `PB_SCREEN_H` | `OF_SCREEN_H` | One-way `?=` mirror |
| `PB_STATUS_H` | `OF_STATUS_H` | One-way `?=` mirror |
| `PB_HIDE_NOTCH` | `OF_HIDE_NOTCH` | One-way `?=` mirror |
| `PB_STATUS_INDENT_LEFT` | `OF_STATUS_INDENT_LEFT` | One-way `?=` mirror |
| `PB_STATUS_INDENT_RIGHT` | `OF_STATUS_INDENT_RIGHT` | One-way `?=` mirror |
| `PB_CLOCK_POS` | `OF_CLOCK_POS` | One-way `?=` mirror |
| `PB_ALLOW_DISABLE_NAVBAR` | `OF_ALLOW_DISABLE_NAVBAR` | One-way `?=` mirror |
| `PB_OPTIONS_LIST_NUM` | `OF_OPTIONS_LIST_NUM` | One-way `?=` mirror |
| `PB_QUICK_BACKUP_LIST` | `OF_QUICK_BACKUP_LIST` | One-way `?=` mirror |
| `PB_SPLASH_MAX_SIZE` | `OF_SPLASH_MAX_SIZE` | One-way `?=` mirror |
| `PB_NO_SPLASH_CHANGE` | `OF_NO_SPLASH_CHANGE` | One-way `?=` mirror |
| `PB_LANDSCAPE_MODE` | `OF_LANDSCAPE_MODE` | One-way `?=` mirror |
| `PB_DISABLE_EXTRA_ABOUT_PAGE` | `OF_DISABLE_EXTRA_ABOUT_PAGE` | One-way `?=` mirror |
| `PB_SKIP_POST_PROCESS` | `OF_SKIP_ORANGEFOX_PROCESS` | One-way `?=` mirror |
| `PB_TWRP_COMPATIBILITY_MODE` | `OF_TWRP_COMPATIBILITY_MODE` | One-way `?=` mirror |
| `PB_DISABLE_OTA_MENU` | `OF_DISABLE_OTA_MENU` | One-way `?=` mirror |
| `PB_DISABLE_MIUI_SPECIFIC_FEATURES` | `OF_DISABLE_MIUI_SPECIFIC_FEATURES` | One-way `?=` mirror |
| `PB_DISABLE_MIUI_OTA_BY_DEFAULT` | `OF_DISABLE_MIUI_OTA_BY_DEFAULT` | One-way `?=` mirror |
| `PB_NO_MIUI_OTA_VENDOR_BACKUP` | `OF_NO_MIUI_OTA_VENDOR_BACKUP` | One-way `?=` mirror |
| `PB_NO_MIUI_PATCH_WARNING` | `OF_NO_MIUI_PATCH_WARNING` | One-way `?=` mirror |
| `PB_NO_ADDITIONAL_MIUI_PROPS_CHECK` | `OF_NO_ADDITIONAL_MIUI_PROPS_CHECK` | One-way `?=` mirror |
| `PB_SUPPORT_ALL_BLOCK_OTA_UPDATES` | `OF_SUPPORT_ALL_BLOCK_OTA_UPDATES` | One-way `?=` mirror |
| `PB_FIX_OTA_UPDATE_MANUAL_FLASH_ERROR` | `OF_FIX_OTA_UPDATE_MANUAL_FLASH_ERROR` | One-way `?=` mirror |
| `PB_OTA_BACKUP_STOCK_BOOT_IMAGE` | `OF_OTA_BACKUP_STOCK_BOOT_IMAGE` | One-way `?=` mirror |
| `PB_OTA_RES_CHECK_MICROSD` | `OF_OTA_RES_CHECK_MICROSD` | One-way `?=` mirror |
| `PB_INCREMENTAL_OTA_BACKUP_SUPER` | `OF_INCREMENTAL_OTA_BACKUP_SUPER` | One-way `?=` mirror |
