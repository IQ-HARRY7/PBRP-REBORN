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
