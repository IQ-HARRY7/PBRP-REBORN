/*
 * Copyright (C) 2026 PBRP REBORN Contributors
 * Licensed under the Apache License, Version 2.0.
 *
 * Host-executable unit tests for modernized Heart of PBRP (pbfun.cpp).
 */

#include <cassert>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <string>
#include <unistd.h>
#include <vector>

#include "../pbrp/recovery_layer/pbfun.hpp"

static void test_buffer_patching() {
    // Single occurrence
    std::string buf1 = "header____AVBf____footer";
    assert(PBFunc::patchAVBBuffer(
               reinterpret_cast<unsigned char*>(&buf1[0]), buf1.size()) == 1);
    assert(buf1 == "header____AVBe____footer");

    // Multiple occurrences including boundary at start and end
    std::string buf2 = "AVBf__AVBf__AVBe__AVBf";
    assert(PBFunc::patchAVBBuffer(
               reinterpret_cast<unsigned char*>(&buf2[0]), buf2.size()) == 3);
    assert(buf2 == "AVBe__AVBe__AVBe__AVBe");

    // No occurrence
    std::string buf3 = "no avb footer here";
    assert(PBFunc::patchAVBBuffer(
               reinterpret_cast<unsigned char*>(&buf3[0]), buf3.size()) == 0);
    assert(buf3 == "no avb footer here");

    // Edge cases: empty, null, smaller than 4 bytes
    unsigned char tiny[3] = {'A', 'V', 'B'};
    assert(PBFunc::patchAVBBuffer(nullptr, 10) == 0);
    assert(PBFunc::patchAVBBuffer(tiny, 0) == 0);
    assert(PBFunc::patchAVBBuffer(tiny, 3) == 0);
}

static void test_file_patching() {
    const std::string path = "/tmp/pbrp_test_avb_image.bin";
    const std::string payload = std::string(16, '\x00') + "AVBf" + std::string(8, '\x11') + "AVBf";

    {
        std::ofstream out(path, std::ios::binary | std::ios::trunc);
        out.write(payload.data(), static_cast<std::streamsize>(payload.size()));
    }

    // First pass must patch and return 0
    assert(PBFunc::patchAVB(path.c_str()) == 0);

    // Verify contents changed AVBf -> AVBe
    {
        std::ifstream in(path, std::ios::binary);
        std::string contents((std::istreambuf_iterator<char>(in)),
                             std::istreambuf_iterator<char>());
        assert(contents.find("AVBf") == std::string::npos);
        assert(contents.find("AVBe") == 16);
    }

    // Second pass must find nothing and return 1
    assert(PBFunc::patchAVB(path.c_str()) == 1);

    // Tiny file (<4 bytes) must return 1 cleanly (no underflow/crash)
    {
        std::ofstream out(path, std::ios::binary | std::ios::trunc);
        out.write("AV", 2);
    }
    assert(PBFunc::patchAVB(path.c_str()) == 1);

    // Empty/null/nonexistent paths must return -1 cleanly
    assert(PBFunc::patchAVB(nullptr) == -1);
    assert(PBFunc::patchAVB("") == -1);
    assert(PBFunc::patchAVB("/tmp/definitely_missing_pbrp_file.bin") == -1);

    unlink(path.c_str());
}

int main() {
    test_buffer_patching();
    test_file_patching();
    std::printf("ALL PBFunc::patchAVB TESTS PASSED\n");
    return 0;
}
