#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/pb/LICENSE.
#

# Legacy PBRP ROM-OTA symlink/checksum target (cookies), ported from vendor_pb pb-14.0.
# NOTE: For recovery flashable ZIPs, use `mka pbrp` (vendor/utils/build/tasks/pbrp.mk).
# Guarded so recovery-only products without PB_ROM_VERSION do not emit `pb-.zip`.
# Fixes the android-14.0 empty `$(shell md5sum)` invocation bug.

PB_EFFECTIVE_ROM_VERSION := $(if $(PB_ROM_VERSION),$(PB_ROM_VERSION),$(TARGET_DEVICE))
PB_TARGET_PACKAGE := $(PRODUCT_OUT)/pb-$(PB_EFFECTIVE_ROM_VERSION).zip

.PHONY: cookies
cookies: $(INTERNAL_OTA_PACKAGE_TARGET)
	$(hide) if [ -z "$(INTERNAL_OTA_PACKAGE_TARGET)" ] || [ ! -f "$(INTERNAL_OTA_PACKAGE_TARGET)" ]; then \
		echo "ERROR: cookies requires a full ROM OTA target (INTERNAL_OTA_PACKAGE_TARGET); for recovery ZIP use 'mka pbrp'." >&2; \
		exit 1; \
	fi
	$(hide) ln -f "$(INTERNAL_OTA_PACKAGE_TARGET)" "$(PB_TARGET_PACKAGE)"
	$(hide) md5sum "$(PB_TARGET_PACKAGE)" | sed "s|$(PRODUCT_OUT)/||" > "$(PB_TARGET_PACKAGE).md5sum"
	@echo "Package complete: $(PB_TARGET_PACKAGE)" >&2
