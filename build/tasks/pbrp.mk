#
# Copyright (C) 2018-2026 PitchBlack Recovery Project
# Copyright (C) 2026 PBRP REBORN Contributors
#
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#

WORK_PATH := $(OUT_DIR)/target/product/$(TARGET_DEVICE)/zip
TARGET_DIR := $(OUT_DIR)/target/product/$(TARGET_DEVICE)
BUILD_TOP := $(TOP)
PB_VENDOR := vendor/utils

# --- Version Extraction ---
PB_VER_FROM_HEADER := $(shell grep -m1 'define PB_MAIN_VERSION' $(BUILD_TOP)/bootable/recovery/variables.h 2>/dev/null | awk -F '"' '{print $$2}')
PB_VER_FROM_BRANDING := $(shell grep -m1 'PB_MAIN_VERSION' $(BUILD_TOP)/bootable/recovery/pbrp_branding.mk 2>/dev/null | awk -F '[:?]?=' '{gsub(/[ "]/,"",$$2); print $$2}')
VERSION := $(if $(PB_VER_FROM_HEADER),$(PB_VER_FROM_HEADER),$(if $(PB_VER_FROM_BRANDING),$(PB_VER_FROM_BRANDING),4.0))

# --- Official Status Check (offline-safe) ---
ifeq ($(PB_OFFICIAL),true)
    PB_BUILD_TYPE := OFFICIAL
    ifneq ($(shell python3 $(BUILD_TOP)/$(PB_VENDOR)/pb_devices.py verify all $(TARGET_DEVICE) > /dev/null 2>&1; echo $$?),0)
        $(error Device $(TARGET_DEVICE) is not listed as official in $(PB_VENDOR)/pb_devices.json)
    endif
else ifeq ($(BETA_BUILD),true)
    PB_BUILD_TYPE := BETA
    ifneq ($(shell python3 $(BUILD_TOP)/$(PB_VENDOR)/pb_devices.py verify all $(TARGET_DEVICE) > /dev/null 2>&1; echo $$?),0)
        $(error Device $(TARGET_DEVICE) is not listed as official in $(PB_VENDOR)/pb_devices.json)
    endif
else
    PB_BUILD_TYPE := UNOFFICIAL
endif

ZIP_NAME := PBRP-$(TARGET_DEVICE)-$(VERSION)-$(shell date -u +%Y%m%d-%H%M)-$(PB_BUILD_TYPE).zip
KEYCHECK := $(firstword $(wildcard $(TARGET_DIR)/recovery/root/sbin/keycheck $(TARGET_DIR)/recovery/root/system/bin/keycheck))
PB_MAGISKBOOT_ARCH := $(if $(filter arm64,$(TARGET_ARCH)),arm64,arm)
MAGISKBOOT_BIN := $(firstword $(wildcard \
    $(BUILD_TOP)/vendor/recovery/prebuilt/$(PB_MAGISKBOOT_ARCH)/magiskboot_updated \
    $(BUILD_TOP)/vendor/recovery/prebuilt/$(PB_MAGISKBOOT_ARCH)/magiskboot \
    $(BUILD_TOP)/external/magisk-prebuilt/prebuilt/magiskboot_arm))

# --- Partitioning Logic ---
ifeq ($(AB_OTA_UPDATER),true)
    AB := true
else ifeq ($(PRODUCT_VIRTUAL_AB_OTA),true)
    AB := true
else
    AB := false
endif

# --- Determine Image Type & Source (Android 16+ layout aware) ---
# 1. init_boot Recovery (Android 13-16 GKI devices with recovery ramdisk in init_boot)
ifeq ($(BOARD_USES_INIT_BOOT_IMAGE),true)
    ifeq ($(BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT),true)
        RECOVERY_AS_BOOT := false
        VENDOR_BOOT_RECOVERY := true
        INIT_BOOT_RECOVERY := false
        RECOVERYPATH := $(TARGET_DIR)/vendor_boot.img
        pbrpimage := $(INSTALLED_VENDOR_BOOTIMAGE_TARGET) $(RECOVERY_RESOURCE_ZIP)
    else
        RECOVERY_AS_BOOT := false
        VENDOR_BOOT_RECOVERY := false
        INIT_BOOT_RECOVERY := true
        RECOVERYPATH := $(TARGET_DIR)/init_boot.img
        pbrpimage := $(INSTALLED_INIT_BOOTIMAGE_TARGET) $(RECOVERY_RESOURCE_ZIP)
    endif
