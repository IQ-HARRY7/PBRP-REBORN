#
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# PBRP Soong build-var bridge (Android 16 / fox_16.0).
#
# Must be included from build/make/core/config.mk AFTER
# vendor/twrp/config/BoardConfigTWRP.mk and BEFORE
# vendor/recovery/orangefox_soong_config.mk so PB_* values set in a device
# tree .mk propagate cleanly into OF_* / FOX_* and then into twrpVarsPlugin.

-include vendor/pb/config/pbrp_vars_compat.mk

# Export PBRP-specific flags used by Soong modules into twrpVarsPlugin too
# (only names not already exported by orangefox_soong_config.mk).
ifneq ($(filter twrpVarsPlugin,$(SOONG_CONFIG_NAMESPACES)),)
$(call add_soong_config_var,twrpVarsPlugin,\
    PB_BUILD_TYPE \
    PB_LANDSCAPE_MODE \
    PB_TORCH_PATH \
    PB_TORCH_MAX_BRIGHTNESS)
endif
