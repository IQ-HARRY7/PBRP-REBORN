#!/bin/bash
#
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#
# PBRP wrapper around upstream vendor/recovery/OrangeFox_A16.sh.
# Keeps OrangeFox under the hood (prebuilt binaries, libs, ksud, mmgui,
# fox_list_apps, FoxExtras, FFiles, fox.cfg, signing tools, image build logic)
# while ensuring the final product is PBRP:
#   1. Preserves pb_<device> identity in prop.default (does not rewrite to fox_<device>).
#   2. Packages the flashable ZIP using PBRP's own layout & updater
#      (vendor/utils/updater/update-binary, update-script, keycheck, magiskboot,
#      real partition image filename, optional PBRP/tools/) instead of OrangeFox's
#      INSTALL.txt / sdcard/Fox/ / fox_build_vars.txt / OrangeFox update-binary.
#   3. Emits PBRP banner (.pb.1), progress text, and PBRP output filenames.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UTILS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TOP_DIR="$(cd "$UTILS_DIR/../.." && pwd)"
UPSTREAM_SCRIPT="$TOP_DIR/vendor/recovery/OrangeFox_A16.sh"
PBRP_BANNER="$UTILS_DIR/.pb.1"

if [ ! -f "$UPSTREAM_SCRIPT" ]; then
    echo "PBRP vendor hook ERROR: missing upstream script $UPSTREAM_SCRIPT" >&2
    exit 1
fi

# Resolve PBRP version/build type without exposing OrangeFox R12.x branding.
if [ -z "$PB_OUT_VER" ]; then
    if [ -n "$PB_MAIN_VERSION" ]; then
        PB_OUT_VER="$PB_MAIN_VERSION"
    elif [ -f "$TOP_DIR/bootable/recovery/pbrp_branding.mk" ]; then
        PB_OUT_VER="$(grep -m1 '^PB_MAIN_VERSION' "$TOP_DIR/bootable/recovery/pbrp_branding.mk" | sed -E 's/^[^=]*[:?]?=[[:space:]]*//; s/["'\'']//g; s/[[:space:]]+$//')"
    fi
    [ -z "$PB_OUT_VER" ] && PB_OUT_VER="4.0"
fi

if [ -z "$PB_OUT_TYPE" ]; then
    if [ -n "$PB_BUILD_TYPE" ]; then
        PB_OUT_TYPE="$PB_BUILD_TYPE"
    elif [ "$PB_OFFICIAL" = "true" ]; then
        PB_OUT_TYPE="OFFICIAL"
    elif [ "$BETA_BUILD" = "true" ]; then
        PB_OUT_TYPE="BETA"
    elif [ -n "$FOX_BUILD_TYPE" ]; then
        PB_OUT_TYPE="$FOX_BUILD_TYPE"
    else
        PB_OUT_TYPE="UNOFFICIAL"
    fi
fi

export PB_OUT_VER PB_OUT_TYPE PBRP_BANNER
export PBRP_UTILS_DIR="$UTILS_DIR"
export PBRP_TOP_DIR="$TOP_DIR"

PBRP_HOOK_TMP="$(mktemp -d "${TMPDIR:-/tmp}/pbrp_vendor.XXXXXX")"
trap 'rm -rf "$PBRP_HOOK_TMP"' EXIT
PATCHED_SCRIPT="$PBRP_HOOK_TMP/pbrp_vendor.sh"

# Transform a temporary copy so vendor/recovery remains unmodified upstream.
# FOX_VENDOR_PATH in OrangeFox_vendor.sh still resolves to vendor/recovery
# because TMP_VENDOR_PATH points there and installer/ exists there.
python3 - "$UPSTREAM_SCRIPT" "$PATCHED_SCRIPT" <<'PY'
import sys

src_path, dst_path = sys.argv[1], sys.argv[2]
with open(src_path, "r", encoding="utf-8", errors="surrogateescape") as f:
    text = f.read()

