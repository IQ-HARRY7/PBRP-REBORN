#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# Versioning of PBRP REBORN (Android 16+)

PB_MAIN_VERSION ?= 4.0

ifndef PB_BUILD_TYPE
  ifeq ($(PB_OFFICIAL),true)
    PB_BUILD_TYPE := OFFICIAL
  else ifeq ($(BETA_BUILD),true)
    PB_BUILD_TYPE := BETA
  else ifdef ROM_BUILDTYPE
    PB_BUILD_TYPE := $(ROM_BUILDTYPE)
  else
    PB_BUILD_TYPE := UNOFFICIAL
  endif
endif

# Support both pb_<device> and twrp_<device> product prefixes cleanly
TARGET_PRODUCT_SHORT := $(patsubst pb_%,%,$(TARGET_PRODUCT))
TARGET_PRODUCT_SHORT := $(patsubst twrp_%,%,$(TARGET_PRODUCT_SHORT))

BUILD_DATE_STR := $(shell date -u +%Y%m%d)
BUILD_TIME_STR := $(shell date -u +%Y%m%d.%H:%M)

ifdef BUILDTYPE_RELEASE
    PB_ROM_VERSION := $(PLATFORM_VERSION)-$(TARGET_PRODUCT_SHORT)
else
    PB_ROM_VERSION := $(PLATFORM_VERSION)-$(BUILD_DATE_STR)-$(TARGET_PRODUCT_SHORT)-$(PB_BUILD_TYPE)
endif

# Backward compatibility with legacy ROM_VERSION consumers
ROM_VERSION ?= $(PB_ROM_VERSION)

PRODUCT_PROPERTY_OVERRIDES += \
    ro.modversion=PBRP-$(PB_MAIN_VERSION)-$(PB_ROM_VERSION) \
    ro.pb.version=$(PB_MAIN_VERSION)-$(PB_ROM_VERSION) \
    ro.pb.build.type=$(PB_BUILD_TYPE)

PB_FINGERPRINT := PBRP/$(PLATFORM_VERSION)/$(TARGET_PRODUCT_SHORT)/$(BUILD_TIME_STR)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.pb.fingerprint=$(PB_FINGERPRINT)
