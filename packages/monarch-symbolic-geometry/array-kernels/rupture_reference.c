/*
# =======================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
#
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
#
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
#
# Ignorantia juris non excusat.
# ========================================================================
*/
#include <assert.h>
#include <stdio.h>

enum { N = 5 };
typedef struct { unsigned v[N][N]; } Field;

static Field step(Field in, int rule, int vertical) {
    Field out;
    for (int y = 0; y < N; ++y)
        for (int x = 0; x < N; ++x) {
            unsigned l = in.v[(y+N-vertical)%N][(x+N-!vertical)%N];
            unsigned r = in.v[(y+vertical)%N][(x+!vertical)%N];
            out.v[y][x] = l ^ (rule == 30 ? in.v[y][x] | r : r);
        }
    return out;
}
static void emit(Field a) {
    for (int i = 0; i < N*N; ++i)
        printf("%u%c", a.v[i/N][i%N], i == N*N-1 ? '\n' : ' ');
}
static void record(Field before, Field after) {
    Field changed, entry, exit;
    int net = 0, balance = 0;
    for (int y = 0; y < N; ++y)
        for (int x = 0; x < N; ++x) {
            unsigned a = before.v[y][x], b = after.v[y][x];
            unsigned c = a ^ b, e = (!a) & b, d = a & !b;
            assert(c == (e | d) && (e & d) == 0);
            changed.v[y][x] = c;
            entry.v[y][x] = e;
            exit.v[y][x] = d;
            net += (int)b - (int)a;
            balance += (int)e - (int)d;
        }
    assert(net == balance);
    emit(after);
    emit(changed);
    emit(entry);
    emit(exit);
}
int main(void) {
    Field seed = {.v = {[1][0] = 1, [3][1] = 1}};
    Field x30 = step(seed, 30, 0), y90 = step(seed, 90, 1);
    Field ab = step(x30, 90, 1), ba = step(y90, 30, 0);
    assert(ab.v[2][0] == 0 && ba.v[2][0] == 1);
    emit(x30);
    emit(step(seed, 30, 1));
    emit(step(seed, 90, 0));
    emit(y90);
    record(seed, ab);
    record(seed, ba);
}
