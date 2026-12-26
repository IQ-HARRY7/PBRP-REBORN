# PBRP `vendor/utils` (Android 16+)

Ported from `PitchBlackRecoveryProject/vendor_utils` (`pb` @ `7876c9ba174dffd5acb7079da666998a423cee52`).

## Active Components

- `build/tasks/pbrp.mk` — `mka pbrp` flashable zip packager supporting dedicated `recovery.img`, `vendor_boot.img`, `init_boot.img`, and `ramdisk-recovery.cpio` (recovery-as-boot).
- `updater/update-binary` & `updater/update-script` — Recovery flash installer with `init_boot` / `vendor_boot` / recovery-as-boot / dedicated recovery support.
- `keycheck/` — Volume-key detector (`keycheck.c` updated with `#include <time.h>`).
- `pb_devices.py` & `pb_devices.json` — Offline-safe official device verifier.
- `pb_tools.json`, `scripts/tools_updater.py`, & `scripts/fetch_pbrp_tools.sh` — Tool catalogue and SHA-256/license-gated fetch tooling (dry-run by default).
- `vendorsetup.sh` — Offline-safe envsetup hook (legacy unconditional `curl` removed).

## Deliberately Retired / Isolated Legacy Files

| Legacy `vendor_utils` path (`pb`) | Disposition | Reason |
|---|---|---|
| `PBRP/tools/*.zip` (12 archives) | **Isolated (not vendored)** | Missing per-archive provenance, checksums, and verified redistribution licenses. Use `scripts/tools_updater.py` once pinned `sha256` and license fields are verified. |
| `updater/awk` (1.1 MB prebuilt) | **Excluded** | Verified `updater/update-binary` does **not** invoke `awk`; no source/license bundled in upstream `vendor_utils`. |
| `build.sh` | **Retired** | Legacy CircleCI Android 14 build script referencing `google-git-cookies`, `pbrp_recovery_secrets`, and `omni_<device>`. |
| `pb_deploy.sh` | **Retired** | Legacy team publishing script tied to external credentials/SourceForge/Telegram deploy secrets. |
| `scripts/telegram.py` | **Retired** | Notification helper tied to legacy bot token env vars. |
| `scripts/update_tools.sh` & `.github/workflows/tools_updater.yml` | **Retired** | Auto-committed/auto-pushed unverified binaries directly to `pb`. Replaced with dry-run, SHA-256-gated `scripts/tools_updater.py`. |
