#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# Bridge PBRP-specific variables into Soong WITHOUT altering TW_* semantics
# or breaking OrangeFox's twrpVarsPlugin / twrpGlobalVars namespaces.

PB_EXPORT_TO_SOONG := \
    PB_TORCH_PATH \
    PB_TORCH_MAX_BRIGHTNESS \
    PB_BUILD_TYPE \
    PB_BUILD_DEVICE \
    PB_OFFICIAL \
    PB_ENABLE_TREBLE_CHECK \
    PB_DISABLE_DEFAULT_TREBLE_COMP \
    PB_DISABLE_DEFAULT_DM_VERITY \
    PB_FORCE_DD_FLASH \
    PB_LANDSCAPE_MODE

SOONG_CONFIG_NAMESPACES += pbVarsPlugin
SOONG_CONFIG_pbVarsPlugin :=

define pb_add_soong_var
  SOONG_CONFIG_pbVarsPlugin += $(1)
  SOONG_CONFIG_pbVarsPlugin_$(1) := $($(1))
endef

$(foreach v,$(PB_EXPORT_TO_SOONG),$(eval $(call pb_add_soong_var,$(v))))

# Delegate standard TWRP Soong variables (TW_*, recovery_*, etc.) untouched
# to the upstream OrangeFox/TWRP BoardConfigSoong.mk when present.
ifneq ($(wildcard vendor/twrp/config/BoardConfigSoong.mk),)
include vendor/twrp/config/BoardConfigSoong.mk
endif
