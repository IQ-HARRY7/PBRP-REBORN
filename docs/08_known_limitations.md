# 08 — Known Limitations & Validation Matrix

Per strict engineering verification standards, validation levels are never treated as interchangeable.

## Validation Level Matrix (as of 2026-12-26)

| Component | Implemented | Tested (Host / Static) | Built (AOSP 16) | Runtime-Verified | Device-Verified |
|---|:---:|:---:|:---:|:---:|:---:|
| Manifest layer (`manifest/*.xml`) | Yes | Yes (XML, includes, duplicates, device removal) | No | No | No |
| `pbrp/vendor_pb/` (`PB_*` bridge, Soong bridge, version/common/sepolicy) | Yes | Yes (100% flag audit, `bash -n`, no `TW_*` renames) | No | No | No |
| `pbrp/vendor_utils/build/tasks/pbrp.mk` | Yes | Partial (static audit) | No | No | No |
| `pbrp/vendor_utils/updater/update-binary` | Yes | Yes (`bash -n`) | N/A | No | No |
| `pbrp/vendor_utils/keycheck/` | Yes | Yes (host `gcc` compile) | No | No | No |
| `pbrp/vendor_utils/pb_devices.py` | Yes | Yes (offline verify & `print_all`) | N/A | N/A | N/A |
| `pbrp/recovery_layer/pbfun.{hpp,cpp}` | Yes | Yes (`g++ -Werror` + `tests/test_pbfun.cpp`) | No | No | No |
| `pbrp/recovery_layer/gui/theme/*.xml` | Yes | Yes (strict XML 1.0, FoxUiEngine checks, zero OrangeFox strings) | No | No | No |
| Minimal patches (`bootable/recovery`, `build/make`) | Yes | Yes (`git apply --check` against pinned upstream blobs) | No | No | No |
| Full PBRP recovery image (`recovery.img` / `vendor_boot.img` / `init_boot.img`) | N/A | N/A | **No** | **No** | **No** |

## Known Limitations & Open Work

1. **No AOSP 16 image built yet**: The development host is Linux `aarch64` with ~1.7 GiB free RAM; full AOSP 16 compilation requires an `x86_64` host (16–32 GB+ RAM) and a verified Android 16 target device tree.
2. **Remaining `gui/action.cpp` PBRP actions**: Legacy actions (`readfile`, `exten`, `flush_up_console`, `change_root`, `change_terminal`, PBRP-specific `flashlight` slider logic) and `data.cpp` PBRP defaults (`pb_bright_value`, `pb_torch_on`, `/sdcard/PBRP/.pbrps`) still need minimal porting into `fox_16.0/gui/action.cpp` and `fox_16.0/data.cpp` alongside a full A16 build test.
3. **`keycheck/Android.mk` linker flags**: `LOCAL_FORCE_STATIC_EXECUTABLE := true` combined with `LOCAL_LDFLAGS += -Wl,-dynamic-linker,/sbin/linker64` should be validated under Android 16's `lld` during the first full A16 build.
4. **Theme binary assets**: 161 PNGs and 7 TTFs are not duplicated in this repo; `scripts/pbrp_sync.sh` fetches them from pinned PBRP `android-14.0` (`4ea56986534da92b29c73ea1907e10e3c0d5ef50`).
5. **OrangeFox `fox.xml` vs README mismatch**: `fox.xml` still declares `wpa_supplicant_8`, `ttyd`, `libwebsockets`, and `rclone` despite `OrangeFox/sync/README.md` stating they are excluded.
6. **External tool archives isolated**: Third-party `PBRP/tools/*.zip` archives are excluded pending individual license and checksum verification (`fetch_pbrp_tools.sh`).
7. **Target Android version scope**: This baseline targets **Android 16 (`android-16.0.0_r1` / `bp2a`)** only. Android 17+ compatibility is unverified and not claimed.
8. **Cross-device bootability**: The source layer is OEM- and SoC-agnostic, but individual devices still require device trees, kernel modules, `fstab`, AVB/encryption config, and hardware testing.
