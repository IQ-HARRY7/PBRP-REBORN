# PBRP REBORN — Authoritative Manifest Strategy

This repository uses **one** authoritative manifest composition strategy:

1. **Upstream base manifest**: `https://gitlab.com/OrangeFox/Manifest.git` on branch `fox_16.0`, verified by `scripts/pbrp_sync.sh` against the exact pinned commit SHA `57c0eb5f6bba9474940d4009cb54388af89ad716`.
2. **PBRP local manifest overlay**: [`pbrp.xml`](pbrp.xml), installed at `.repo/local_manifests/pbrp.xml`.

`pbrp.xml`:
- Removes OrangeFox's `bootable/Recovery` (`path="bootable/recovery"`).
- Removes Xiaomi reference device trees (`device/mondrian`, `device/sm84xx-common`) so the generic source stays OEM- and SoC-agnostic.
- Declares `IQ-HARRY7/PBRP-REBORN` as a **first-class `repo` project** at `pbrp-reborn/`.
- Uses standard `repo` directory `<linkfile>` entries to expose:
  - `pbrp-reborn/bootable/recovery` → `bootable/recovery`
  - `pbrp-reborn/vendor/pb` → `vendor/pb`
  - `pbrp-reborn/vendor/utils` → `vendor/utils`

Duplicate stale snapshots previously stored here (`default.xml`, `twrp-default.xml`, `fox.xml`, `remove-minimal.xml`) were removed so there is only one active source of truth.
