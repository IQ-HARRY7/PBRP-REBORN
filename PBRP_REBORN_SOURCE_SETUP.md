# PBRP REBORN — Source Setup & Build Reference

Quick reference companion to [README.md](README.md) (which holds the full device-tree templates and package list).

## 1. Prerequisites & Host Target

- **Compilation**: `linux-x86_64`, 16–32 GB+ RAM, ~100–130 GB free disk (`81G` shallow sync + `out/`).
- **Sync / static validation only**: works on Linux `aarch64` or `x86_64` with `git`, `python3`, `patch`, `bash`, and Google `repo` (`v2.75` tested).

## 2. Sync (Standard `repo` Workflow)

Matches official PBRP (`manifest_pb`) and OrangeFox (`Manifest`) directly:

```bash
mkdir -p ~/pbrp && cd ~/pbrp
repo init --depth=1 -u https://github.com/IQ-HARRY7/PBRP-REBORN.git -b android-16.0
repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags
git -C build/make apply ../../.repo/manifests/patches/build_make/0001-pbrp-build-hooks.patch
```

Root manifest files (`default.xml`, `twrp-default.xml`, `fox.xml`, `remove-minimal.xml`, `pbrp.xml`) compose all 415 projects (based on `OrangeFox/Manifest` `fox_16.0` @ `57c0eb5f6bba9474940d4009cb54388af89ad716`) and check out `bootable/recovery` (`recovery-16.0`), `vendor/pb` (`vendor-pb-16.0`), and `vendor/utils` (`vendor-utils-16.0`) as **real directories** (no symlinks — required by AOSP 16 Soong `FollowSymlinks=false` and `//bootable/recovery/...` visibility).

## 3. Update & Device Tree

```bash
cd ~/pbrp
repo sync -c --no-clone-bundle --no-tags bootable/recovery vendor/pb vendor/utils
```

Place device trees under `device/<vendor>/<codename>/` (via `.repo/local_manifests/<codename>.xml`), inherit `vendor/pb/config/common.mk` in `pb_<codename>.mk`, and include `vendor/pb/config/BoardConfigPb.mk` in `BoardConfig.mk` (**do not** re-include `vendor/twrp/config/BoardConfig{Kernel,Soong}.mk`). See [README.md](README.md#3-how--where-to-configure-a-device-tree) for full snippets.

## 4. Build (`x86_64` Host Only)

```bash
cd ~/pbrp
export ALLOW_MISSING_DEPENDENCIES=true
export PB_BUILD_DEVICE=<codename>
source build/envsetup.sh
breakfast <codename> userdebug
mka pbrp
```
