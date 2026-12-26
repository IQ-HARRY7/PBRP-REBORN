#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# Build fingerprint override (ported from vendor_pb pb-14.0)
ifneq ($(BUILD_FINGERPRINT),)
ADDITIONAL_BUILD_PROPERTIES += \
    ro.build.fingerprint=$(BUILD_FINGERPRINT)
endif
