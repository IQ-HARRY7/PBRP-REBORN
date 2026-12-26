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
 */

#ifndef PBRP_PBFUN_HPP_
#define PBRP_PBFUN_HPP_

#include <cstddef>

namespace PBFunc {

// Patch AVB footer magic bytes ("AVBf" -> "AVBe") in a regular file or block
// device to disable AVB footer verification.
//
// Returns:
//   0  - At least one "AVBf" magic occurrence was patched to "AVBe".
//   1  - File opened and scanned successfully, no "AVBf" magic found.
//  -1  - I/O, stat, ioctl, or mmap error (errno preserved where applicable).
int patchAVB(const char* image);

// In-memory variant exposed for deterministic unit testing and reuse.
// Returns number of occurrences patched.
std::size_t patchAVBBuffer(unsigned char* data, std::size_t size);

}  // namespace PBFunc

#endif  // PBRP_PBFUN_HPP_
