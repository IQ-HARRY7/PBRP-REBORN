#!/bin/bash
#
# Copyright (C) 2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#
# Generate dynamic flash helpers and documentation inside a PBRP ZIP staging dir:
#   - vendor_ramdisk_recovery.cpio (or ramdisk.cpio on v3) for vendor_boot builds
#   - flash-ramdisk.{sh,bat} when a vendor_boot recovery ramdisk is extracted
#   - flash-whole-image.{sh,bat} using the real partition and real image filename
#   - INSTALL.txt tailored to the detected image type, A/B layout, and device
#
# Zero hardcoded device names, partition names, or misleading recovery.img renames.

set -euo pipefail

WORK_DIR=""
IMAGE_PATH=""
PAYLOAD_NAME=""
MODE=""
IS_AB="false"
IS_VAB="false"
HEADER_VER=""
HOST_MAGISKBOOT=""
DEVICE=""
VERSION=""
BUILD_TYPE=""
ZIP_NAME=""
HAS_KEYCHECK="false"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --work-dir) WORK_DIR="$2"; shift 2 ;;
    --image) IMAGE_PATH="$2"; shift 2 ;;
    --payload-name) PAYLOAD_NAME="$2"; shift 2 ;;
    --mode) MODE="$2"; shift 2 ;;
    --ab) IS_AB="$2"; shift 2 ;;
    --vab) IS_VAB="$2"; shift 2 ;;
    --header-version) HEADER_VER="$2"; shift 2 ;;
    --host-magiskboot) HOST_MAGISKBOOT="$2"; shift 2 ;;
    --device) DEVICE="$2"; shift 2 ;;
    --version) VERSION="$2"; shift 2 ;;
    --build-type) BUILD_TYPE="$2"; shift 2 ;;
    --zip-name) ZIP_NAME="$2"; shift 2 ;;
    --has-keycheck) HAS_KEYCHECK="$2"; shift 2 ;;
    *)
      echo "gen_flash_extras.sh: unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

[ -n "$WORK_DIR" ] && [ -d "$WORK_DIR" ] || { echo "gen_flash_extras.sh: invalid --work-dir" >&2; exit 1; }
[ -n "$PAYLOAD_NAME" ] || { echo "gen_flash_extras.sh: missing --payload-name" >&2; exit 1; }
[ -n "$MODE" ] || { echo "gen_flash_extras.sh: missing --mode" >&2; exit 1; }

PART_NAME=""
MODE_LABEL=""
case "$MODE" in
  vendor_boot)
    PART_NAME="vendor_boot"
    MODE_LABEL="vendor_boot recovery"
    ;;
  init_boot)
    PART_NAME="init_boot"
    MODE_LABEL="init_boot recovery"
    ;;
  recovery_as_boot)
    PART_NAME="boot"
    MODE_LABEL="recovery-as-boot"
    ;;
  recovery)
    PART_NAME="recovery"
    MODE_LABEL="dedicated recovery partition"
    ;;
  *)
    echo "gen_flash_extras.sh: unsupported --mode: $MODE" >&2
    exit 1
    ;;
esac

if [ -n "$HEADER_VER" ]; then
  MODE_LABEL="${MODE_LABEL} (boot header v${HEADER_VER})"
fi

AB_LABEL="No (non-A/B)"
if [ "$IS_VAB" = "true" ]; then
  AB_LABEL="Yes (Virtual A/B)"
  IS_AB="true"
elif [ "$IS_AB" = "true" ]; then
  AB_LABEL="Yes (A/B)"
fi

IMAGE_BASENAME="$(basename "${IMAGE_PATH:-$PAYLOAD_NAME}")"
RAMDISK_NAME=""

