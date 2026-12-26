#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# This file is part of PitchBlack Recovery Project (PBRP).
#
# PBRP is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# PBRP is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with PBRP.  If not, see <https://www.gnu.org/licenses/>.
#

# PBRP BoardConfig wrapper for Android 16+ (OrangeFox fox_16.0 foundation)
#
# Note: build/make/core/config.mk unconditionally includes
# vendor/twrp/config/BoardConfigTWRP.mk (which includes BoardConfigKernel.mk
# and BoardConfigSoong.mk and creates/resets twrpVarsPlugin) AFTER the device
# BoardConfig. Do NOT re-include vendor/twrp/config/BoardConfig*.mk here, or
# twrpVarsPlugin will be reset on the second inclusion.
# PBRP Soong exports are injected after BoardConfigTWRP.mk by
# vendor/pb/config/pbrp_soong_config.mk (via patches/build_make/0001-pbrp-build-hooks.patch).

-include vendor/pb/config/pbrp_vars_compat.mk
include vendor/pb/sepolicy/sepolicy.mk

ifeq ($(BOARD_USES_RECOVERY_AS_BOOT),true)
    ifneq ($(TW_NO_FASTBOOT_BOOT),true)
        ifeq (true,$(BUILDING_VENDOR_BOOT_IMAGE))
            GENERIC_KERNEL_CMDLINE += twrpfastboot=1
        else
            INTERNAL_KERNEL_CMDLINE += twrpfastboot=1
        endif
    endif
endif
