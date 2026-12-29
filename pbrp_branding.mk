#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# PBRP branding & build-flag layer included from bootable/recovery/orangefox.mk
# via a minimal 3-line hook (see pbrp/patches/bootable_recovery/).
#
# 1. Translates PB_* build variables to FOX_* / OF_* before orangefox.mk
#    evaluates them, without renaming TW_* variables.
# 2. Exposes PBRP identity macros for Heart of PBRP (pbfun.cpp / pb_compat.hpp).

-include vendor/pb/config/pbrp_vars_compat.mk

PB_MAIN_VERSION ?= 4.0
LOCAL_CFLAGS += -DPB_MAIN_VERSION='"$(PB_MAIN_VERSION)"'

ifeq ($(PB_OFFICIAL),true)
    LOCAL_CFLAGS += -DPB_MAIN_BUILD='"-OFFICIAL"'
else ifeq ($(BETA_BUILD),true)
    LOCAL_CFLAGS += -DPB_MAIN_BUILD='"-BETA"'
else
    LOCAL_CFLAGS += -DPB_MAIN_BUILD='"-UNOFFICIAL"'
endif

PB_EFFECTIVE_DEVICE := $(if $(PB_DEVICE_MODEL),$(PB_DEVICE_MODEL),$(if $(PB_BUILD_DEVICE),$(PB_BUILD_DEVICE),$(patsubst twrp_%,%,$(patsubst pb_%,%,$(TARGET_PRODUCT)))))
LOCAL_CFLAGS += -DPB_DEVICE_MODEL='"$(PB_EFFECTIVE_DEVICE)"'
LOCAL_CFLAGS += -DPB_BUILD_DATE='"$(shell date -u +%d/%m/%Y)"'

ifneq ($(PB_MAINTAINER),)
    LOCAL_CFLAGS += -DMTAINER='"$(PB_MAINTAINER)"'
else ifneq ($(MAINTAINER),)
    LOCAL_CFLAGS += -DMTAINER='"$(MAINTAINER)"'
else
    LOCAL_CFLAGS += -DMTAINER='"Unofficial"'
endif

ifeq ($(PB_FORCE_DD_FLASH),true)
    LOCAL_CFLAGS += -DPB_FORCE_DD_FLASH=1
endif

ifeq ($(PB_DISABLE_DEFAULT_TREBLE_COMP),true)
    LOCAL_CFLAGS += -DPB_DISABLE_DEFAULT_TREBLE_COMP=1
endif

# Fixes legacy android-14.0 typo (PB_TORCH_BRIGHTNESS_MAX -> PB_TORCH_MAX_BRIGHTNESS)
# and strips optional surrounding quotes so both quoted and unquoted BoardConfig
# values work without producing ""/path"" in C/C++.
_pb_torch_max_clean := $(strip $(subst ",,$(subst ',,$(PB_TORCH_MAX_BRIGHTNESS))))
ifneq ($(_pb_torch_max_clean),)
    LOCAL_CFLAGS += -DPB_MAX_BRIGHT_VALUE=$(_pb_torch_max_clean)
endif

_pb_torch_path_clean := $(strip $(subst ",,$(subst ',,$(PB_TORCH_PATH))))
ifneq ($(_pb_torch_path_clean),)
    LOCAL_CFLAGS += -DPB_TORCH_PATH='"$(_pb_torch_path_clean)"'
endif