pbrp_zip_fn = r'''
# PBRP REBORN: package flashable ZIP in authentic PBRP layout (matching
# vendor/utils/build/tasks/pbrp.mk) while reusing OrangeFox's modern
# prebuilt magiskboot and optional AOSP testkey zip signer under the hood.
pbrp_create_update_zip() {
  local work_dir="$OUT/zip"
  local pb_ab="false"
  local pb_vab="false"
  local pb_vb="false"
  local pb_ib="false"
  local pb_rab="false"
  local payload_src=""
  local payload_name=""
  local arch_dir="arm64"
  local magiskboot_bin=""
  local keycheck_bin=""
  local ts=""

  echo -e "${BLUE}-- Creating the PitchBlack Recovery Project zip installer ...${NC}"

  ts="$(date -u +%Y%m%d-%H%M)"
  ZIP_FILE="$OUT/PBRP-${FOX_DEVICE}-${PB_OUT_VER}-${ts}-${PB_OUT_TYPE}.zip"

  rm -f "$OUT"/PBRP-*.zip "$OUT"/PBRP-*.zip.md5
  rm -rf "$work_dir"
  mkdir -p "$work_dir/META-INF/com/google/android"

  if [ "$IS_VIRTUAL_AB_DEVICE" = "1" ] || [ "$PRODUCT_VIRTUAL_AB_OTA" = "true" ] || \
     [ "$PB_VIRTUAL_AB_DEVICE" = "1" ] || [ "$FOX_VIRTUAL_AB_DEVICE" = "1" ] || [ "$OF_VIRTUAL_AB_DEVICE" = "1" ]; then
    pb_vab="true"
    pb_ab="true"
  fi
  if [ "$IS_AB_DEVICE" = "1" ] || [ "$AB_OTA_UPDATER" = "true" ] || \
     [ "$PB_AB_DEVICE" = "1" ] || [ "$FOX_AB_DEVICE" = "1" ] || [ "$OF_AB_DEVICE" = "1" ]; then
    pb_ab="true"
  fi
  # build/make/core/Makefile does not forward AB_OTA_UPDATER/PRODUCT_VIRTUAL_AB_OTA/PB_*
  # into FOX_VENDOR, so also check generated recovery props & fstab when unset.
  local prop_cand=""
  for prop_cand in "$DEFAULT_PROP" "$OUT/recovery/root/prop.default" "$OUT/recovery/root/default.prop"; do
    if [ -n "$prop_cand" ] && [ -f "$prop_cand" ]; then
      if grep -q '^ro\.virtual_ab\.enabled=true$' "$prop_cand"; then
        pb_vab="true"
        pb_ab="true"
      fi
      if grep -q '^ro\.build\.ab_update=true$' "$prop_cand"; then
        pb_ab="true"
      fi
    fi
  done
  if [ "$pb_ab" != "true" ]; then
    local fstab_cand=""
    for fstab_cand in "$OUT/recovery/root/system/etc/recovery.fstab" "$OUT/recovery/root/etc/recovery.fstab"; do
      if [ -f "$fstab_cand" ] && grep -qi 'slotselect' "$fstab_cand"; then
        pb_ab="true"
        break
      fi
    done
  fi

  if [ "$IS_VENDOR_BOOT_RECOVERY" = "1" ]; then
    pb_vb="true"
    payload_src="$RECOVERY_IMAGE"
    payload_name="vendor_boot.img"
  elif [ "$BOARD_USES_INIT_BOOT_IMAGE" = "true" ]; then
    pb_ib="true"
    payload_src="$RECOVERY_IMAGE"
    payload_name="init_boot.img"
  elif [ "$BOARD_USES_RECOVERY_AS_BOOT" = "true" ]; then
    pb_rab="true"
    if [ -f "$OUT/ramdisk-recovery.cpio" ]; then
      payload_src="$OUT/ramdisk-recovery.cpio"
      payload_name="ramdisk-recovery.cpio"
    else
      payload_src="$RECOVERY_IMAGE"
      payload_name="boot.img"
    fi
  else
    payload_src="$RECOVERY_IMAGE"
    payload_name="recovery.img"
  fi

  # 1. Copy PBRP updater scripts (NOT OrangeFox's INSTALL.txt / sdcard/Fox / update-binary)
  $CP -p "$PBRP_UTILS_DIR/updater/update-binary" "$work_dir/META-INF/com/google/android/update-binary"
  $CP -p "$PBRP_UTILS_DIR/updater/update-script" "$work_dir/META-INF/com/google/android/update-script"
  chmod 755 "$work_dir/META-INF/com/google/android/update-binary"

  sed -i \
    -e "s/{version}/v${PB_OUT_VER}/g" \
    -e "s/IS_AB=false/IS_AB=${pb_ab}/" \
    -e "s/IS_VENDOR_BOOT=false/IS_VENDOR_BOOT=${pb_vb}/" \
    -e "s/IS_INIT_BOOT=false/IS_INIT_BOOT=${pb_ib}/" \
    -e "s/IS_RECOVERY_AS_BOOT=false/IS_RECOVERY_AS_BOOT=${pb_rab}/" \
    "$work_dir/META-INF/com/google/android/update-binary"

  # 2. Optional PBRP tools (copied only if present locally; never vendored unaudited in git)
  if [ -d "$PBRP_UTILS_DIR/PBRP/tools" ]; then
    mkdir -p "$work_dir/PBRP"
    $CP -a "$PBRP_UTILS_DIR/PBRP/tools" "$work_dir/PBRP/"
  fi

  # 3. Reuse OrangeFox's modern magiskboot under the hood
  [ "$TARGET_ARCH" = "arm" ] && arch_dir="arm"
  for cand in \
    "$FOX_VENDOR_PATH/prebuilt/${arch_dir}/magiskboot_updated" \
    "$FOX_VENDOR_PATH/prebuilt/${arch_dir}/magiskboot" \
    "$PBRP_TOP_DIR/external/magisk-prebuilt/prebuilt/magiskboot_arm"; do
    if [ -f "$cand" ]; then
      magiskboot_bin="$cand"
      break
    fi
  done
  if [ -n "$magiskboot_bin" ]; then
    $CP -f "$magiskboot_bin" "$work_dir/magiskboot"
    chmod 755 "$work_dir/magiskboot"
  else
    echo -e "${RED}-- WARNING: magiskboot not found for ${arch_dir}${NC}"
  fi

  # 4. Copy keycheck if built
  for cand in \
    "$OUT/recovery/root/sbin/keycheck" \
    "$OUT/recovery/root/system/bin/keycheck"; do
    if [ -f "$cand" ]; then
      keycheck_bin="$cand"
      break
    fi
  done
  if [ -n "$keycheck_bin" ]; then
    $CP -f "$keycheck_bin" "$work_dir/META-INF/keycheck"
    chmod 755 "$work_dir/META-INF/keycheck"
  fi

  # 5. Copy recovery payload with its real partition filename
  $CP -p "$payload_src" "$work_dir/$payload_name"

  # 5b. Generate real-name flash-whole-image.{sh,bat}, optional
  #     vendor_ramdisk_recovery.cpio + flash-ramdisk.{sh,bat}, and INSTALL.txt
  local pb_mode="recovery"
  if [ "$pb_vb" = "true" ]; then
    pb_mode="vendor_boot"
  elif [ "$pb_ib" = "true" ]; then
    pb_mode="init_boot"
  elif [ "$pb_rab" = "true" ]; then
    pb_mode="recovery_as_boot"
  fi
  local host_mb=""
  if [ -x "$PBRP_TOP_DIR/vendor/recovery/tools/magiskboot" ]; then
    host_mb="$PBRP_TOP_DIR/vendor/recovery/tools/magiskboot"
  elif [ -x "$FOX_VENDOR_PATH/tools/magiskboot" ]; then
    host_mb="$FOX_VENDOR_PATH/tools/magiskboot"
  fi
  local has_kc="false"
  [ -n "$keycheck_bin" ] && has_kc="true"
  if [ -x "$PBRP_UTILS_DIR/build/gen_flash_extras.sh" ]; then
    "$PBRP_UTILS_DIR/build/gen_flash_extras.sh" \
      --work-dir "$work_dir" \
      --image "$RECOVERY_IMAGE" \
      --payload-name "$payload_name" \
      --mode "$pb_mode" \
      --ab "$pb_ab" \
      --vab "$pb_vab" \
      --header-version "${BOARD_BOOT_HEADER_VERSION:-}" \
      --host-magiskboot "$host_mb" \
      --device "$FOX_DEVICE" \
      --version "$PB_OUT_VER" \
      --build-type "$PB_OUT_TYPE" \
      --zip-name "$(basename "$ZIP_FILE")" \
      --has-keycheck "$has_kc"
  fi

  # 6. Create zip
  (cd "$work_dir" && zip -r "$ZIP_FILE" .)

  # 7. Sign zip with standard AOSP testkey via vendor/recovery signer if Java is available
  local java_bin=""
  if [ -n "$FOX_JAVA8_PATH" ] && [ -x "$FOX_JAVA8_PATH" ]; then
    java_bin="$FOX_JAVA8_PATH"
  elif [ -e "$FOX_VENDOR_PATH/signature/zipsigner-3.0.jar" ]; then
    java_bin="$(command -v java || true)"
  fi
  if [ -n "$java_bin" ] && [ -x "$java_bin" ] && [ -x "$FOX_VENDOR_PATH/signature/sign_zip.sh" ] && [ -f "$ZIP_FILE" ]; then
    if ! JAVA8="$java_bin" "$FOX_VENDOR_PATH/signature/sign_zip.sh" -z "$ZIP_FILE"; then
      [ -f "${ZIP_FILE}_unsigned" ] && [ ! -f "$ZIP_FILE" ] && mv -f "${ZIP_FILE}_unsigned" "$ZIP_FILE"
      echo -e "${RED}-- WARNING: zip signing failed; keeping unsigned PBRP zip${NC}"
    fi
  fi

  # 8. MD5 & cleanup
  (cd "$OUT" && md5sum "$(basename "$ZIP_FILE")" > "$ZIP_FILE.md5")
  rm -rf "$work_dir"
  echo "ZIP_FILE=$ZIP_FILE" > /tmp/oFox00.tmp
  echo "RECOVERY_IMAGE=$RECOVERY_IMAGE" >> /tmp/oFox00.tmp
  if [ -f "$RECOVERY_IMAGE.tar" ]; then
    echo "RECOVERY_ODIN=$RECOVERY_IMAGE.tar" >> /tmp/oFox00.tmp
  fi
}
'''

