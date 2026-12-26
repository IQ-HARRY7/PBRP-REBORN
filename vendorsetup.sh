#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# PBRP 16.0 envsetup helpers.
# NOTE: Legacy android-14.0 CTS file mutation hack has been intentionally
# removed from automatic sourcing; it mutates the shared cts/ git tree and is
# not needed in the OrangeFox fox_16.0 baseline (which owns cts/ directly).

if [ -f "vendor/pb/build/envsetup.sh" ]; then
    . "vendor/pb/build/envsetup.sh"
fi

if [ -f "vendor/twrp/build/tools/repopick.py" ]; then
    alias twrppick='python3 ./vendor/twrp/build/tools/repopick.py -g https://gerrit.twrp.me'
fi

# Mirror PB_BUILD_DEVICE -> FOX_BUILD_DEVICE if the user uses the PBRP variable.
if [ -n "${PB_BUILD_DEVICE:-}" ] && [ -z "${FOX_BUILD_DEVICE:-}" ]; then
    export FOX_BUILD_DEVICE="$PB_BUILD_DEVICE"
fi
