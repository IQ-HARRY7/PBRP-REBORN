# PBRP REBORN — Status

**Repository**: `https://github.com/IQ-HARRY7/PBRP-REBORN.git`
**Repair Branch**: `fix/manifest-native-source-integration` (branched from `android-16.0` @ `0684c59295cbc7fff0cac7dc6c79d247ed23fff2`)
**Local Build Policy**: **Prohibited** (no `make`, `m`, `mka`, `ninja`, `gcc`, `g++`, `clang` invoked locally).

## Explicit Validation State (Directive Section 15 / Mandate Section 10)

- **Source integration**: ready for PR review on `fix/manifest-native-source-integration` (`android-16.0` @ `0684c59` kept intact; not merged yet; some optional prebuilt tool archives and font licenses remain explicitly unresolved/isolated).
- **Manifest integration**: **pass** (root `default.xml` + `twrp-default.xml` + `fox.xml` + `remove-minimal.xml` + `pbrp.xml` checks out `bootable/recovery`, `vendor/pb`, `vendor/utils` as **real directories** from `recovery-16.0`, `vendor-pb-16.0`, `vendor-utils-16.0` — zero symlinks / zero `pbrp-reborn/` wrapper dir; 415 projects).
- **Build validation**: **failed on previous symlink layout, fix awaiting re-test** (`udon` on `x86_64` passed `breakfast udon userdebug`, then failed Soong bootstrap at `//pbrp-reborn/bootable/recovery/tools/image_generator` vs `//external/icu/icu4j:icu4j` visibility; symlink layout replaced by real-directory subtree branches on `fix/soong-real-dirs-no-symlink`).
- **PBRP project-only sync (`7d16bc7`)**: **pass** (`SYNC1_RC=0`, `SYNC2_RC=0`, exact commit `7d16bc7a3d17b2eb5821cdea94615ed284b2632c`, all 3 linkfiles valid inside workspace, `74M`).
- **Full 413-project upstream shallow sync (`fox_16.0` + `7d16bc7`)**: **pass** (`SYNC_RC=0`, `PIN_RC=0`, `32m04s`, `81G`, `413/413` projects checked out and pinned to 40-char SHAs, `0` missing dirs, `0` HEAD mismatches, `13/13` linkfiles valid, `31/31` required deps present, `build/make` patch `git apply --check` OK; see [PBRP_REBORN_SYNC_VALIDATION.md](PBRP_REBORN_SYNC_VALIDATION.md)).
- **Static validation**: **pass** (`scripts/validate_pbrp.py` with live `OrangeFox/build/make` — static-only, no compilation).
- **Runtime validation**: **not performed**.
- **Device validation**: **not performed**.

## All 10 Required Deliverables

1. [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md) — Append-only chronological record
2. [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md) — This file
3. [PBRP_REBORN_ARCHITECTURE.md](PBRP_REBORN_ARCHITECTURE.md) — Native `repo` architecture & layer boundaries
4. [PBRP_REBORN_SOURCE_SETUP.md](PBRP_REBORN_SOURCE_SETUP.md) — Clean `repo init` / `repo sync` & `x86_64` build setup guide
5. [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) — Truthful per-component license status
6. [PBRP_REBORN_SOURCE_RECONCILIATION.md](PBRP_REBORN_SOURCE_RECONCILIATION.md) — Every PBRP 14.0 recovery file (2,011) + REBORN-only files + Entry 005 addendum
7. [PBRP_REBORN_DEPENDENCY_MATRIX.md](PBRP_REBORN_DEPENDENCY_MATRIX.md) — All 30 `pbrp-default.xml` projects + `fox_16.0` deps + 413-repo live verification
8. [PBRP_REBORN_UI_FEATURE_MATRIX.md](PBRP_REBORN_UI_FEATURE_MATRIX.md) — All 99 theme pages, 66 actions, and end-to-end runtime feature trace
9. [PBRP_REBORN_BUILD_GRAPH_AUDIT.md](PBRP_REBORN_BUILD_GRAPH_AUDIT.md) — Proven inclusion chains, 6-column target table, functional vendor reconciliation, synced-workspace package scan
10. [PBRP_REBORN_SYNC_VALIDATION.md](PBRP_REBORN_SYNC_VALIDATION.md) — Baseline (`0684c59`), corrective (`7d16bc7`), and full 413-project shallow sync evidence

## Open Items / Unresolved Blockers

1. Merge the root `default.xml` manifest update (`fix/manifest-native-source-integration` → `android-16.0`) so `repo init -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0 && repo sync` works directly on `android-16.0`. (Previous PR #1 and PR #2 are merged.)
2. Run a full Android 16 build on an `x86_64` host with a real Android 16 device tree (`breakfast <codename> userdebug && mka pbrp`, verifying `libfoxui` PBRP theme loading, `keycheck` static link under A16 `lld`, and `orscmd`).
3. Verify per-font licenses for the 7 TTF files in `bootable/recovery/gui/theme/common/fonts/` and prebuilt `me.twrp.twrpapp.apk` / `7za` notices before redistribution.
4. Add pinned `sha256` + verified license metadata to `vendor/utils/pb_tools.json` before enabling downloads of any legacy `PBRP/tools/*.zip` archives.
