# PBRP REBORN — Targeted `repo sync` Validation Evidence

**Validation level**: **`PBRP-project-sync-validated`** (isolated project-only sync smoke test on Linux ARM64).
**Not claimed**: Full AOSP/OrangeFox 413-project sync, local compilation, runtime validation, or device validation.

## Environment

- Host: Linux `aarch64` (`6.12.30-android16`), Python `3.12.3`, Git `2.43.0`, Google `repo` launcher `v2.75`
- Isolated smoke-test workspace: `<scratch>/repo-smoke-test` (outside the repository working tree)
- Local build performed: **No**

## Commands Executed & Observed Results

### 1. Initial project-only sync (`scripts/pbrp_sync.sh --project-only -j2`)

- **Base manifest initialized**: `https://gitlab.com/OrangeFox/Manifest.git` (`fox_16.0`), verified `HEAD` = `57c0eb5f6bba9474940d4009cb54388af89ad716` (exact match).
- **Local manifest installed**: `manifest/pbrp.xml` → `.repo/local_manifests/pbrp.xml`.
- **Composed manifest check**: `413` projects; zero duplicate project paths; zero duplicate `<linkfile>` destinations; `pbrp-reborn` owns `bootable/recovery`, `vendor/pb`, and `vendor/utils` via `<linkfile>`.
- **`repo sync` result**: `repo sync has finished successfully.`
- **First-run issue caught & fixed**: `repo manifest -r` failed with `FileNotFoundError: .../external/bash` in `--project-only` mode because the other 412 upstream projects are intentionally unsynced. Fixed `scripts/pbrp_sync.sh` to emit a scoped `pbrp_pinned_manifest.xml` (`pinned_manifest_scope: "pbrp-reborn-only"`) in `--project-only` mode while running full `repo manifest -r` in full-sync mode. Also added `-j[0-9]*` argument support after catching `-j2` parse failure.

### 2. Re-run after fix (`scripts/pbrp_sync.sh --project-only -j2`)

- **Exit code**: `0` (`SYNC_EXIT=0`)
- **`repo list pbrp-reborn`**:
  ```
  pbrp-reborn : PBRP-REBORN
  ```
- **Remote & HEAD**:
  ```
  pbrp  https://github.com/IQ-HARRY7/PBRP-REBORN (fetch)
  pbrp  https://github.com/IQ-HARRY7/PBRP-REBORN (push)
  HEAD: 0684c59295cbc7fff0cac7dc6c79d247ed23fff2
  ```
- **Verified `repo`-managed directory symlinks** (zero manual `rm -rf` / `cp -a` / `ln -s`):
  ```
  bootable/recovery -> ../pbrp-reborn/bootable/recovery
  vendor/pb         -> ../pbrp-reborn/vendor/pb
  vendor/utils      -> ../pbrp-reborn/vendor/utils
  ```
- **Excerpt from `pbrp_pinned_manifest.xml`**:
  ```xml
  <project name="PBRP-REBORN" path="pbrp-reborn" remote="pbrp" revision="0684c59295cbc7fff0cac7dc6c79d247ed23fff2" groups="local::pbrp" upstream="android-16.0">
    <linkfile src="bootable/recovery" dest="bootable/recovery" />
    <linkfile src="vendor/pb" dest="vendor/pb" />
    <linkfile src="vendor/utils" dest="vendor/utils" />
  </project>
  ```
- **Idempotent second sync** (`repo sync -c -j2 --no-clone-bundle --no-tags pbrp-reborn`):
  ```
  Finalizing sync state...
  repo sync has finished successfully.
  SECOND_SYNC_EXIT=0
  ```

### 3. Disk Usage

- Before: `69G` used / `159G` avail (`31%`)
- After: `70G` used / `159G` avail (`31%`)
- Smoke-test workspace total size: **`73M`**

## Scope Note

The smoke test synced `android-16.0` at `0684c59295cbc7fff0cac7dc6c79d247ed23fff2` (because `manifest/pbrp.xml` pins `revision="android-16.0"`). Once repair branch `fix/manifest-native-source-integration` is merged into `android-16.0`, subsequent `repo sync pbrp-reborn` runs will pull all repair-branch commits automatically.
