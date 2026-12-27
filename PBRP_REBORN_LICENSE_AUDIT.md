# PBRP REBORN — License & Attribution Audit

Each component in this repository retains its **own original license and copyright ownership**. The root `LICENSE` file (GPL-3.0, inherited from `vendor_pb`/`vendor_utils`) does **not** flatten or relicense individual Apache-2.0, BSD, or third-party files.

## Component-by-Component Status

| Component / Path | Origin & Baseline Commit | Applicable License | Preserved Notices | Audit Status |
|---|---|---|---|---|
| `bootable/recovery/` (AOSP/TWRP base files) | `OrangeFox/bootable/Recovery` (`39d5a53c...`) / TWRP / AOSP | **Apache-2.0** (per-file headers) | `bootable/recovery/NOTICE`, original headers | **Verified (notices retained)** |
| `bootable/recovery/` (OrangeFox extensions: `fox_fifo/`, `orangefox.*`, `gui/` FoxUiEngine additions) | `OrangeFox/bootable/Recovery` (`39d5a53c...`) | **GPL-3.0-or-later** (per-file headers) | `bootable/recovery/NOTICE.orangefox`, original headers | **Verified (notices retained)** |
| `bootable/recovery/pbfun.{hpp,cpp}`, `pb_compat.hpp`, `pbrp_branding.mk` | `PitchBlackRecoveryProject/android_bootable_recovery` (`4ea56986...`) + PBRP REBORN | **Apache-2.0** (`pbfun`, `pb_compat`); **GPL-3.0-or-later** (`pbrp_branding.mk`) | `bootable/recovery/NOTICE.pbrp`, per-file headers | **Verified (notices retained)** |
| `bootable/recovery/gui/theme/**/*.xml` & `portrait_hdpi/images/*.png` (161 PNGs, 27 XMLs) | `PitchBlackRecoveryProject/android_bootable_recovery` (`4ea56986...`) | Repo-level **Apache-2.0**; individual artist credits preserved (`@AlexBesida`, `Reza Adi`, `TeamWin`) | Copyright notices preserved as XML comments | **Partial — individual PNG artwork provenance inherited from PBRP 14.0 without separate artist license files** |
| `bootable/recovery/gui/theme/common/fonts/*.ttf` (7 TTFs) | `PitchBlackRecoveryProject/android_bootable_recovery` (`4ea56986...`) | `OFL.txt` covers **SIL OFL 1.1** ("Junge", Cyreal); individual terms for `DroidSansFallback.ttf`, `DroidSansMono.ttf`, `NotoSansCJKjp-Regular.ttf`, `RoboNoto-Medium.ttf`, `Roboto_Medium.ttf`, `Roboto_Regular.ttf`, `pb.ttf` are not separately bundled | `OFL.txt` retained | **UNRESOLVED — per-font license verification required before redistribution** |
| `bootable/recovery/prebuilt/me.twrp.twrpapp.apk` & `7za` | `OrangeFox/bootable/Recovery` (`39d5a53c...`) | Upstream prebuilts (verify TWRP app APK / 7-Zip LGPL/BSD notices separately if redistributing standalone) | Inherited from `fox_16.0` | **UNRESOLVED — prebuilt binary source/notice audit pending** |
| `vendor/pb/` | `PitchBlackRecoveryProject/vendor_pb` (`2124e85c...`) + PBRP REBORN | **GPL-3.0** (`Android.mk` Apache-2.0) | `vendor/pb/LICENSE`, per-file headers | **Verified (notices retained)** |
| `vendor/utils/` (source/scripts) | `PitchBlackRecoveryProject/vendor_utils` (`7876c9ba...`) + PBRP REBORN | **GPL-3.0** (`Android.mk`, `update-binary` Apache-2.0) | `vendor/utils/LICENSE`, PBRP/osm0sis/Dees_Troy/topjohnwu headers | **Verified (notices retained)** |
| `vendor/utils/keycheck/` | `vendor_utils/keycheck` (AOSP / CyanogenMod) | **BSD / Apache-2.0** | `MODULE_LICENSE_BSD`, `NOTICE`, C/H headers | **Verified (notices retained)** |
| Root `*.xml` (`default.xml`, `twrp-default.xml`, `fox.xml`, `remove-minimal.xml`, `pbrp.xml`) & `patches/build_make/0001-pbrp-build-hooks.patch` | OrangeFox `fox_16.0` + PBRP REBORN | **Apache-2.0** (matching target build/make) / upstream OrangeFox manifest attribution | XML comments + `NOTICE` | **Verified** |

## Excluded / Isolated Items (Not Redistributed in Git)

- `vendor_utils/PBRP/tools/*.zip` (12 archives: `alloverlays.zip`, `appdel.zip`, `enablehal3.zip`, `fpscan.zip`, `magisk.zip`, `magiskmanagerrecovery.zip`, `magiskmanagerrecoverycli.zip`, `mtp.zip`, `noverity.zip`, `overlays.zip`, `rmpass.zip`, `unrootmagisk.zip`) — **UNRESOLVED / ISOLATED** (excluded from Git; `scripts/tools_updater.py` enforces pinned SHA-256 and resolved license before any download).
- `vendor_utils/updater/awk` (1.1 MB prebuilt binary) — **EXCLUDED** (not used by `updater/update-binary`; copy line also removed from `vendor/utils/build/tasks/pbrp.mk`; source/license unbundled upstream).
- `vendor_pb/build/tools/{Darwin,Linux}/vdexExtractor` and `smali/{baksmali,smali}.jar` — **EXCLUDED** (unneeded for recovery builds; licensing/source not audited here).
- `vendor/utils/pb_devices.json` — intentionally initialized to `{}` (no upstream maintainer personal roster redistributed; `PB_OFFICIAL=true` fails closed offline unless device is added).

## Copyright & AI-Assisted Development Notice

- Upstream copyright ownership remains solely with the respective projects (AOSP, TeamWin/TWRP, OrangeFox Recovery Project, PitchBlack Recovery Project, CyanogenMod, and third-party authors/font creators). Copyright (C) 2026 PBRP REBORN Contributors applies only to newly authored integration code, scripts, manifests, and documentation where permitted by the applicable license.
- **AI-assisted development**: Portions of this integration (source reconciliation, C++ ports, build-graph/XML auditing, static validation tooling, and Markdown documentation) were prepared with AI assistance under maintainer direction. Human review, `x86_64` compilation, runtime/device validation, and resolution of all `UNRESOLVED` license items above are required prior to redistribution or release.
