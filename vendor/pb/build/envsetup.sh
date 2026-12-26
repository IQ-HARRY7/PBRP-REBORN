#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#
# PBRP shell helpers (sourced from vendor/pb/vendorsetup.sh when present).
# Delegates core TWRP/OrangeFox envsetup functions (mka, cout, repopick, etc.)
# to vendor/twrp/build/envsetup.sh rather than duplicating them.

function __print_pb_functions_help() {
cat <<'EOF'
Additional PBRP functions:
- breakfast <dev> [variant]: Select pb_<dev>-<release>-<variant> or twrp_<dev> lunch target.
- cout:                      Change directory to $OUT (when defined by vendor/twrp).
- mka:                       Build using all processors (from vendor/twrp/build/envsetup.sh).
- pushboot:                  Push a boot/recovery image from $OUT to the device.
- repopick:                  Fetch changes from Gerrit (vendor/twrp/build/tools/repopick.py).
EOF
}

function breakfast() {
    local target="${1:-}"
    local variant="${2:-userdebug}"
    local top="${ANDROID_BUILD_TOP:-$(gettop)}"
    local aosp_target_release="bp2a"
    if [[ -f "${top}/vendor/twrp/vars/aosp_target_release" ]]; then
        source "${top}/vendor/twrp/vars/aosp_target_release"
    fi
    CUSTOM_DEVICES_ONLY="true"
    unset LUNCH_MENU_CHOICES
    add_lunch_combo full-eng
    local f
    for f in "${top}"/device/*/*/vendorsetup.sh; do
        [[ -f "$f" ]] || continue
        echo "including $f"
        . "$f"
    done

    if [[ -z "$target" ]]; then
        lunch
        return $?
    fi
    if [[ "$target" == *-* ]]; then
        lunch "${target}"
    else
        lunch "pb_${target}-${aosp_target_release}-${variant}" || lunch "twrp_${target}-${aosp_target_release}-${variant}"
    fi
}

alias bib=breakfast

function pushboot() {
    local img="${1:-}"
    if [[ -z "$img" ]]; then
        echo "Usage: pushboot <image-path-relative-to-OUT>" >&2
        return 1
    fi
    if [[ -z "${OUT:-}" || ! -f "${OUT}/${img}" ]]; then
        echo "File not found: ${OUT:-<unset>}/${img}" >&2
        return 1
    fi
    adb push "${OUT}/${img}" "/tmp/$(basename "$img")"
}
