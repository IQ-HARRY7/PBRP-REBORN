#
# Copyright (C) 2026 PBRP REBORN Contributors
# Licensed under the GPL-3.0-or-later; see vendor/utils/LICENSE.
#
# Offline-safe envsetup hook for PBRP vendor_utils.
# The legacy android-14.0 script ran an unconditional `curl` into
# /tmp/pb_devices.json on every shell setup; pb_devices.py now reads the
# local vendor/utils/pb_devices.json by default.
