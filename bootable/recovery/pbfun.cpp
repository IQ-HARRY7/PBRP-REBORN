/*
 * Copyright (C) 2018-2026 PitchBlack Recovery Project
 * Copyright (C) 2026 PBRP REBORN Contributors
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modernized from PitchBlackRecoveryProject/android_bootable_recovery
 * (branch: android-14.0 @ 4ea56986534da92b29c73ea1907e10e3c0d5ef50, pbfun.cpp).
 * Fixes legacy android-14.0 defects:
 *   - Replaced broken str2hex()/hex2byte() conversion loop with exact byte constants.
 *   - Fixed mmap failure check (MAP_FAILED instead of nullptr).
 *   - Added fd, fstat, ioctl, and filesize < magic_size bounds checks.
 *   - Removed exit(1) inside library helper so callers handle errors cleanly.
 *   - Removed mismatched new[]/delete allocations altogether.
 */

#include "pbfun.hpp"

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fcntl.h>
#include <linux/fs.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <unistd.h>

namespace {

constexpr unsigned char kAvbMagic[4] = {'A', 'V', 'B', 'f'};
constexpr unsigned char kAvbMagicPatched[4] = {'A', 'V', 'B', 'e'};
constexpr std::size_t kAvbMagicLen = sizeof(kAvbMagic);

}  // namespace

namespace PBFunc {

std::size_t patchAVBBuffer(unsigned char* data, std::size_t size) {
    if (data == nullptr || size < kAvbMagicLen) {
        return 0;
    }

    std::size_t count = 0;
    const std::size_t limit = size - kAvbMagicLen;
    for (std::size_t i = 0; i <= limit; ) {
        if (std::memcmp(data + i, kAvbMagic, kAvbMagicLen) == 0) {
            std::memcpy(data + i, kAvbMagicPatched, kAvbMagicLen);
            ++count;
            i += kAvbMagicLen;
        } else {
            ++i;
        }
    }
    return count;
}

int patchAVB(const char* image) {
    if (image == nullptr || image[0] == '\0') {
        std::fprintf(stderr, "PBFunc::patchAVB: empty image path\n");
        return -1;
    }

    const int fd = open(image, O_RDWR | O_CLOEXEC);
    if (fd < 0) {
        std::fprintf(stderr, "PBFunc::patchAVB: failed to open %s\n", image);
        return -1;
    }

    struct stat st {};
    if (fstat(fd, &st) != 0) {
        std::fprintf(stderr, "PBFunc::patchAVB: fstat failed for %s\n", image);
        close(fd);
        return -1;
    }

    uint64_t filesize = 0;
    if (S_ISBLK(st.st_mode)) {
        if (ioctl(fd, BLKGETSIZE64, &filesize) != 0) {
            std::fprintf(stderr, "PBFunc::patchAVB: BLKGETSIZE64 failed for %s\n", image);
            close(fd);
            return -1;
        }
    } else if (st.st_size > 0) {
        filesize = static_cast<uint64_t>(st.st_size);
    }

    if (filesize < kAvbMagicLen) {
        close(fd);
        return 1;  // No AVB magic can fit in a file smaller than 4 bytes.
    }

    void* mapped = mmap(nullptr, static_cast<std::size_t>(filesize),
                        PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    close(fd);

    if (mapped == MAP_FAILED) {
        std::fprintf(stderr, "PBFunc::patchAVB: mmap failed for %s\n", image);
        return -1;
    }

    auto* bytes = static_cast<unsigned char*>(mapped);
    const std::size_t patched_count =
        patchAVBBuffer(bytes, static_cast<std::size_t>(filesize));

    if (patched_count > 0) {
        msync(mapped, static_cast<std::size_t>(filesize), MS_SYNC);
    }
    munmap(mapped, static_cast<std::size_t>(filesize));

    return (patched_count > 0) ? 0 : 1;
}

}  // namespace PBFunc