replacements = [
    (
        '   # stamp our identity in the prop\n   sed -i -e "s/$TARGET_PRODUCT/fox_$FOX_DEVICE/g" $DEFAULT_PROP',
        '   # PBRP REBORN: keep device product identity (pb_<device>) instead of rewriting to fox_<device>',
    ),
    (
        'FOX_OUT_NAME=OrangeFox-$FOX_BUILD-$FOX_DEVICE',
        'FOX_OUT_NAME=PBRP-"$PB_OUT_VER"-"$PB_OUT_TYPE"-"$FOX_DEVICE"',
    ),
    (
        'FOX_OUT_NAME=OrangeFox-"$FOX_BUILD"-"$FOX_BUILD_TYPE"-"$FOX_DEVICE"',
        'FOX_OUT_NAME=PBRP-"$PB_OUT_VER"-"$PB_OUT_TYPE"-"$FOX_DEVICE"',
    ),
    (
        'FOX_OUT_NAME=OrangeFox-"$FOX_BUILD"_"$FOX_VARIANT"-"$FOX_BUILD_TYPE"-"$FOX_DEVICE"',
        'FOX_OUT_NAME=PBRP-"$PB_OUT_VER"_"$FOX_VARIANT"-"$PB_OUT_TYPE"-"$FOX_DEVICE"',
    ),
    (
        '   # create update zip installer\n   if [ "$FOX_DISABLE_UPDATEZIP" != "1" ]; then\n      \tdo_create_update_zip',
        pbrp_zip_fn + '\n   # create PBRP update zip installer\n   if [ "$FOX_DISABLE_UPDATEZIP" != "1" ]; then\n      \tpbrp_create_update_zip',
    ),
    (
        'cat $FOX_VENDOR_PATH/Files/FoxBanner',
        'if [ -f "$PBRP_BANNER" ]; then cat "$PBRP_BANNER"; else echo "PitchBlack Recovery Project"; fi',
    ),
    (
        'Finished building OrangeFox',
        'Finished building PitchBlack Recovery Project',
    ),
    (
        'Building OrangeFox...',
        'Building PitchBlack Recovery Project...',
    ),
    (
        'Build OrangeFox: FATAL ERROR!',
        'Build PitchBlack Recovery Project: FATAL ERROR!',
    ),
    (
        'OrangeFox build: Fatal ERROR!',
        'PBRP build: Fatal ERROR!',
    ),
    (
        'You cannot build OrangeFox without patching',
        'You cannot build PitchBlack Recovery Project without patching',
    ),
    (
        'Your build system is not properly patched for OrangeFox.',
        'Your build system is not properly patched for PBRP.',
    ),
]

missing = []
for old, new in replacements:
    if old in text:
        text = text.replace(old, new)
    else:
        missing.append(old.splitlines()[0][:60])

if missing:
    sys.stderr.write(
        "PBRP vendor hook WARNING: unmatched upstream patterns: "
        + ", ".join(missing)
        + "\n"
    )

with open(dst_path, "w", encoding="utf-8", errors="surrogateescape") as f:
    f.write(text)
PY

chmod +x "$PATCHED_SCRIPT"

# Allow syntax/dry-run verification without executing upstream build steps.
if [ "${PBRP_VENDOR_HOOK_DRY_RUN:-0}" = "1" ]; then
    bash -n "$PATCHED_SCRIPT"
    echo "DRY_RUN_OK"
    exit 0
fi

bash "$PATCHED_SCRIPT" "$@"
