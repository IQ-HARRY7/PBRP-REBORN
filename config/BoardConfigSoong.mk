#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# PBRP Soong configuration entrypoint (Android 16+ / OrangeFox fox_16.0).
#
# Historically vendor_pb created a separate "pbVarsPlugin" namespace, which no
# Android 16 / FoxUiEngine Go plugin reads (all recovery *_defaults.go call
# ctx.Config().VendorConfig("twrpVarsPlugin")).
#
# To avoid double-including vendor/twrp/config/BoardConfigSoong.mk (which
# resets SOONG_CONFIG_twrpVarsPlugin :=), all PBRP variables are exported into
# twrpVarsPlugin by vendor/pb/config/pbrp_soong_config.mk, hooked right after
# vendor/twrp/config/BoardConfigTWRP.mk in build/make/core/config.mk via
# patches/build_make/0001-pbrp-build-hooks.patch.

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
