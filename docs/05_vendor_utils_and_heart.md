# 05 — Vendor Utilities and Heart of PBRP Report

## 1. Heart of PBRP (`android_bootable_recovery` → `pbrp/recovery_layer/`)

- Upstream description: `"The heart :heart: of PBRP"` (`PitchBlackRecoveryProject/android_bootable_recovery`).
- Core standalone utility inspected & ported: **`pbfun.cpp`** (`PBFunc::patchAVB`).
  - Purpose: scans a file or block device and replaces AVB footer magic bytes `"AVBf"` with `"AVBe"` to disable AVB footer verification when explicitly requested.
  - Execution context: recovery runtime (when invoked by recovery actions).
  - Defects fixed during Android 16 modernization:
    1. Legacy `str2hex()`/`hex2byte()` conversion loop replaced with exact `constexpr` byte arrays.
    2. `mmap` failure check fixed (`MAP_FAILED` instead of `nullptr`).
    3. Added `fd < 0`, `fstat()`, `ioctl(BLKGETSIZE64)`, and `filesize < 4` bounds checks (preventing unsigned underflow).
    4. Removed `exit(1)` inside library helper so callers receive `-1`.
    5. Eliminated mismatched `new[]` / `delete` allocations.
  - Validation: compiled with `g++ -std=c++17 -Wall -Wextra -Werror -O2` and verified by `tests/test_pbfun.cpp` (buffer + file + error paths).
- Runtime constants: `pbrp/recovery_layer/pb_compat.hpp` preserves all `PB_*` DataManager keys and `/sdcard/PBRP` / `/sdcard/PB` paths alongside OrangeFox's `variables.h` without breaking foundation internals.
- Build-time branding: `pbrp/recovery_layer/pbrp_branding.mk` injects `PB_MAIN_VERSION`, `PB_MAIN_BUILD`, `PB_DEVICE_MODEL`, `PB_BUILD_DATE`, `MTAINER`, `PB_FORCE_DD_FLASH`, `PB_DISABLE_DEFAULT_TREBLE_COMP`, `PB_MAX_BRIGHT_VALUE`, and `PB_TORCH_PATH`.

## 2. `vendor_pb` (`pbrp/vendor_pb/`)

- Build-time layer providing `BoardConfigPb.mk`, `BoardConfigSoong.mk` (`pbVarsPlugin`), `pbrp_vars_compat.mk`, `pbrp_soong_config.mk`, `common.mk`, `packages.mk`, `version.mk`, `sepolicy/public/twrp.te`, and `vendorsetup.sh`.
- `vendor_pb/vendorsetup.sh` intentionally drops the legacy `android-14.0` CTS file mutation hack (it modified shared `cts/` files unconditionally).

## 3. `vendor_utils` (`pbrp/vendor_utils/`)

| Component | Execution Phase | Purpose | Changes for Android 16 |
|---|---|---|---|
| `build/tasks/pbrp.mk` | Build time (`mka pbrp`) | Packages flashable `PBRP-<device>-<ver>-<date>-<type>.zip` | Added `init_boot.img` support alongside `vendor_boot.img`, `ramdisk-recovery.cpio`, and `recovery.img`; `magiskboot` lookup checks `vendor/recovery/prebuilt/arm64/` first; offline-safe official check; removed `rsync` hard dependency |
| `updater/update-binary` | Flash time (recovery) | Installs recovery payload to target partition(s) and unpacks `PBRP/tools` | Added `IS_INIT_BOOT=true` handling via shared `repack_ramdisk_partition()` helper; quoted paths; checks `/sbin/keycheck` and `/system/bin/keycheck` |
| `keycheck/` | Recovery / installer runtime | Reads `/dev/input` via `poll`+`inotify` for Volume Up (`42`) / Volume Down (`41`) | Preserved verbatim (BSD/Apache-2.0); note: verify `LOCAL_FORCE_STATIC_EXECUTABLE` + `-Wl,-dynamic-linker,/sbin/linker64` under Android 16 `lld` during first full A16 build |
| `pb_devices.py` / `pb_devices.json` | Build time | Official device & maintainer verification | Offline-safe; no unconditional `curl` during `envsetup.sh` |
| `pb_tools.json` / `scripts/fetch_pbrp_tools.sh` | Optional pre-build | Lists external third-party tool archives (`magisk.zip`, `unrootmagisk.zip`, `magiskmanagerrecovery.zip`) | Binary `.zip` archives isolated from git pending per-archive license/checksum verification |
