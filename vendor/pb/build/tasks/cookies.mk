#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# Legacy PBRP OTA symlink/checksum target (cookies), ported from vendor_pb pb-14.0
# Fixes the android-14.0 empty `$(shell md5sum)` invocation bug.

PB_TARGET_PACKAGE := $(PRODUCT_OUT)/pb-$(PB_ROM_VERSION).zip

.PHONY: cookies
cookies: $(INTERNAL_OTA_PACKAGE_TARGET)
	$(hide) ln -f "$(INTERNAL_OTA_PACKAGE_TARGET)" "$(PB_TARGET_PACKAGE)"
	$(hide) md5sum "$(PB_TARGET_PACKAGE)" | sed "s|$(PRODUCT_OUT)/||" > "$(PB_TARGET_PACKAGE).md5sum"
	@echo "Package complete: $(PB_TARGET_PACKAGE)" >&2
