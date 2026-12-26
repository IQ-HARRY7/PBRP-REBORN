# 04 — Build Variable Migration Report

The authoritative executable mapping lives in [`pbrp/vendor_pb/config/pbrp_vars_compat.mk`](../pbrp/vendor_pb/config/pbrp_vars_compat.mk) and [`pbrp/vendor_pb/config/pbrp_soong_config.mk`](../pbrp/vendor_pb/config/pbrp_soong_config.mk).

## Principles

1. **No blind search-and-replace.** Every mapping was checked against `OrangeFox/bootable/Recovery` (`fox_16.0`), `orangefox_defaults.go`, and `vendor/recovery/orangefox_soong_config.mk`.
2. **`PB_*` is the public PBRP namespace.** When a `PB_*` flag is non-empty, it mirrors to the underlying `FOX_*`/`OF_*` variable only if the foundation variable is not already explicitly set (`?=`).
3. **`TW_*` variables are strictly unchanged.** None are renamed or redefined.
4. **Obsolete foundation variables are intentionally excluded** (e.g. `FOX_VERSION`, `FOX_USE_NANO_EDITOR`, `FOX_USE_DMCTL`, `FOX_USE_LZMA_COMPRESSION`, `FOX_USE_LZ4_COMPRESSION`, `FOX_ADVANCED_SECURITY`, `OF_AB_DEVICE`, `OF_VIRTUAL_AB_DEVICE`, `OF_VENDOR_BOOT_RECOVERY`, `OF_PATCH_VBMETA_FLAG`, `OF_TARGET_DEVICES`, `OF_FORCE_USE_RECOVERY_FSTAB`).

## Summary of Mapped Categories

