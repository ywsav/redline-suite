// Redline Automotive Overhaul 1.0.0 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
// Which cars leave the factory with boost, going by the real car each one is based on.
// Everything else needs the part: Turbo Upgrade, Supercharger Upgrade, a supercharger or a blower on the hood.
#pragma once
#include "synth.hpp"
#include <cstring>
#include <string_view>

namespace spool {
struct Factory { const char* name; Kind kind; };
inline constexpr Factory kFactory[] = {
    {"elegy", Kind::TwinTurbo}, {"comet7", Kind::TwinTurbo}, {"cypher", Kind::Turbo}, {"italirsx", Kind::TwinTurbo}, {"jugular", Kind::Screw},
    {"caracara4x4", Kind::TwinTurbo}, {"emerus", Kind::TwinTurbo}, {"thrax", Kind::TwinTurbo}, {"drafter", Kind::TwinTurbo}, {"schafter3", Kind::TwinTurbo},
    {"schafters", Kind::TwinTurbo}, {"paragon", Kind::TwinTurbo}, {"windsor2", Kind::TwinTurbo}, {"jubilee", Kind::TwinTurbo}, {"toros", Kind::TwinTurbo},
    {"reblagts", Kind::TwinTurbo}, {"xls", Kind::TwinTurbo}, {"dubsta", Kind::TwinTurbo}, {"baller8", Kind::TwinTurbo}, {"astron", Kind::TwinTurbo},
    {"landstalker2", Kind::TwinTurbo}, {"penumbraff", Kind::Turbo}, {"feroci", Kind::TwinTurbo}, {"animus", Kind::Turbo}, {"tailgater2", Kind::Turbo}, {"growler", Kind::Turbo}, {"sugoi", Kind::Turbo},
    {"gauntlet4", Kind::Screw}, {"vstr", Kind::Screw},
    {"phantom3", Kind::Diesel}, {"hauler", Kind::Diesel}, {"packer", Kind::Diesel}, {"biff", Kind::Diesel}, {"rubble", Kind::Diesel}, {"tiptruck", Kind::Diesel},
    {"benson", Kind::Diesel}, {"mule", Kind::Diesel}, {"firetruk2", Kind::Diesel}, {"coach", Kind::Diesel}, {"bus2", Kind::Diesel}, {"rentalbus", Kind::Diesel},
};
// Induction parts of the game, read from its own part list.
inline constexpr uint32_t kTurboParts[] = {0x03B0DBD7, 0x7B7DE5B8, 0xCEA48BCC, 0xC07DEF7F, 0xCD51D6C0, 0xF8D52DC6, 0xE6B48985};
inline constexpr uint32_t kScrewParts[] = {0xA543027C, 0x99CE8732, 0x9DE8CD0D, 0xA0F2CF47, 0xA8FF46E3, 0xB0B18D4D, 0xC4965F68, 0xF25B2AA2,
                                           0x1CBC2E77, 0x30C3F2C1, 0x413DA2C5, 0xC274B0D3, 0xCA86226D, 0xD25CFAF5, 0xE4268E39, 0xE4F31D7E};
inline constexpr uint32_t kBlowerParts[] = {
    0x23F20F6F, 0x27C09EEE, 0x65FBCC07, 0x6F594567, 0x6FEF8DD4, 0x8477226B, 0x92B1BC41, 0xBF9441FE, 0xD1F6D14D, 0xE325718F, 0xF5DD49B7,
    0x1E2E9DFF, 0x30346745, 0x49B2D988, 0x5199E5AE, 0x6607CDDB, 0x74DC95CA, 0x7F6EDEC9, 0x86F0059D, 0x9544BC51, 0xA3453FD8, 0xAE18ADE2, 0xB8B5205A,
    0xBF9D9ADB, 0xD14436C2, 0xE7CC570B, 0xF0AD0D9A, 0x03688884, 0x03D4BE5A, 0x0C8035F5, 0x2DB8D8FE, 0x39D289EC, 0x44BF1156, 0x66449F9F, 0x6B02F36D,
    0x751D20ED, 0xA2EBA736, 0xB84D4EFE, 0xCF70FD8A, 0xDB3C824D, 0xDD647D5A, 0xDE07D3A1, 0x01551477, 0x0939093E, 0x09FC2B42, 0x0C79ECE0, 0x1B7EF711,
    0x20DA5AED, 0x27FEFF20, 0x31C0543E, 0x332E24E4, 0x334DB780, 0x3D174DEA, 0x41A448B4, 0x44B5BD5B, 0x49E4833D, 0x6B066840, 0x7F803E26, 0x9D5D1AE2,
    0xA6265523, 0xA7240D25, 0xAC0AEE84, 0xB6D21809, 0xC5BB7394, 0xD54ED2A1, 0xDB307816, 0xE558DEB8, 0xFB96FA9B, 0xFF18A7F8};
inline Kind part_kind(uint32_t item) {
    for (uint32_t x : kTurboParts) if (x == item) return Kind::Turbo;
    for (uint32_t x : kScrewParts) if (x == item) return Kind::Screw;
    for (uint32_t x : kBlowerParts) if (x == item) return Kind::Roots;
    return Kind::None;
}

// The game's 64-bit model key: low half of MurmurHash3_x64_128, seed 0, of the lower-case name.
inline uint64_t model_key(std::string_view n) {
    constexpr uint64_t c1 = 0x87c37b91114253d5ull, c2 = 0x4cf5ad432745937full;
    const auto rot = [](uint64_t x, int r) { return (x << r) | (x >> (64 - r)); };
    const auto mix = [](uint64_t k) { k ^= k >> 33; k *= 0xff51afd7ed558ccdull; k ^= k >> 33; k *= 0xc4ceb9fe1a85ec53ull; return k ^ (k >> 33); };
    uint64_t h1 = 0, h2 = 0;
    const size_t blocks = n.size() / 16;
    for (size_t i = 0; i < blocks; i++) {
        uint64_t k1, k2;
        std::memcpy(&k1, n.data() + i * 16, 8);
        std::memcpy(&k2, n.data() + i * 16 + 8, 8);
        k1 *= c1; k1 = rot(k1, 31); k1 *= c2; h1 ^= k1; h1 = rot(h1, 27); h1 += h2; h1 = h1 * 5 + 0x52dce729;
        k2 *= c2; k2 = rot(k2, 33); k2 *= c1; h2 ^= k2; h2 = rot(h2, 31); h2 += h1; h2 = h2 * 5 + 0x38495ab5;
    }
    uint64_t t[2]{};
    std::memcpy(t, n.data() + blocks * 16, n.size() % 16);
    if (t[1]) { uint64_t k2 = t[1] * c2; k2 = rot(k2, 33); k2 *= c1; h2 ^= k2; }
    if (t[0]) { uint64_t k1 = t[0] * c1; k1 = rot(k1, 31); k1 *= c2; h1 ^= k1; }
    h1 ^= n.size(); h2 ^= n.size();
    h1 += h2; h2 += h1; h1 = mix(h1); h2 = mix(h2); h1 += h2;
    return h1;
}
}  // namespace spool
