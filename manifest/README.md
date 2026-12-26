# PBRP REBORN — Android 16 Manifest

This directory contains the universal Android 16 `repo` manifest derived from the verified **OrangeFox `fox_16.0`** manifest (`https://gitlab.com/OrangeFox/Manifest.git` @ `57c0eb5f6bba9474940d4009cb54388af89ad716`), layered with `pbrp.xml`.

## Files

- `default.xml` — Upstream AOSP `android-16.0.0_r1` base manifest (from OrangeFox `Manifest.git`).
- `twrp-default.xml` — Upstream OrangeFox/TWRP framework overrides (from OrangeFox `Manifest.git`).
- `fox.xml` — Upstream OrangeFox `fox_16.0` recovery/vendor/extras layer (from OrangeFox `Manifest.git`).
- `remove-minimal.xml` — Minimal-manifest exclusions (from OrangeFox `Manifest.git`).
- `pbrp.xml` — PBRP 16.0 overlay layer removing hardcoded Xiaomi `mondrian`/`sm84xx-common` reference device trees so default syncs remain OEM- and SoC-agnostic.

## Usage

Use `scripts/pbrp_sync.sh` to initialize the manifest, include `pbrp.xml` as a local manifest, sync the upstream foundation, install `pbrp/vendor_pb` → `vendor/pb` and `pbrp/vendor_utils` → `vendor/utils`, overlay `pbrp/recovery_layer/`, and apply `pbrp/patches/`.

Add your target device tree via `.repo/local_manifests/<device>.xml`.
