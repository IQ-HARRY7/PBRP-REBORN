# PBRP REBORN — License & Attribution Audit

This document audits licensing, copyright ownership, and third-party components across the integrated **PBRP REBORN** repository. Source integration alone does not establish legal compliance; all notices below are maintained explicitly.

## Component Audit

| Path / Component | Origin & Baseline | License | Attribution Retained | Status |
|---|---|---|---|---|
| Repository root combined work | PBRP REBORN (`android-16.0`) | **GPL-3.0** | `LICENSE`, `NOTICE` | Compliant |
| `bootable/recovery/` (foundation core, `fox_fifo/`, `gui/`, `orangefox.*`) | `OrangeFox/bootable/Recovery` (`fox_16.0` @ `39d5a53c...`) + AOSP/TWRP | **GPL-3.0-or-later** (OrangeFox extensions) / **Apache-2.0** (AOSP/TWRP base) | `bootable/recovery/NOTICE`, `NOTICE.orangefox`, all original file headers retained verbatim | Compliant |
| `bootable/recovery/pbfun.{hpp,cpp}`, `pb_compat.hpp`, `pbrp_branding.mk` | `PitchBlackRecoveryProject/android_bootable_recovery` (`android-14.0` @ `4ea56986...`) + PBRP REBORN | **Apache-2.0** (`pbfun`, `pb_compat`), **GPL-3.0-or-later** (`pbrp_branding.mk`) | `bootable/recovery/NOTICE.pbrp`, Apache-2.0 / GPL-3.0 headers | Compliant |
| `bootable/recovery/gui/theme/` (161 PNGs, 27 XMLs) | `PitchBlackRecoveryProject/android_bootable_recovery` (`android-14.0` @ `4ea56986...`) | Original PBRP / TeamWin notices (Apache-2.0 repo license) | Original copyright strings preserved as XML comments; `@AlexBesida` & `Reza Adi` splash credits intact | Compliant |
| `bootable/recovery/gui/theme/common/fonts/` (7 TTFs) | `PitchBlackRecoveryProject/android_bootable_recovery` (`android-14.0` @ `4ea56986...`) | **SIL OFL 1.1** (see `OFL.txt`) — **Note below** | `OFL.txt` retained | **Open item** (verify individual licenses of `DroidSansFallback.ttf`, `DroidSansMono.ttf`, `NotoSansCJKjp-Regular.ttf`, `RoboNoto-Medium.ttf`, `Roboto_Medium.ttf`, `Roboto_Regular.ttf`, `pb.ttf` — inherited verbatim from PBRP `android-14.0`) |
| `vendor/pb/` | `PitchBlackRecoveryProject/vendor_pb` (`pb-14.0` @ `2124e85c...`) + PBRP REBORN | **GPL-3.0** (`Android.mk` Apache-2.0) | `vendor/pb/LICENSE`, original headers | Compliant |
| `vendor/utils/` | `PitchBlackRecoveryProject/vendor_utils` (`pb` @ `7876c9ba...`) + PBRP REBORN | **GPL-3.0** (`Android.mk`, `update-binary` Apache-2.0) | `vendor/utils/LICENSE`, PBRP/osm0sis/Dees_Troy/topjohnwu headers | Compliant |
| `vendor/utils/keycheck/` | `vendor_utils/keycheck` (AOSP / CyanogenMod) | **BSD / Apache-2.0** | `MODULE_LICENSE_BSD`, `NOTICE`, C/H headers | Compliant |
| `manifest/` | `OrangeFox/Manifest` (`fox_16.0` @ `57c0eb5f...`) + `pbrp.xml` | Upstream OrangeFox attribution preserved | XML comments + `NOTICE` | Compliant |
| `patches/build_make/0001-pbrp-build-hooks.patch` | Patch against `OrangeFox/build/make` (`2709bd0b...`) | **Apache-2.0** (matching AOSP `build/make`) | Patch targets unchanged upstream headers | Compliant |

## Isolated / Excluded Third-Party Archives

The legacy `vendor_utils/PBRP/tools/*.zip` binary archives (`alloverlays.zip`, `appdel.zip`, `enablehal3.zip`, `fpscan.zip`, `magisk.zip`, `magiskmanagerrecovery.zip`, `magiskmanagerrecoverycli.zip`, `mtp.zip`, `noverity.zip`, `overlays.zip`, `rmpass.zip`, `unrootmagisk.zip`) are **intentionally excluded** from Git until each archive's source provenance, checksum, and redistribution license are verified. They are cataloged in `vendor/utils/pb_tools.json` and `vendor/utils/scripts/fetch_pbrp_tools.sh`.

Also excluded from `vendor/utils/updater/`: the 1.1 MB prebuilt `updater/awk` binary (source/license notice was not bundled with it in upstream `vendor_utils`).
