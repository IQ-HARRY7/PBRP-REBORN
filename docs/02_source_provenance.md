# 02 — Source Provenance Report

All upstream repositories, branches, and baseline commit SHAs were verified directly via `git ls-remote` and repository inspection on **2026-12-26**.

## Destination Repository

- **GitHub**: `https://github.com/IQ-HARRY7/PBRP-REBORN.git`

## Source A — OrangeFox Recovery Foundation (`fox_16.0`)

| Repository | Branch | Verified Commit SHA | Role |
|---|---|---|---|
| `https://gitlab.com/OrangeFox/Manifest.git` | `fox_16.0` | `57c0eb5f6bba9474940d4009cb54388af89ad716` | Base Android 16 (`android-16.0.0_r1`) manifest |
| `https://gitlab.com/OrangeFox/sync.git` | `master` | `d13bd8f021bb3c5223fc354e9e623dd01619f380` | Upstream sync script reference |
| `https://gitlab.com/OrangeFox/bootable/Recovery.git` | `fox_16.0` | `39d5a53cea572de18dbbfe0de0e19081287e4d20` | Recovery engine, FoxUiEngine (`libfoxui`), `fox_fifo` |
| `https://gitlab.com/OrangeFox/vendor/recovery.git` | `main` | `1998cfcaca9bb247ea20d587e565676faa281de9` | `OrangeFox_A16.sh`, `orangefox_soong_config.mk`, API 36 prebuilts |
| `https://gitlab.com/OrangeFox/vendor/twrp.git` | `fox_16.0` | `3e0b71f4d1f624f7ea462507a1b974d80cc65627` | TWRP build config (`aosp_target_release=bp2a`) |
| `https://gitlab.com/OrangeFox/build/make.git` | `fox_16.0` | `2709bd0baf0b2ae2299b5f5654bf5e1b46a26370` | AOSP 16 make hooks (`core/config.mk`, `envsetup.sh`) |
| `https://gitlab.com/OrangeFox/build/soong.git` | `fox_16.0` | `6dc77879464584ef3f178cae622134ed0bf19e1e` | AOSP 16 Soong fork |
| `https://gitlab.com/OrangeFox/bionic.git` | `fox_16.0` | `33fcbd9974be3b3b2899a484f8c0cb8dfa2d5e82` | Bionic libc fork |
| `https://gitlab.com/OrangeFox/cts.git` | `fox_16.0` | `3351fa64bba952382e6727cda63501ed247fe6c0` | CTS fork |
| `https://gitlab.com/OrangeFox/system/core.git` | `fox_16.0` | `566bd81496cb8e99b2739d32397254153c43edd1` | System core fork |
| `https://gitlab.com/OrangeFox/system/extras.git` | `fox_16.0` | `3a9f3a49acd8469faa7999800f4cfc0b2ed75ffa` | System extras fork |
| `https://gitlab.com/OrangeFox/system/libhidl.git` | `fox_16.0` | `9bb79519173ff86773dfd144172bcd789fc88e01` | HIDL fork |
| `https://gitlab.com/OrangeFox/system/security.git` | `fox_16.0` | `d614e274b585a67e80d3d3fbc3a6e9f695998f78` | Security fork |
| `https://gitlab.com/OrangeFox/system/sepolicy.git` | `fox_16.0` | `9641d92817ae79b2d4cd02dfe5c24de7de2014b4` | SEPolicy fork |
| `https://gitlab.com/OrangeFox/system/update_engine.git` | `fox_16.0` | `96483a4dc3279defe8d2e07abe093de30ec3b04a` | Update engine fork |
| `https://gitlab.com/OrangeFox/system/vold.git` | `fox_16.0` | `2e185f26261ad02e08fa4694a8954518c4b3d863` | Vold fork |
| `https://gitlab.com/OrangeFox/hardware/interfaces.git` | `fox_16.0` | `bdefb2a8bce20dc15882d4ab668fb628c427e26b` | Hardware interfaces fork |
| `https://gitlab.com/OrangeFox/frameworks/hardware/interfaces.git` | `fox_16.0` | `51d97a046f77b7dc3531cc6bb99407539d4e29b6` | Framework hardware interfaces fork |
| `https://gitlab.com/OrangeFox/external/foxcli.git` | `fox_16.0` | `c3588d29083842919728452384b54b4190206998` | Rust `fox` CLI required by recovery |
| `https://gitlab.com/OrangeFox/external/libvterm.git` | `fox_16.0` | `3bb6aa785afa0d0fce6cc71dc9a10b4557dd64e7` | Terminal engine required by `orangefox.mk` |
| `https://gitlab.com/OrangeFox/external/se_omapi.git` | `fox_16.0` | `34ba4880a85c935cf311eaf03180a2069408856e` | Fake OMAPI for recovery |
| `https://gitlab.com/OrangeFox/device/qcom-twrp-common.git` | `fox_16.0` | `fec70ce58877c511d87ea65034deadbc65e02bc4` | Optional Qualcomm decrypt common tree |

> **Discrepancy noted**: `OrangeFox/sync/README.md` states `fox_16.0` excludes WLAN/web/NAS dependencies, whereas `OrangeFox/Manifest` `fox.xml` (`57c0eb5f...`) still declares `external/wpa_supplicant_8`, `external/ttyd`, `external/libwebsockets`, and `external/rclone`. The manifest XML is treated as authoritative.

## Source B — PitchBlack Recovery Project (`android-14.0` Reference)

| Repository | Branch | Verified Commit SHA | Role |
|---|---|---|---|
| `https://github.com/PitchBlackRecoveryProject/manifest_pb.git` | `android-14.0` | `64fd80912e957bf3fb8cc373f4d1b63684b499bc` | Legacy PBRP A14 manifest (`android-14.0.0_r17`) |
| `https://github.com/PitchBlackRecoveryProject/android_bootable_recovery.git` | `android-14.0` | `4ea56986534da92b29c73ea1907e10e3c0d5ef50` | "The heart of PBRP" (`pbfun.cpp`, `variables.h`, `gui/theme/`, `gui/action.cpp`) |
| `https://github.com/PitchBlackRecoveryProject/vendor_pb.git` | `pb-14.0` | `2124e85c72c4d4ff9ef18a7303950d0480257e34` | PBRP build configuration & SEPolicy |
| `https://github.com/PitchBlackRecoveryProject/vendor_utils.git` | `pb` | `7876c9ba174dffd5acb7079da666998a423cee52` | `mka pbrp`, `updater/`, `keycheck/`, `pb_devices.py`, `pb_tools.json` |
