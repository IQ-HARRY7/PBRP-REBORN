# 06 — Licensing and Attribution Audit

## License Inventory

| Component | License | Preserved Files / Headers | Status |
|---|---|---|---|
| Combined PBRP REBORN repository | **GPL-3.0** | `LICENSE`, `NOTICE` | Compliant |
| `OrangeFox/bootable/Recovery` (`fox_16.0`) | **GPL-3.0-or-later** (Fox extensions) / **Apache-2.0** (AOSP/TWRP base) | `pbrp/recovery_layer/NOTICE.orangefox`, per-file headers untouched | Compliant |
| `OrangeFox/Manifest`, `build/make`, `vendor/twrp`, `vendor/recovery` | **GPL-3.0** / **Apache-2.0** | Unmodified headers; upstream attribution in `NOTICE` and `manifest/pbrp.xml` | Compliant |
| `PitchBlackRecoveryProject/android_bootable_recovery` (`android-14.0`) | **Apache-2.0** | `pbrp/recovery_layer/NOTICE.pbrp`, Apache-2.0 headers on `pbfun.{hpp,cpp}`, `pb_compat.hpp` | Compliant |
| `PitchBlackRecoveryProject/vendor_pb` (`pb-14.0`) | **GPL-3.0** | `pbrp/vendor_pb/LICENSE`, `Android.mk` Apache-2.0 header | Compliant |
| `PitchBlackRecoveryProject/vendor_utils` (`pb`) | **GPL-3.0** | `pbrp/vendor_utils/LICENSE`, `Android.mk` Apache-2.0 header | Compliant |
| `pbrp/vendor_utils/updater/update-binary` | **Apache-2.0** | PBRP, osm0sis, Dees_Troy, topjohnwu copyright headers preserved | Compliant |
| `pbrp/vendor_utils/keycheck/` | **BSD / Apache-2.0** | `MODULE_LICENSE_BSD`, `NOTICE`, AOSP & CyanogenMod headers in `keycheck.{c,h}` | Compliant |
| `pbrp/recovery_layer/gui/theme/common/fonts/` | **SIL OFL 1.1** | `OFL.txt` ("Junge", Cyreal) | Compliant |
| `pbrp/recovery_layer/gui/theme/**/*.xml` | Original PBRP / TeamWin notices | Leading `<description>Copyright 2018-2020 PitchBlackRecoveryProject</description>` preserved as XML comments | Compliant |

## Isolated / Unredistributed Assets

The legacy `vendor_utils/PBRP/tools/*.zip` archives (`alloverlays.zip`, `appdel.zip`, `enablehal3.zip`, `fpscan.zip`, `magisk.zip`, `magiskmanagerrecovery.zip`, `magiskmanagerrecoverycli.zip`, `mtp.zip`, `noverity.zip`, `overlays.zip`, `rmpass.zip`, `unrootmagisk.zip`) are **not** committed to this repository because individual archive origins, binary provenance, and license notices require separate verification (e.g., `Magisk Manager Recovery Tool` license status is unverified here).

Use `pbrp/vendor_utils/scripts/fetch_pbrp_tools.sh` to review `pb_tools.json` and retrieve verified upstream archives directly.

## Compatibility Notes

- Apache-2.0 and GPL-3.0 are compatible under FSF terms (combined work distributed under GPL-3.0 while retaining Apache-2.0 notices and disclaimers).
- BSD-3-Clause / BSD-2-Clause (`keycheck`) and SIL OFL 1.1 (fonts, unmodified) are compatible for redistribution with notices preserved.