# 1. Extract recovery ramdisk cpio for vendor_boot builds (v4+ or v3)
if [ "$MODE" = "vendor_boot" ] && [ -n "$IMAGE_PATH" ] && [ -f "$IMAGE_PATH" ]; then
  if [ -n "$HOST_MAGISKBOOT" ] && [ -x "$HOST_MAGISKBOOT" ]; then
    # Resolve absolute path BEFORE cd into temp dir (relative paths break after cd!)
    host_mb_abs="$(cd "$(dirname "$HOST_MAGISKBOOT")" && printf '%s/%s' "$PWD" "$(basename "$HOST_MAGISKBOOT")")"
    vb_tmp="$(mktemp -d "${TMPDIR:-/tmp}/pbrp_vb.XXXXXX")"
    trap 'rm -rf "$vb_tmp"' EXIT
    cp -p "$IMAGE_PATH" "$vb_tmp/tmp.img"
    unpack_out=""
    if unpack_out="$(cd "$vb_tmp" && "$host_mb_abs" unpack -n tmp.img 2>&1)"; then
      if [ -s "$vb_tmp/vendor_ramdisk_recovery.cpio" ]; then
        RAMDISK_NAME="vendor_ramdisk_recovery.cpio"
        cp -p "$vb_tmp/vendor_ramdisk_recovery.cpio" "$WORK_DIR/$RAMDISK_NAME"
      elif [ -s "$vb_tmp/vendor_ramdisk/recovery.cpio" ]; then
        RAMDISK_NAME="vendor_ramdisk_recovery.cpio"
        cp -p "$vb_tmp/vendor_ramdisk/recovery.cpio" "$WORK_DIR/$RAMDISK_NAME"
      elif [ -s "$vb_tmp/ramdisk.cpio" ]; then
        RAMDISK_NAME="ramdisk.cpio"
        cp -p "$vb_tmp/ramdisk.cpio" "$WORK_DIR/$RAMDISK_NAME"
      else
        echo "-- WARNING: magiskboot unpack succeeded but no recovery ramdisk cpio found in $vb_tmp" >&2
      fi
    else
      echo "-- WARNING: magiskboot unpack failed ($host_mb_abs); skipping vendor_ramdisk_recovery.cpio extraction" >&2
      [ -n "$unpack_out" ] && printf '%s\n' "$unpack_out" >&2
    fi
    rm -rf "$vb_tmp"
    trap - EXIT
  else
    echo "-- WARNING: host magiskboot not executable; skipping vendor_ramdisk_recovery.cpio extraction" >&2
  fi
fi

# Helper to emit CRLF Windows batch files cleanly
write_crlf() {
  local dest="$1"
  sed 's/$/\r/' > "$dest"
}

# 2. Generate flash-whole-image.{sh,bat} when the real .img is inside the ZIP
HAS_WHOLE_SCRIPTS="false"
case "$PAYLOAD_NAME" in
  *.img)
    HAS_WHOLE_SCRIPTS="true"
    cat > "$WORK_DIR/flash-whole-image.sh" <<EOF
#!/bin/sh
#
# Copyright (C) 2026 PitchBlack Recovery Project
# SPDX-License-Identifier: GPL-3.0-or-later
#

echo "Run this script at the bootloader (fastboot) prompt."
echo "Please reboot to the bootloader now!"
echo "This script will flash ${PAYLOAD_NAME} to the ${PART_NAME} partition."
echo "WARNING: This replaces the entire ${PART_NAME} partition!"
echo "Press CTRL-C to cancel, or press ENTER to continue..."
read _ans

fastboot devices
fastboot flash ${PART_NAME} ${PAYLOAD_NAME}
fastboot reboot recovery

echo "Finished!"
EOF
    chmod 755 "$WORK_DIR/flash-whole-image.sh"

    write_crlf "$WORK_DIR/flash-whole-image.bat" <<EOF
@echo off

REM Copyright (C) 2026 PitchBlack Recovery Project
REM SPDX-License-Identifier: GPL-3.0-or-later

echo Run this script at the bootloader (fastboot) prompt.
echo Please reboot to the bootloader now!
echo This script will flash ${PAYLOAD_NAME} to the ${PART_NAME} partition.
echo WARNING: This replaces the entire ${PART_NAME} partition!
echo Press CTRL-C to cancel, or -
pause

fastboot devices
fastboot flash ${PART_NAME} ${PAYLOAD_NAME}
fastboot reboot recovery

echo Finished!
EOF
    ;;
esac

# 3. Generate flash-ramdisk.{sh,bat} when a vendor_boot recovery ramdisk was extracted
if [ -n "$RAMDISK_NAME" ]; then
  cat > "$WORK_DIR/flash-ramdisk.sh" <<EOF
#!/bin/sh
#
# Copyright (C) 2026 PitchBlack Recovery Project
# SPDX-License-Identifier: GPL-3.0-or-later
#

echo "Run this script at the fastbootd prompt (adb reboot fastboot)."
echo "Please reboot to fastbootd now!"
echo "This script will flash ${RAMDISK_NAME} to ${PART_NAME}:recovery."
echo "This replaces only the recovery ramdisk inside ${PART_NAME}."
echo "NOTE: Requires a standards-compliant fastbootd implementation."
echo "Press CTRL-C to cancel, or press ENTER to continue..."
read _ans

fastboot devices
fastboot flash ${PART_NAME}:recovery ${RAMDISK_NAME}
fastboot reboot recovery

echo "Finished!"
EOF
  chmod 755 "$WORK_DIR/flash-ramdisk.sh"

  write_crlf "$WORK_DIR/flash-ramdisk.bat" <<EOF
@echo off