| Category | Example `PB_*` Variables | Foundation Counterparts |
|---|---|---|
| Build identity & versioning | `PB_BUILD_DEVICE`, `PB_BUILD_TYPE`, `PB_DEVICE_MODEL`, `PB_MAINTAINER_PATCH_VERSION`, `PB_VARIANT`, `PB_TARGET_DEVICES`, `PB_CURRENT_DEV_STR`, `PB_BUGGED_AOSP_ARB_WORKAROUND` | `FOX_BUILD_DEVICE`, `FOX_BUILD_TYPE`, `FOX_DEVICE_MODEL`, `FOX_MAINTAINER_PATCH_VERSION`, `FOX_VARIANT`, `FOX_TARGET_DEVICES`, `FOX_CURRENT_DEV_STR`, `FOX_BUGGED_AOSP_ARB_WORKAROUND` |
| Partitioning & boot layout | `PB_AB_DEVICE`, `PB_VIRTUAL_AB_DEVICE`, `PB_VENDOR_BOOT_RECOVERY`, `PB_AB_DEVICE_WITH_RECOVERY_PARTITION`, `PB_RECOVERY_AB_FULL_REFLASH_RAMDISK`, `PB_VANILLA_BUILD`, `PB_DYNAMIC_FULL_SIZE`, `PB_DYNAMIC_SAMSUNG_FIX`, `PB_FORCE_PREBUILT_KERNEL`, `PB_SKIP_PREBUILT_MODULES`, `PB_FORCE_CHECK_RAMDISK_CHECKSUM`, `PB_NO_REFLASH_CURRENT_PBRP` | Corresponding `FOX_*` / `OF_*` flags |
| Compression, flashing & AVB | `PB_PATCH_VBMETA_FLAG`, `PB_PATCH_AVB20`, `PB_SUPPORT_VBMETA_AVB2_PATCHING`, `PB_USE_LZMA_COMPRESSION`, `PB_USE_LZ4_COMPRESSION`, `PB_USE_LZ4_BINARY`, `PB_USE_UPDATED_MAGISKBOOT`, `PB_KEEP_DM_VERITY`, `PB_KEEP_FORCED_ENCRYPTION`, `PB_KEEP_DM_VERITY_FORCED_ENCRYPTION`, `PB_DONT_PATCH_ENCRYPTED_DEVICE`, `PB_NO_TREBLE_COMPATIBILITY_CHECK`, etc. | Corresponding `FOX_*` / `OF_*` flags |
| Encryption, Keymaster & storage | `PB_SKIP_FBE_DECRYPTION`, `PB_SKIP_FBE_DECRYPTION_SDKVERSION`, `PB_FBE_METADATA_MOUNT_IGNORE`, `PB_DEFAULT_KEYMASTER_VERSION`, `PB_NO_KEYMASTER_VER_4X`, `PB_FIX_DECRYPTION_ON_DATA_MEDIA`, `PB_WIPE_METADATA_AFTER_DATAFORMAT`, `PB_FORCE_DATA_FORMAT_F2FS`, `PB_FORCE_DATA_FORMAT_EXT4`, `PB_FORCE_CASEFOLDING`, etc. | Corresponding `OF_*` flags |
| Tools, shell & addons | `PB_BUILD_BASH`, `PB_EXCLUDE_NANO_EDITOR`, `PB_EXCLUDE_ZIP`, `PB_ENABLE_LPTOOLS`, `PB_ENABLE_ALL_PARTITION_TOOLS`, `PB_ENABLE_USB_STORAGE`, `PB_ENABLE_APP_MANAGER`, `PB_ENABLE_FRP_ADDON`, `PB_ENABLE_LAB`, `PB_USE_DMSETUP`, `PB_USE_DMCTL`, `PB_SUPPORT_OZIP_DECRYPTION`, `PB_DELETE_MAGISK_ADDON`, `PB_DELETE_INITD_ADDON`, `PB_ENABLE_KERNELSU_*`, `PB_ENABLE_SUKISU_SUPPORT` | Corresponding `FOX_*` / `OF_*` flags |
| UI layout, settings & hardware | `PB_MAINTAINER`, `PB_ADVANCED_SECURITY`, `PB_SETTINGS_ROOT_DIRECTORY`, `PB_MISCELLANEOUS_ROOT_DIRECTORY`, `PB_USE_DATA_RECOVERY_FOR_SETTINGS`, `PB_ALLOW_EARLY_SETTINGS_LOAD`, `PB_SCREEN_H`, `PB_STATUS_H`, `PB_HIDE_NOTCH`, `PB_CLOCK_POS`, `PB_FLASHLIGHT_ENABLE`, `PB_FL_PATH1`, `PB_FL_PATH2`, `PB_VIBRATION_DEFAULTS`, `PB_LANDSCAPE_MODE`, etc. | Corresponding `OF_*` / `FOX_*` flags |
| OTA / MIUI compatibility | `PB_SKIP_POST_PROCESS`, `PB_TWRP_COMPATIBILITY_MODE`, `PB_DISABLE_OTA_MENU`, `PB_DISABLE_MIUI_*`, `PB_NO_MIUI_*`, `PB_SUPPORT_ALL_BLOCK_OTA_UPDATES`, etc. | Corresponding `OF_*` flags |

## PBRP Convenience Bridges & Bug Fixes

- `PB_TORCH_PATH` → `OF_FL_PATH1` (if unset) and `-DPB_TORCH_PATH`.
- `PB_TORCH_MAX_BRIGHTNESS` → `-DPB_MAX_BRIGHT_VALUE` (fixes `android-14.0` `Android.mk` typo `PB_TORCH_BRIGHTNESS_MAX`).
- `PB_DISABLE_DEFAULT_TREBLE_COMP=true` → `OF_NO_TREBLE_COMPATIBILITY_CHECK=1` (if unset).
- `PB_OFFICIAL=true` → `FOX_BUILD_TYPE=Official` (if unset); `BETA_BUILD=true` → `Beta`; otherwise `Unofficial`.

## Unchanged `TW_*` Variables

All `TW_*` variables (`TW_THEME`, `TW_CUSTOM_THEME`, `TW_INCLUDE_CRYPTO`, `TW_INCLUDE_RESETPROP`, `TW_INCLUDE_LIBRESETPROP`, `TW_EXCLUDE_NANO`, `TW_EXCLUDE_ZIP`, `TW_NO_SCREEN_BLANK`, `TW_NO_HAPTICS`, `TW_MAX_BRIGHTNESS`, `TW_BRIGHTNESS_PATH`, `TW_OVERRIDE_SYSTEM_PROPS`, `TW_LOAD_VENDOR_MODULES`, `TW_USE_LEGACY_BATTERY_SERVICES`, `TW_OZIP_DECRYPT_KEY`, etc.) remain completely untouched in name and semantics.
