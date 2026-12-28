# PBRP REBORN — Status

**Repository**: `https://github.com/IQ-HARRY7/PBRP-REBORN.git`
**Active Fix Branch**: `fix/ui-overlap-console-errors-branding` (branched from `android-16.0` @ `af283e1`)
**Local Build Policy**: **Prohibited** (no `make`, `m`, `mka`, `ninja`, `gcc`, `g++`, `clang` invoked locally).

## Explicit Validation State (Directive Section 15 / Mandate Section 10)

- **Source integration**: PRs #1–#4 merged into `android-16.0` (`af283e1`). PR #5 (`fix/ui-overlap-console-errors-branding`) ready for review with Entry 010 UI/console/branding/APEX fixes synced to `recovery-16.0` and `vendor-utils-16.0`.
- **Manifest integration**: **pass** (root `default.xml` + `twrp-default.xml` + `fox.xml` + `remove-minimal.xml` + `pbrp.xml` checks out `bootable/recovery`, `vendor/pb`, `vendor/utils` as **real directories** from `recovery-16.0`, `vendor-pb-16.0`, `vendor-utils-16.0`; zero symlinks; 415 projects).
- **Build validation**: **pass on real `x86_64` build** (OnePlus `udon`, `recovery-16.0` @ `ef6539b`, Soong bootstrap passed and produced flashable `.img` + `.zip`; rebuild pending after PR #5 to verify `PBRP-4.0-UNOFFICIAL-udon.{img,zip}` + banner).
- **PBRP project-only sync (`7d16bc7`)**: **pass** (`SYNC1_RC=0`, `SYNC2_RC=0`, exact commit `7d16bc7a3d17b2eb5821cdea94615ed284b2632c`, all 3 linkfiles valid inside workspace, `74M`).
- **Full 413-project upstream shallow sync (`fox_16.0` + `7d16bc7`)**: **pass** (`SYNC_RC=0`, `PIN_RC=0`, `32m04s`, `81G`, `413/413` projects checked out and pinned to 40-char SHAs, `0` missing dirs, `0` HEAD mismatches, `13/13` linkfiles valid, `31/31` required deps present, `build/make` patch `git apply --check` OK; see [PBRP_REBORN_SYNC_VALIDATION.md](PBRP_REBORN_SYNC_VALIDATION.md)).
- **Static validation**: **pass** (`scripts/validate_pbrp.py` — static-only, no compilation; includes Entry 010 regression checks).
- **Runtime / device validation**: **booted on OnePlus `udon` (Android 14 ROM / SDK 34, kernel `5.10.209`)** — Entry 010 fixes main-screen text overlap, 21+ missing `en.xml` strings (`0` remaining), `E:Unable to locate page ()`, `twrpApex.cpp` `EOVERFLOW` use-after-close, `bootconfig` serialno fallback, and `OrangeFox` build-end/welcome branding. `/data` metadata decryption failure remains device-tree/ROM-side (`device_oneplus_udon`: missing `qcom_decrypt*.rc` and KeyMint vs `keymaster 4.x`). Re-flash pending after PR #5.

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

1. Merge PR #5 (`fix/ui-overlap-console-errors-branding` → `android-16.0`) and rebuild/reflash on `udon` (`repo sync` pulls updated `recovery-16.0` and `vendor-utils-16.0`) to verify Entry 010 fixes on hardware (main cards, console log cleanliness, `PBRP-4.0-UNOFFICIAL-udon.{img,zip}`, PitchBlack build banner, APEX loop mount).
2. Fix `device_oneplus_udon` decryption integration (missing `/init.recovery.services.qcom_decrypt*.rc` and KeyMint vs `keymaster 4.x`) in the device tree (not generic PBRP recovery).
3. Verify per-font licenses for the 7 TTF files in `bootable/recovery/gui/theme/common/fonts/` and prebuilt `me.twrp.twrpapp.apk` / `7za` notices before redistribution.
4. Add pinned `sha256` + verified license metadata to `vendor/utils/pb_tools.json` before enabling downloads of any legacy `PBRP/tools/*.zip` archives.
