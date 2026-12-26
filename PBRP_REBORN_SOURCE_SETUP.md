# PBRP REBORN — Source Setup & Build Reference

Quick reference companion to [README.md](README.md) (which holds the full device-tree templates and package list).

## 1. Prerequisites & Host Target

- **Compilation**: `linux-x86_64`, 16–32 GB+ RAM, ~100–130 GB free disk (`81G` shallow sync + `out/`).
- **Sync / static validation only**: works on Linux `aarch64` or `x86_64` with `git`, `python3`, `patch`, `bash`, and Google `repo` (`v2.75` tested).

## 2. Sync Commands

```bash
# Use -b android-16.0 once PR #1 is merged.
git clone -b fix/manifest-native-source-integration https://github.com/IQ-HARRY7/PBRP-REBORN.git ~/PBRP-REBORN
cd ~/PBRP-REBORN

# Low-storage PBRP-only check (~74 MB)
./scripts/pbrp_sync.sh --path ~/pbrp-smoke --project-only -j2

# Full shallow Android 16 workspace (~81 GB)
./scripts/pbrp_sync.sh --path ~/pbrp-16 -j4
```

`pbrp_sync.sh` enforces OrangeFox manifest SHA `57c0eb5f6bba9474940d4009cb54388af89ad716`, installs `manifest/pbrp.xml` at `.repo/local_manifests/pbrp.xml`, validates zero path/linkfile collisions across 413 projects, syncs `pbrp-reborn` (linking `bootable/recovery`, `vendor/pb`, `vendor/utils`), applies `patches/build_make/0001-pbrp-build-hooks.patch` in full-sync mode, and writes `pbrp_pinned_manifest.xml` + `pbrp_sync_report.json`.

## 3. Update & Device Tree

```bash
cd ~/pbrp-16
repo sync -c --no-clone-bundle --no-tags pbrp-reborn
```

Place device trees under `device/<vendor>/<codename>/` (via `.repo/local_manifests/<codename>.xml`), inherit `vendor/pb/config/common.mk` in `pb_<codename>.mk`, and include `vendor/pb/config/BoardConfigPb.mk` in `BoardConfig.mk` (**do not** re-include `vendor/twrp/config/BoardConfig{Kernel,Soong}.mk`). See [README.md](README.md#3-how--where-to-configure-a-device-tree) for full snippets.

## 4. Build (`x86_64` Host Only)

```bash
cd ~/pbrp-16
export ALLOW_MISSING_DEPENDENCIES=true
export PB_BUILD_DEVICE=<codename>
source build/envsetup.sh
breakfast <codename> userdebug
mka pbrp
```