REM Copyright (C) 2026 PitchBlack Recovery Project
REM SPDX-License-Identifier: GPL-3.0-or-later

echo Run this script at the fastbootd prompt (adb reboot fastboot).
echo Please reboot to fastbootd now!
echo This script will flash ${RAMDISK_NAME} to ${PART_NAME}:recovery.
echo This replaces only the recovery ramdisk inside ${PART_NAME}.
echo NOTE: Requires a standards-compliant fastbootd implementation.
echo Press CTRL-C to cancel, or -
pause

fastboot devices
fastboot flash ${PART_NAME}:recovery ${RAMDISK_NAME}
fastboot reboot recovery

echo Finished!
EOF
fi

# 4. Generate dynamic INSTALL.txt explaining ZIP and fastboot installation
{
  cat <<EOF
Installation of PitchBlack Recovery Project (PBRP)
==================================================

Device       : ${DEVICE:-unknown}
Version      : ${VERSION:-4.0} (${BUILD_TYPE:-UNOFFICIAL})
Image Type   : ${MODE_LABEL}
Partition    : ${PART_NAME}
A/B Device   : ${AB_LABEL}
Zip Package  : ${ZIP_NAME:-PBRP installer zip}
Zip Payload  : ${PAYLOAD_NAME}
EOF
  if [ -n "$RAMDISK_NAME" ]; then
    echo "Ramdisk File : ${RAMDISK_NAME}"
  fi

  cat <<EOF

Method 1: Flash the ZIP from an existing recovery
-------------------------------------------------
If you already have PBRP, TWRP, or another compatible custom recovery,
flash the ZIP package directly without wiping data:

  1. Boot into your existing custom recovery.
  2. Select Install and choose the PBRP ZIP file (or use adb sideload).
  3. Swipe to confirm.
EOF
  if [ "$MODE" = "vendor_boot" ] || [ "$MODE" = "init_boot" ] || [ "$MODE" = "recovery_as_boot" ]; then
    echo "  4. The installer automatically repacks only the recovery ramdisk"
    if [ "$IS_AB" = "true" ]; then
      echo "     into both ${PART_NAME}_a and ${PART_NAME}_b using magiskboot."
    else
      echo "     into ${PART_NAME} using magiskboot."
    fi
  else
    if [ "$IS_AB" = "true" ]; then
      echo "  4. The installer flashes ${PAYLOAD_NAME} to both ${PART_NAME}_a and ${PART_NAME}_b."
    else
      echo "  4. The installer flashes ${PAYLOAD_NAME} to ${PART_NAME}."
    fi
  fi
  if [ "$HAS_KEYCHECK" != "true" ]; then
    echo "  5. Reboot to recovery manually after installation finishes."
  fi

  cat <<EOF

Method 2: Flash the full image using fastboot (Bootloader mode)
---------------------------------------------------------------
WARNING: This replaces the entire ${PART_NAME} partition.
Make sure the image matches your current ROM/firmware before flashing.

  1. Extract the ZIP (or use the standalone image file).
  2. Boot the device into bootloader (fastboot) mode.
  3. Run:
EOF
  if [ "$HAS_WHOLE_SCRIPTS" = "true" ]; then
    cat <<EOF
       fastboot flash ${PART_NAME} ${PAYLOAD_NAME}
       fastboot reboot recovery

     Alternatively, run the included helper script:
       Linux/macOS : ./flash-whole-image.sh
       Windows     : flash-whole-image.bat
EOF
  else
    cat <<EOF
       fastboot flash ${PART_NAME} ${IMAGE_BASENAME}
       fastboot reboot recovery

     Note: This ZIP bundles ${PAYLOAD_NAME} for the recovery installer;
     use the standalone ${IMAGE_BASENAME} image for whole-partition fastboot flashing.
EOF
  fi

  if [ -n "$RAMDISK_NAME" ]; then
    cat <<EOF

Method 3: Flash only the recovery ramdisk using fastbootd
---------------------------------------------------------
This replaces only the recovery ramdisk inside ${PART_NAME} and requires
a standards-compliant fastbootd implementation in your ROM or recovery.

  1. Extract the ZIP.
  2. Boot the device into fastbootd (adb reboot fastboot).
  3. Run:
       fastboot flash ${PART_NAME}:recovery ${RAMDISK_NAME}
       fastboot reboot recovery

     Alternatively, run the included helper script:
       Linux/macOS : ./flash-ramdisk.sh
       Windows     : flash-ramdisk.bat
EOF
  fi

  cat <<EOF

Project Links
-------------
Website : https://pitchblackrecovery.com/
GitHub  : https://github.com/PitchBlackRecoveryProject
EOF
} > "$WORK_DIR/INSTALL.txt"
