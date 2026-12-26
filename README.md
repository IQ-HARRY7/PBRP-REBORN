# PBRP REBORN — Android 16+

PitchBlack Recovery Project (PBRP) modernized for **Android 16+** on top of the verified **OrangeFox Recovery `fox_16.0`** recovery foundation, while preserving PBRP's identity, `PB_*` build configuration namespace, vendor utilities, Heart of PBRP (`pbfun`), TWRP `TW_*` compatibility, and full open-source attribution.

> **Status**: Source integration layer, manifest, build configuration, `PB_*` compatibility bridge, vendor utilities, modernized `pbfun`, PBRP theme XML layer, minimal upstream patchset, validation suite, and documentation are implemented and verified statically/on-host. Full AOSP 16.0 image compilation requires an `x86_64` Linux host (or CI runner) and a target device tree. See [docs/08_known_limitations.md](docs/08_known_limitations.md) for the exact validation matrix.

## Architecture Overview

- **Foundation**: OrangeFox `fox_16.0` (`android-16.0.0_r1` AOSP base) — provides modern Android 16 recovery infrastructure, dynamic partitions, `fastbootd`, AVB/FBE/Keymint v36 support, `libfoxui` (FoxUiEngine), and `build/make` + `build/soong` compatibility.
- **PBRP Layer (`pbrp/`)**:
  - `pbrp/vendor_pb/` — `BoardConfigPb.mk`, `BoardConfigSoong.mk` (`pbVarsPlugin`), `pbrp_vars_compat.mk` (`PB_*` → `FOX_*`/`OF_*` bridge), `pbrp_soong_config.mk`, `common.mk`, `packages.mk`, `version.mk`, and `sepolicy/`.
  - `pbrp/vendor_utils/` — Modernized `mka pbrp` packager (`recovery.img`, `vendor_boot.img`, `init_boot.img`, `ramdisk-recovery.cpio`), `keycheck`, modernized `updater/update-binary`, offline-safe `pb_devices.py`, and isolated `fetch_pbrp_tools.sh`.
  - `pbrp/recovery_layer/` — `pbrp_branding.mk`, `pb_compat.hpp`, modernized `pbfun.{hpp,cpp}` (Heart of PBRP), and PBRP `gui/theme/` XMLs adapted to FoxUiEngine (`<xml name="/twres/...">` + valid XML 1.0).
  - `pbrp/patches/` — Minimal, scoped patches against pinned OrangeFox `fox_16.0` commits for `bootable/recovery` and `build/make`.
- **Manifest (`manifest/`)**: Universal Android 16 `repo` manifest derived from `OrangeFox/Manifest` (`fox_16.0`) with `manifest/pbrp.xml` removing hardcoded Xiaomi `mondrian`/`sm84xx-common` reference device trees from default sync.
- **Tooling & Verification (`scripts/`, `tests/`)**:
  - `scripts/pbrp_sync.sh` — Reproducible sync/overlay/patch setup script.
  - `scripts/validate_pbrp.py` — Automated checks for XML, manifests, `PB_*`/`FOX_*`/`OF_*`/`TW_*` parity, shell syntax, licenses, and host C/C++ compile & unit tests.
  - `tests/test_pbfun.cpp` — Unit tests for `PBFunc::patchAVB`.

## Quick Start

### 1. Validate this integration repository (works on ARM64 & x86_64)

```bash
python3 scripts/validate_pbrp.py
```

### 2. Sync & assemble a full Android 16 PBRP tree (x86_64 Linux build host)

```bash
./scripts/pbrp_sync.sh --path ~/pbrp-16
```

### 3. Build for a target device (once its Android 16 device tree is added)

```bash
cd ~/pbrp-16
export PB_BUILD_DEVICE=<device>
source build/envsetup.sh
lunch twrp_<device>-bp2a-eng   # or pb_<device>-bp2a-eng once product makefile inherits vendor/pb/config/common.mk
mka pbrp
```

Full details are in [docs/07_build_guide.md](docs/07_build_guide.md).

## Documentation

1. [Architecture](docs/01_architecture.md)
2. [Source Provenance](docs/02_source_provenance.md)
3. [PBRP Feature Migration](docs/03_feature_migration.md)
4. [Build Variable Migration](docs/04_build_variables.md)
5. [Vendor Utilities & Heart of PBRP](docs/05_vendor_utils_and_heart.md)
6. [Licensing & Attribution](docs/06_licensing_and_attribution.md)
7. [Build Guide](docs/07_build_guide.md)
8. [Known Limitations & Verification Matrix](docs/08_known_limitations.md)

## Licensing

See [LICENSE](LICENSE) (GPL-3.0) and [NOTICE](NOTICE). All upstream AOSP, TWRP, OrangeFox, PBRP, CyanogenMod, and SIL OFL copyright notices are preserved.
