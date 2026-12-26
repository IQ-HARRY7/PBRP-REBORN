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
# Keeps vendor/twrp unmodified while layering PBRP's compatibility bridge,
# Soong configuration, and recovery SELinux policy.

-include vendor/pb/config/pbrp_vars_compat.mk
include vendor/twrp/config/BoardConfigKernel.mk
include vendor/pb/config/BoardConfigSoong.mk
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
