/*
 * Copyright (C) 2018-2026 PitchBlack Recovery Project
 * Copyright (C) 2026 PBRP REBORN Contributors
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#ifndef PBRP_COMPAT_HPP_
#define PBRP_COMPAT_HPP_

// PBRP identity & runtime variable layer designed to coexist cleanly with
// OrangeFox fox_16.0's variables.h without altering TW_* semantics or breaking
// underlying fox_fifo / FoxUiEngine internals.

#ifndef PB_MAIN_VERSION
#define PB_MAIN_VERSION "4.0"
#endif

#ifndef PB_MAIN_BUILD
#define PB_MAIN_BUILD "-UNOFFICIAL"
#endif

#ifndef PB_DEVICE_MODEL
#define PB_DEVICE_MODEL "unknown"
#endif

#define PB_RECOVERY_NAME "PitchBlack Recovery Project"
#define PB_BUILD PB_MAIN_VERSION PB_MAIN_BUILD
#define PB_DEVICE PB_DEVICE_MODEL

// PBRP storage & settings paths (kept separate from OrangeFox paths)
#define PB_STORAGE_PATH "/sdcard/PBRP"
#define PB_SURVIVAL_FOLDER "/sdcard/PB"
#define PB_SURVIVAL_BACKUP "OTA"
#define PB_SETTINGS_FILE ".pbrps"
#define PB_TOOLS_DIR "/sdcard/PBRP/tools"
#define PB_LOGS_DIR "/sdcard/PBRP/logs"
#define PB_SCREENSHOTS_DIR "/sdcard/PBRP/Screenshots"
#define PB_INFO_FILE "/sdcard/PBRP/pbrp.info"

// PBRP DataManager runtime variables (preserved from android-14.0 variables.h)
#define PB_SURVIVAL_BACKUP_NAME       "pb_survival_backup_folder_name"
#define PB_FILES_BACKUPS_FOLDER_VAR   "pb_files_backup_folder_var"
#define PB_DISABLE_BOOT_CHK           "pb_disable_boot_check"
#define PB_DO_SYSTEM_ON_OTA           "pb_include_system_survival"
#define PB_ACTUAL_BUILD_VAR           "pb_actual_build"
#define PB_INCREMENTAL_PACKAGE        "pb_support_miui_ota"
#define PB_MIUI_ZIP_TMP               "pb_miui_zip_tmp"
#define PB_LOADED_FINGERPRINT         "pb_loaded_signature"
#define PB_INCREMENTAL_OTA_FAIL       "pb_ota_fail"
#define PB_RUN_SURVIVAL_BACKUP        "pb_run_survival_backup"
#define PB_METADATA_PRE_BUILD         "pb_pre_build"
#define PB_INSTALL_PREBUILT_ZIP       "pb_install_built_in_zip"
#define PB_CALL_DEACTIVATION          "pb_call_deactivation_process"
#define PB_MIN_EXPECTED_FP_SIZE       30
#define PB_DISABLE_SECURE_BOOT        "pb_reboot_disable_secure_boot"
#define PB_ENABLE_ADVANCE_ENCRY       "pb_advance_encry"
#define PB_SURVIVAL_FOLDER_VAR        "pb_survival_backup_folder_path"
#define PB_TMP_SCRIPT_DIR             "pb_tmp_script_directory"
#define PB_COMPATIBILITY_DEVICE       "pb_compatibility_pb_device"
#define PB_ADVANCED_STOCK_REPLACE     "pb_reboot_advanced_stock_recovery_check"
#define PB_DISABLE_REBOOT_OTA         "pb_disable_reboot_ota"
#define PB_MOUNT_SYSTEM_AS_ROOT       "pb_mount_system_as_root"
#define PB_FLASHLIGHT_THEME_SUPPORT   "pb_flashlight_theme_support"
#define PB_TREBLE_COMP                "pb_error_treble"
#define PB_PROP_VALUE                 "pb_prop_value"
#define PB_PROP_DEVICE                "ro.product.device"

// Logging keys (fixing android-14.0 action.cpp typo "pb_inlclude_*")
#define PB_INCLUDE_LOGCAT_LOGGING     "pb_include_logcat_logging"
#define PB_INCLUDE_DMESG_LOGGING      "pb_include_dmesg_logging"

#endif  // PBRP_COMPAT_HPP_