# 2. Recovery as Boot
else ifeq ($(BOARD_USES_RECOVERY_AS_BOOT),true)
    RECOVERY_AS_BOOT := true
    VENDOR_BOOT_RECOVERY := false
    INIT_BOOT_RECOVERY := false
    RECOVERYPATH := $(TARGET_DIR)/ramdisk-recovery.cpio
    pbrpimage := $(INSTALLED_BOOTIMAGE_TARGET) $(RECOVERY_RESOURCE_ZIP)
# 3. Vendor Boot
else ifeq ($(BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT),true)
    RECOVERY_AS_BOOT := false
    VENDOR_BOOT_RECOVERY := true
    INIT_BOOT_RECOVERY := false
    RECOVERYPATH := $(TARGET_DIR)/vendor_boot.img
    pbrpimage := $(INSTALLED_VENDOR_BOOTIMAGE_TARGET) $(RECOVERY_RESOURCE_ZIP)
else ifeq ($(BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT),true)
    RECOVERY_AS_BOOT := false
    VENDOR_BOOT_RECOVERY := true
    INIT_BOOT_RECOVERY := false
    RECOVERYPATH := $(TARGET_DIR)/vendor_boot.img
    pbrpimage := $(INSTALLED_VENDOR_BOOTIMAGE_TARGET) $(RECOVERY_RESOURCE_ZIP)
# 4. Traditional Recovery (A-only or A/B with dedicated recovery partition)
else
    RECOVERYPATH := $(TARGET_DIR)/recovery.img
    RECOVERY_AS_BOOT := false
    VENDOR_BOOT_RECOVERY := false
    INIT_BOOT_RECOVERY := false
    pbrpimage := $(INSTALLED_RECOVERYIMAGE_TARGET) $(RECOVERY_RESOURCE_ZIP)
endif

# --- PBRP Post-Build Branding Hook ---
# Override OrangeFox's FOX_VENDOR recipe variable (expanded lazily in
# build/make/core/Makefile) so mka recoveryimage/bootimage/vendorbootimage
# emit the PBRP banner and PBRP-<ver>-<type>-<device>.{img,zip} filenames
# while keeping vendor/recovery prebuilts and tooling untouched under the hood.
ifneq ($(NOT_ORANGEFOX),1)
    ifneq ($(FOX_VENDOR),)
        ifneq ($(wildcard vendor/recovery/OrangeFox_A16.sh),)
            FOX_VENDOR := vendor/utils/build/pbrp_vendor_hook.sh
        endif
    endif
endif

