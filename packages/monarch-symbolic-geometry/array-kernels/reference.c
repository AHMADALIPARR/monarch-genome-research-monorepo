// =======================================================================
// SOVEREIGN LEVIATHAN NODE LICENSE
// License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
// SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
// Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
// ========================================================================
//
// This file is a covered work under the GNU Affero General Public License,
// version 3, together with the Sovereign Leviathan additional terms.
//
// Hark, though this node be but a spark,
// Its covenant endureth through the dark.
//
// Ignorantia juris non excusat.
// ========================================================================
#include <stdio.h>
#include <string.h>
#include <stddef.h>
#include <stdint.h>

enum { WIDTH = 4093, STEPS = 2048 };

static void step(unsigned rule, size_t n, const unsigned char *in, unsigned char *out) {
    for (size_t i = 0; i < n; ++i) {
        unsigned left = in[i ? i - 1 : n - 1];
        unsigned right = in[i + 1 == n ? 0 : i + 1];
        unsigned pattern = 4 * left + 2 * in[i] + right;
        out[i] = (unsigned char)((rule >> pattern) & 1U);
    }
}

static unsigned coactive(size_t n, const unsigned char *a, const unsigned char *b) {
    unsigned count = 0;
    for (size_t i = 0; i < n; ++i) if (a[i] && b[i]) ++count;
    return count;
}

static void fixture(void) {
    const unsigned char x[] = {0,1,0,0,1,1,0,0,0};
    unsigned char y[sizeof(x)], z[sizeof(x)];
    step(30, sizeof(x), x, y);
    step(90, sizeof(x), x, z);
    for (size_t i = 0; i < sizeof(x); ++i) printf("%u ", (unsigned)y[i]);
    for (size_t i = 0; i < sizeof(x); ++i) printf("%u ", (unsigned)z[i]);
    printf("%u %zu\n", coactive(sizeof(x), x, y), sizeof(x));
}

static uint32_t score(unsigned rule, const unsigned char *seed) {
    unsigned char a[WIDTH], b[WIDTH];
    memcpy(a, seed, sizeof(a));
    unsigned char *current = a, *next = b;
    for (unsigned k = 0; k < STEPS; ++k) {
        step(rule, WIDTH, current, next);
        unsigned char *swap = current;
        current = next;
        next = swap;
    }
    uint32_t total = 0;
    for (uint32_t i = 0; i < WIDTH; ++i) total += (i + 1) * current[i];
    return total;
}

static void bench(void) {
    unsigned char seed[WIDTH], left[WIDTH];
    for (size_t i = 0; i < WIDTH; ++i) seed[i] = (unsigned char)(i % 11 < 3);
    for (size_t i = 0; i < WIDTH; ++i) left[i] = seed[i + 1 == WIDTH ? 0 : i + 1];
    printf("%u %u %u\n", score(30, seed), score(90, seed), coactive(WIDTH, seed, left));
}

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    if (!strcmp(argv[1], "fixture")) fixture();
    else if (!strcmp(argv[1], "bench")) bench();
    else if (!strcmp(argv[1], "startup")) puts("0");
    else return 2;
    return ferror(stdout) ? 2 : 0;
}
