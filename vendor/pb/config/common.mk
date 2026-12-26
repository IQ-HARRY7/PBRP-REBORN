#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

PRODUCT_BRAND ?= pb

ifeq ($(PRODUCT_GMS_CLIENTID_BASE),)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.com.google.clientidbase=android-google
else
PRODUCT_PROPERTY_OVERRIDES += \
    ro.com.google.clientidbase=$(PRODUCT_GMS_CLIENTID_BASE)
endif

# General recovery properties (preserved from PBRP android-14.0)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.url.legal=http://www.google.com/intl/%s/mobile/android/basic/phone-legal.html \
    ro.com.android.wifi-watchlist=GoogleGuest \
    ro.setupwizard.enterprise_mode=1 \
    ro.build.selinux=1 \
    persist.sys.disable_rescue=true

# Tethering - allow without requiring a provisioning app
PRODUCT_PROPERTY_OVERRIDES += \
    net.tethering.noprovisioning=true

# Offline-safe maintainer lookup (never blocks or fetches on envsetup)
CODE ?= $(PB_CODE)
ifeq ($(CODE),)
  CODE := $(PB_BUILD_DEVICE)
endif
MAINTAINER ?= $(shell if [ -f vendor/utils/pb_devices.py ] && [ -n "$(TARGET_VENDOR)" ] && [ -n "$(CODE)" ]; then python3 vendor/utils/pb_devices.py verify "$(TARGET_VENDOR)" "$(CODE)" true 2>/dev/null || echo "Unofficial"; else echo "Unofficial"; fi)

TW_THEME ?= portrait_hdpi

# PBRP specific build flag defaults (can be overridden by device tree)
PB_DISABLE_DEFAULT_DM_VERITY ?= true
PB_DISABLE_DEFAULT_TREBLE_COMP ?= true

PRODUCT_PACKAGES += \
    zip \
    keycheck

# Keep TWRP override property list intact (TW_* semantics unchanged)
TW_OVERRIDE_SYSTEM_PROPS += "ro.bootimage.build.fingerprint;\
    ro.build.fingerprint;\
    ro.build.description;\
    ro.vendor.build.fingerprint;\
    ro.system.build.date;\
    ro.system.build.date.utc;\
    ro.system.build.version.incremental;\
    ro.system.build.fingerprint;\
    ro.build.ab_update;\
    ro.build.version.sdk;\
    ro.build.date;\
    ro.build.date.utc"

# Preserve recovery key trust from vendor/twrp when present
ifneq ($(wildcard vendor/twrp/build/target/product/security/lineage.x509.pem),)
PRODUCT_EXTRA_RECOVERY_KEYS += \
    vendor/twrp/build/target/product/security/lineage
endif

# Additional packages
-include vendor/pb/config/packages.mk

# Versioning
-include vendor/pb/config/version.mk