# --- Main Build Task ---
PB_KEYCHECK_DEP := $(if $(filter keycheck,$(PRODUCT_PACKAGES)),keycheck)
.PHONY: pbrp
pbrp: $(pbrpimage) $(PB_KEYCHECK_DEP)
	$(hide) echo "----------------------------------------------"
	$(hide) echo "Building PBRP Zip for $(TARGET_DEVICE)..."
	$(hide) echo "Mode: AB=$(AB) | RecAsBoot=$(RECOVERY_AS_BOOT) | VendorBoot=$(VENDOR_BOOT_RECOVERY) | InitBoot=$(INIT_BOOT_RECOVERY)"
	$(hide) rm -f $(TARGET_DIR)/PBRP-*.zip
	$(hide) rm -rf $(WORK_PATH) && mkdir -p $(WORK_PATH)
	$(hide) if [ -d "$(BUILD_TOP)/$(PB_VENDOR)/PBRP" ]; then cp -a "$(BUILD_TOP)/$(PB_VENDOR)/PBRP" "$(WORK_PATH)/"; fi
	$(hide) mkdir -p $(WORK_PATH)/META-INF/com/google/android
	$(hide) cp -a $(BUILD_TOP)/$(PB_VENDOR)/updater/update-* $(WORK_PATH)/META-INF/com/google/android/
	$(hide) chmod 755 $(WORK_PATH)/META-INF/com/google/android/update-binary
	$(hide) sed -i "s/{version}/v$(VERSION)/g" $(WORK_PATH)/META-INF/com/google/android/update-binary
	$(hide) sed -i "s/IS_AB=false/IS_AB=$(AB)/" $(WORK_PATH)/META-INF/com/google/android/update-binary
	$(hide) sed -i "s/IS_RECOVERY_AS_BOOT=false/IS_RECOVERY_AS_BOOT=$(RECOVERY_AS_BOOT)/" $(WORK_PATH)/META-INF/com/google/android/update-binary
	$(hide) sed -i "s/IS_VENDOR_BOOT=false/IS_VENDOR_BOOT=$(VENDOR_BOOT_RECOVERY)/" $(WORK_PATH)/META-INF/com/google/android/update-binary
	$(hide) sed -i "s/IS_INIT_BOOT=false/IS_INIT_BOOT=$(INIT_BOOT_RECOVERY)/" $(WORK_PATH)/META-INF/com/google/android/update-binary
	$(hide) if [ -n "$(MAGISKBOOT_BIN)" ] && [ -f "$(MAGISKBOOT_BIN)" ]; then cp -f "$(MAGISKBOOT_BIN)" "$(WORK_PATH)/magiskboot" && chmod 755 "$(WORK_PATH)/magiskboot"; else echo "WARNING: magiskboot binary not found; boot/vendor_boot/init_boot patching requires magiskboot"; fi
	$(hide) if [ -n "$(KEYCHECK)" ] && [ -f "$(KEYCHECK)" ]; then cp -f "$(KEYCHECK)" "$(WORK_PATH)/META-INF/"; fi
	$(hide) cp -f "$(RECOVERYPATH)" "$(WORK_PATH)/"
	$(hide) PB_MODE="recovery"; \
		if [ "$(VENDOR_BOOT_RECOVERY)" = "true" ]; then PB_MODE="vendor_boot"; \
		elif [ "$(INIT_BOOT_RECOVERY)" = "true" ]; then PB_MODE="init_boot"; \
		elif [ "$(RECOVERY_AS_BOOT)" = "true" ]; then PB_MODE="recovery_as_boot"; fi; \
		HAS_KC="false"; [ -n "$(KEYCHECK)" ] && [ -f "$(KEYCHECK)" ] && HAS_KC="true"; \
		HOST_MB=""; [ -x "$(BUILD_TOP)/vendor/recovery/tools/magiskboot" ] && HOST_MB="$(BUILD_TOP)/vendor/recovery/tools/magiskboot"; \
		if [ -x "$(BUILD_TOP)/$(PB_VENDOR)/build/gen_flash_extras.sh" ]; then \
			"$(BUILD_TOP)/$(PB_VENDOR)/build/gen_flash_extras.sh" \
				--work-dir "$(WORK_PATH)" \
				--image "$(RECOVERYPATH)" \
				--payload-name "$$(basename "$(RECOVERYPATH)")" \
				--mode "$$PB_MODE" \
				--ab "$(AB)" \
				--header-version "$(BOARD_BOOT_HEADER_VERSION)" \
				--host-magiskboot "$$HOST_MB" \
				--device "$(TARGET_DEVICE)" \
				--version "$(VERSION)" \
				--build-type "$(PB_BUILD_TYPE)" \
				--zip-name "$(ZIP_NAME)" \
				--has-keycheck "$$HAS_KC"; \
		fi
	$(hide) cd $(WORK_PATH) && zip -r "$(ZIP_NAME)" .
	$(hide) mv "$(WORK_PATH)/$(ZIP_NAME)" "$(TARGET_DIR)/"
	$(hide) if [ -f "$(BUILD_TOP)/$(PB_VENDOR)/.pb.1" ]; then cat "$(BUILD_TOP)/$(PB_VENDOR)/.pb.1"; fi
	@echo "----------------------------------------------"
	@printf "Build Type:     %s\n" "$(PB_BUILD_TYPE)"
	@printf "Recovery Image: %s\n" "$(RECOVERYPATH)"
	@printf "Size:           %s\n" "$$(du -h $(RECOVERYPATH) | awk '{print $$1}')"
	@printf "Flashable Zip:  %s\n" "$(TARGET_DIR)/$(ZIP_NAME)"
	@printf "Size:           %s\n" "$$(du -h $(TARGET_DIR)/$(ZIP_NAME) | awk '{print $$1}')"
	@echo "----------------------------------------------"
