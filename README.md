# PBRP REBORN — Android 16+

Manifest-native **PitchBlack Recovery Project (PBRP)** source integration targeting **Android 16+** on top of the verified **OrangeFox Recovery `fox_16.0`** foundation (`android-16.0.0_r1`).

`IQ-HARRY7/PBRP-REBORN` is registered as a **first-class Android `repo` project** (`pbrp-reborn`) via [`manifest/pbrp.xml`](manifest/pbrp.xml), exposing `bootable/recovery`, `vendor/pb`, and `vendor/utils` via standard `repo` directory `<linkfile>` entries — with zero post-sync manual copy/overwrite overlays.

> **Validation state**: Manifest integration, isolated project-only `repo sync`, full 413-project shallow upstream `repo sync` (`--depth=1`, `81G`), and static validation (`82/82`) **passed** on `fix/manifest-native-source-integration` (pending PR merge into `android-16.0`). **Build, runtime, and device validation have NOT been performed** (local compilation is prohibited on the ARM64 bring-up host). See [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md).

## Quick Start

```bash
git clone -b android-16.0 https://github.com/IQ-HARRY7/PBRP-REBORN.git ~/PBRP-REBORN
cd ~/PBRP-REBORN
python3 scripts/validate_pbrp.py

# Low-storage targeted sync (PBRP project only, ~73 MB)
./scripts/pbrp_sync.sh --path ~/pbrp-smoke --project-only -j2

# Full Android 16 workspace sync (x86_64 host for future builds)
./scripts/pbrp_sync.sh --path ~/pbrp-16 -j4
```

## Just putting some personal efforts to bring up support for Modern devices. 


## Documentation & Audit Deliverables

1. [PBRP_REBORN_CHANGELOG.md](PBRP_REBORN_CHANGELOG.md) — Append-only chronological record
2. [PBRP_REBORN_STATUS.md](PBRP_REBORN_STATUS.md) — Truthful validation status & open items
3. [PBRP_REBORN_ARCHITECTURE.md](PBRP_REBORN_ARCHITECTURE.md) — Native `repo` layout & boundaries
4. [PBRP_REBORN_SOURCE_SETUP.md](PBRP_REBORN_SOURCE_SETUP.md) — Clean `repo init` / `repo sync` guide
5. [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) — Per-component license & unresolved items
6. [PBRP_REBORN_SOURCE_RECONCILIATION.md](PBRP_REBORN_SOURCE_RECONCILIATION.md) — All 2,011 PBRP 14.0 recovery paths + 81 REBORN-only paths
7. [PBRP_REBORN_DEPENDENCY_MATRIX.md](PBRP_REBORN_DEPENDENCY_MATRIX.md) — All 30 `pbrp-default.xml` deps mapped to Android 16
8. [PBRP_REBORN_UI_FEATURE_MATRIX.md](PBRP_REBORN_UI_FEATURE_MATRIX.md) — All 99 theme pages & 66 actions verified
9. [PBRP_REBORN_BUILD_GRAPH_AUDIT.md](PBRP_REBORN_BUILD_GRAPH_AUDIT.md) — Make/Soong, `vendor/pb`, `vendor/utils`, `PB_*` map
10. [PBRP_REBORN_SYNC_VALIDATION.md](PBRP_REBORN_SYNC_VALIDATION.md) — Targeted `repo sync` smoke-test evidence

## Licensing

Each component keeps its own original license (Apache-2.0, GPL-3.0-or-later, BSD); see [LICENSE](LICENSE), [NOTICE](NOTICE), and [PBRP_REBORN_LICENSE_AUDIT.md](PBRP_REBORN_LICENSE_AUDIT.md) (including items marked `UNRESOLVED`).

## Copyright 
some OrangeFox Source code is used to build this. the OrangeFox licence & Copyright headers are preserved. All credits goes to Pitch Black recovery project & OrangeFox recovery project.

## AI Assisted development 
Agentic AI is used to build this. (Antigravity)
