# PBRP REBORN — Repository Synchronization Validation Evidence

**Validation level**: **`full-upstream-shallow-sync-validated` + `PBRP-project-sync-validated` (`7d16bc7a3d17b2eb5821cdea94615ed284b2632c`)**.
**Not claimed**: Local compilation, buildability, runtime validation, or device validation.

> Historical note: Test 1 below validated `android-16.0` (`0684c59295cbc7fff0cac7dc6c79d247ed23fff2`) and is **never** presented as validation of the corrective branch. Tests 2 and 3 validate the actual corrective commit `7d16bc7a3d17b2eb5821cdea94615ed284b2632c` via an isolated temporary manifest without modifying production `manifest/pbrp.xml`.

## Environment

- Host: Linux `aarch64` (`6.12.30-android16`), Python `3.12.3`, Git `2.43.0`, Google `repo` launcher `v2.75`
- Isolated smoke-test workspaces under `<scratch>/` (outside the repository working tree)
- Local build performed: **No**

## Test 1 (Historical Baseline) — `android-16.0` @ `0684c59295cbc7fff0cac7dc6c79d247ed23fff2`

- **Command**: `scripts/pbrp_sync.sh --path <scratch>/repo-smoke-test --project-only -j2`
- **Base manifest**: `OrangeFox/Manifest` `fox_16.0` @ `57c0eb5f6bba9474940d4009cb54388af89ad716`
- **Composed manifest**: `413` projects, zero duplicates, zero linkfile collisions
- **Result**: `SYNC_EXIT=0`, `SECOND_SYNC_EXIT=0`, `HEAD` = `0684c59295cbc7fff0cac7dc6c79d247ed23fff2`, all 3 directory symlinks verified, workspace `73M`.
- **Scope**: Validates `android-16.0` baseline only — **not** the corrective branch.

## Test 2 — Isolated Project-Only Sync on Corrective Commit `7d16bc7a3d17b2eb5821cdea94615ed284b2632c`

- **Temporary manifest**: `<scratch>/pbrp-7d16bc7.xml` (copied from `manifest/pbrp.xml` with only `revision="7d16bc7a3d17b2eb5821cdea94615ed284b2632c" upstream="fix/manifest-native-source-integration"`; production `manifest/pbrp.xml` unchanged).
- **Command**: `./scripts/pbrp_sync.sh --path <scratch>/repo-sync-7d16bc7 --local-manifest <scratch>/pbrp-7d16bc7.xml --project-only -j2`
- **Exit codes**: `SYNC1_RC=0`, repeated idempotent `repo sync -c -j2 --no-clone-bundle --no-tags pbrp-reborn` → `SYNC2_RC=0`
- **Verified checkout**:
  ```
  pbrp  https://github.com/IQ-HARRY7/PBRP-REBORN (fetch)
  HEAD: 7d16bc7a3d17b2eb5821cdea94615ed284b2632c
  ```
- **Verified directory linkfiles (zero escaping symlinks)**:
  ```
  bootable/recovery -> ../pbrp-reborn/bootable/recovery (islink=True, inside_ws=True, isdir=True)
  vendor/pb         -> ../pbrp-reborn/vendor/pb         (islink=True, inside_ws=True, isdir=True)
  vendor/utils      -> ../pbrp-reborn/vendor/utils      (islink=True, inside_ws=True, isdir=True)
  ```
- **Pinned manifest entry (`pbrp_pinned_manifest.xml`)**:
  ```xml
  <project name="PBRP-REBORN" path="pbrp-reborn" remote="pbrp" revision="7d16bc7a3d17b2eb5821cdea94615ed284b2632c" upstream="7d16bc7a3d17b2eb5821cdea94615ed284b2632c" groups="local::pbrp">
    <linkfile src="bootable/recovery" dest="bootable/recovery" />
    <linkfile src="vendor/pb" dest="vendor/pb" />
    <linkfile src="vendor/utils" dest="vendor/utils" />
  </project>
  ```
- **Workspace disk size**: **`74M`**.

## Test 3 — Full 413-Project Upstream Shallow Sync (`fox_16.0` + `PBRP-REBORN` @ `7d16bc7a3d17b2eb5821cdea94615ed284b2632c`)

- **Commands**:
  ```bash
  repo init -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0 --depth=1 --no-clone-bundle
  cp <scratch>/pbrp-7d16bc7.xml .repo/local_manifests/pbrp.xml
  repo sync -c -j3 --no-clone-bundle --no-tags --force-sync
  repo manifest -r -o pbrp_full_pinned_manifest.xml
  ```
- **Timing & storage**:
  - Start: `2026-12-26T13:04:45Z` (`159G` free)
  - End: `2026-12-26T13:34:45Z` (total task `32m04s`)
  - Workspace size: **`81G`** (`74G` free remaining; 35 GiB safety guard never triggered)
- **Exit codes**: `INIT_RC=0` (`MANIFEST_HEAD=57c0eb5f6bba9474940d4009cb54388af89ad716`), `SYNC_RC=0`, `PIN_RC=0`
- **Post-sync integrity verification across all 413 checked-out repos**:
  - `PINNED PROJECTS: 413`
  - `DUPLICATE PATHS: {}`
  - `UNPINNED (non-40-char SHA): []` (all 413 pinned to exact 40-char SHAs)
  - `MISSING_DIRS: 0 []`
  - `HEAD_MISMATCHES: 0 []`
  - `LINKFILES CHECKED: 13 | BAD: 0 []` (all 13 linkfiles exist and stay inside workspace)
  - `PBRP-REBORN` pinned entry: `revision="7d16bc7a3d17b2eb5821cdea94615ed284b2632c" upstream="fix/manifest-native-source-integration"`
  - `MISSING_REQUIRED_DEPS: []` (all 31 checked paths present, including `external/{libvterm,nano,libncurses,bash,lptools,zip,foxcli,rust/android-crates-io,jsoncpp,libpng,freetype,avb,magisk-prebuilt}`, `system/extras/libfscrypt`, `vendor/recovery/prebuilt/{arm64,arm}/magiskboot_updated`, `vendor/twrp`, `build/make`, `device/qcom/twrp-common`)
  - Removed Xiaomi trees (`device/xiaomi/mondrian`, `device/xiaomi/sm84xx-common`): absent, zero references in `build/make`, `vendor/twrp`, `vendor/recovery`
  - `git -C build/make apply --check patches/build_make/0001-pbrp-build-hooks.patch`: **`OK`**
- **Scope limitation**: Synced with `--depth=1` (shallow clone); full commit history and `x86_64` compilation were **not** performed.

## Note on Final Corrective Branch HEAD

Commits `069fb30`, `15b6ead`, `6dff57e` and this documentation commit sit ahead of `7d16bc7`. A follow-up isolated project-only sync is run against the final pushed `fix/manifest-native-source-integration` HEAD and recorded in the Pull Request description (production `manifest/pbrp.xml` keeps `revision="android-16.0"` until the PR is merged).
