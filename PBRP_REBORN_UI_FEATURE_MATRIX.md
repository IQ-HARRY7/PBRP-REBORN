# PBRP REBORN — UI/UX Feature & Action Matrix

Every page, action, and `tw_action` target extracted directly from `bootable/recovery/gui/theme/` and verified against `bootable/recovery/gui/action.cpp`.

## Theme Pages (99 Total)

| Source XML | Page Name | Status |
|---|---|---|
| `common/portrait.xml` | `main` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `main2` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filter_` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filter_new` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `install` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `flash_confirm` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `flash_zip` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `flash_done` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `flash_sleep_and_reboot` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `flashimage_confirm` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `clear_vars` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `reboot_system_routine` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `reboot_recovery_routine` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `confirm_action` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `action_page` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `singleaction_page` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `action_complete` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filecheck` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `rebootcheck` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `appcheck` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `wipe` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `advancedwipe` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `formatdata` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `formatdata_confirm` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `checkpartitionlist` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `partitionoptions` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `refreshfilesystem` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `selectfilesystem` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backup` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filter_backup` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backup_options` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `multiuser_warning` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backupname1` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backupname2` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backupencryption` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backupencryption2` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `checkbackuppassword` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `backup_run` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore_force` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore_read` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore_decrypt` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `try_restore_decrypt` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore_select` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `renamebackup` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore_run` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `mount` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `usb_mount` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `usb_umount` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `system_readonly_check` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `reboot_secondary` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `fastbootreboot` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `reboot` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `rebootapp` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `system_readonly` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `settings` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `settings_timezone` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `settings_screen` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `settings_vibration` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `settings_language` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `copylog` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `advanced` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `partsdcardsel` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `partsdcardcheck` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `partsdcard` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `repackselect` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `repackconfirm` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `lock` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanagerlist` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanageroptions` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `readfile` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `choosedestinationfolder` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `choosedestinationfolderforunzip` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanagerrenamefile` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanagerrenamefolder` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanagerchmod` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanagerconfirm` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `filemanageraction` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `zipname` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `mkd` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `decrypt` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `decrypt_pattern` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `decrypt_pin` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `trydecrypt` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `canceldecrypt` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `terminalcommand` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `fastboot` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `sideload` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `fixcontexts` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `slideout` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `select_storage` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `decrypt_users` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `common/portrait.xml` | `restore_keymaster` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `portrait_hdpi/extras.xml` | `rename_c` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `portrait_hdpi/extras.xml` | `tools` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) — Note: external `/sdcard/PBRP/tools/*.zip` payloads isolated pending license/SHA-256 verification |
| `portrait_hdpi/extras.xml` | `special_setting` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `portrait_hdpi/extras.xml` | `about` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `portrait_hdpi/extras.xml` | `customizations` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |
| `portrait_hdpi/splash.xml` | `splash` | Implemented / Static-validated (XML 1.0, FoxUiEngine `<xml>` loader) |

## Action Resolution Matrix (66 Actions)

| Action Name | Origin | Registered in `gui/action.cpp`? | Notes / Runtime Status |
|---|---|---|---|
| `adbsideload` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `addsubtract` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `appenddatetobackupname` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `cancelbackup` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `cancelzip` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `change_codename` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `change_root` | PBRP-specific / customized | Yes | Safe Android 16 handler (logs `pb_mount_system_as_root`; dynamic/SAR controlled by fstab) |
| `change_terminal` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `changefilesystem` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `checkforapp` | PBRP-specific / customized | Yes | Ported from PBRP 14.0 (`ro.build.version.sdk`, `/system`, `/data/app`) |
| `checkpartitionlifetimewrites` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `checkpartitionlist` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `cmd` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `compute` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `copylog` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `decrypt` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `decrypt_backup` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `enableadb` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `enablefastboot` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `exten` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `fileexists` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `fixabrecoverybootloop` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `fixcontexts` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `flash` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `flashimage` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `flashlight` | PBRP-specific / customized | Yes | Honors `PB_TORCH_PATH`, `PB_MAX_BRIGHT_VALUE`, `pb_bright_value`, `pb_torch_on` |
| `flush_up_console` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `generatebackupname` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `getpartitiondetails` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `getprop` | PBRP-specific / customized | Yes | Safe wrapper over `TWFunc::Fox_Property_Get` (no shell injection) |
| `installapp` | PBRP-specific / customized | Yes | Uses `/system/bin/me.twrp.twrpapp.apk` (present in `prebuilt/Android.mk`); format-string bug fixed |
| `key` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `mergesnapshots` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `mount` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `mountsystemtoggle` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `nandroid` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `overlay` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `page` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `partitionsd` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `patchavb` | PBRP-specific / customized | Yes | Calls Heart of PBRP `PBFunc::patchAVB(arg.c_str())` directly |
| `queueclear` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `queuezip` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `readBackup` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `readfile` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `reboot` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `reflashtwrp` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `refreshsizes` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `reload` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `repackimage` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `repair` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `resize` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `restoredefaultsettings` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `screenshot` | PBRP-specific / customized | Yes | Static-validated; runtime unverified (no local build/device) |
| `set` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `setbootslot` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `setbrightness` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `setguitimezone` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `setlanguage` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `sleep` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `sleepcounter` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `startmtp` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `stopmtp` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `togglebacklight` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `unmapsuperdevices` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `unmount` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |
| `wipe` | TWRP / FoxUiEngine base | Yes | Static-validated; runtime unverified (no local build/device) |

## End-to-End Runtime Feature Trace (Mandate Section 6)

Traces each PBRP feature from UI / configuration through C++ implementation, dependencies, and runtime effect (no build/device runtime verification has been performed yet).

| Feature | Entry / Setting | C++ Implementation & Dependencies | Runtime Effect | Gaps / Truthful Status |
|---|---|---|---|---|
| Heart of PBRP (`patchAVB`) | `ADD_ACTION(patchavb)` (ORS / custom theme) | `gui/action.cpp:3364` -> `PBFunc::patchAVB()` (`pbfun.cpp`) | Scans file/block device via `mmap` (`MAP_FAILED` checked), patches `AVBf` -> `AVBe`, calls `msync` | No default button in stock `portrait.xml`/`extras.xml` (callable via ORS/custom theme). Runtime unverified. |
| Recovery App check & install | `portrait.xml:1466` (`checkforapp`), `4007` (`installapp`) | `gui/action.cpp:3225,3284`; reads `/system/bin/me.twrp.twrpapp.apk` (`prebuilt/Android.mk`) | Checks `/system/{priv-app,app}/twrpapp` & `/data/app/me.twrp.twrpapp-*`; copies APK to `/data/app` or system | Fixed legacy `LOGERR` format bug; APK license notice still `UNRESOLVED`. Runtime unverified. |
| PBRP Tools (11 buttons) | `portrait_hdpi/extras.xml:79-249` -> `queuezip` + `flash` | `gui/action.cpp:1217` (`queuezip`) checks `PB_TOOLS_DIR` (`/sdcard/PBRP/tools/`) | Refuses missing external tool ZIP cleanly with warning; flashes only user-supplied archives | **Not pre-bundled** (12 legacy ZIPs isolated). `extras.xml`, `en.xml`, `es.xml`, `ko.xml`, and `ru.xml` updated to remove `pbrp.ml/docs/tools`; stray `_install_built_in_zip` removed. |
| Survival backup & OTA quiet logs | `extras.xml:319` (`pb_include_system_survival`), `partition.cpp` | `partitionmanager.cpp:3977` (now honors `PB_DO_SYSTEM_ON_OTA` \| `FOX_DO_SYSTEM_ON_OTA`); `partition.cpp:2191,2947,3083` (`PB_RUN_SURVIVAL_BACKUP`) | Controls system inclusion in OTA survival backup and suppresses noisy backup/restore headers | Wired in this pass (previously `pb_include_system_survival` was a dead no-op!). Runtime unverified. |
| Incremental OTA sig verification & stock-recovery guards | `extras.xml:316,322,325,329,332` | `orangefox.cpp:883` (`pb_verify_incremental_ota_signature`), `twrpinstall/twinstall.cpp:509` (`PB_INCREMENTAL_PACKAGE`), `twrp-functions.cpp:2144,2148,4157,4467` (`pb_reboot_dont_disable_stock_recovery`, `PB_ADVANCED_STOCK_REPLACE`), `openrecoveryscript.cpp` (`PB_DISABLE_REBOOT_OTA`) | Bridges all 5 OTA/stock-recovery checkboxes to OrangeFox runtime logic | 3 dead checkboxes fixed in this pass (`pb_verify_incremental_ota_signature`, `pb_reboot_dont_disable_stock_recovery`, `PB_ADVANCED_STOCK_REPLACE`). Runtime unverified. |
| Logging after flash & manual copylog | `portrait.xml:755,759` (`pb_include_logs_after_flash`, `pb_include_dmesg_logging`), `copylog` | `gui/action.cpp:580` (`flash_zip`) and `1047` (`copylog`) | Copies `/tmp/recovery.log`, optional kernel log / logcat into `<storage>/PBRP/logs/` | `pb_include_logs_after_flash` wired into `flash_zip()` in this pass (previously a dead no-op!). Runtime unverified. |
| Screenshots | `screenshot` action | `gui/action.cpp` (`screenshotImpl`) | Writes `Screenshot_PBRP_%Y-%m-%d-%H-%M-%S.png` under `<storage>/PBRP/Screenshots/` | Static-validated; runtime unverified. |
| Torch & brightness | `flashlight` action; `portrait.xml:4391-4394` (`pb_bright_value`) | `gui/action.cpp:2656,2684` (`PB_TORCH_PATH`, `PB_MAX_BRIGHT_VALUE`, `pb_bright_value`, `pb_torch_on`); `libfoxui_defaults.go` + `pbrp_branding.mk` | Toggles torch sysfs node with `PB_TORCH_PATH` / `OF_FL_PATH1` fallback and brightness override | `pbVarsPlugin` dead namespace fixed so `PB_TORCH_*` reaches `twrpVarsPlugin` via `pbrp_soong_config.mk`. Runtime unverified. |
| Device identification & startup identity | `twrp.cpp:458-484`; `rename_c` (`extras.xml`); `change_codename`, `getprop` | `twrp.cpp` sets `ro.pb.version`, `ro.pb.device`, `pb_ver`, `pb_info`, `pb_device*`, `pb_maintainer`, `pb_build`, writes `/sdcard/PBRP/pbrp.info`; `TWFunc::getprop()` wraps `Fox_Property_Get()` | Exposes PBRP identity properties without shell injection | Static-validated; runtime unverified. |
| Treble bypass & SAR toggle | `portrait.xml:4138,4144` (`pb_error_treble`, `pb_mount_system_as_root`) | `twrpinstall/twinstall.cpp:410` (`PB_TREBLE_COMP`); `gui/action.cpp:3204` (`change_root` safe no-op log) | `pb_error_treble=1` skips `verify_package_compatibility()`; `change_root` logs dynamic/SAR flag safely on A16 | Static-validated; runtime unverified. |
| Theme version (`{themeversion}`) | `ui.xml:10`, `splash.xml:8` | `gui/libfoxui_defaults.go` -> `gui/pages.cpp:66,1362` (`TW_THEME_VERSION 3`) | Substitutes `3` instead of `0` at Soong load time, preventing theme mismatch warning | Fixed in this pass (upstream `fox_16.0` lacked `TW_THEME_VERSION` in `variables.h`). |
