// ========================================================================
// SOVEREIGN LEVIATHAN NODE LICENSE
// License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
// SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
// Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
// ========================================================================
// This file is a covered work under the GNU Affero General Public License,
// version 3, together with the Sovereign Leviathan additional terms.
// Hark, though this node be but a spark,
// Its covenant endureth through the dark.
// Ignorantia juris non excusat.
// ========================================================================
#ifndef MONARCH_DYADIC_H
#define MONARCH_DYADIC_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
enum { DYADIC_PLANES = 32, DYADIC_LANES = 64 };
#define DYADIC_LO INT64_C(-1073741824)
#define DYADIC_HI INT64_C(1073741823)
/* Validation is transactional: no output is written if any input is out
   of range. Buffers are distinct and sized for n elements. */
bool dyadic_admit(size_t n,const int64_t *w,const int64_t *c,
                 int32_t *wn,int32_t *cn);
/* Compute only on admitted input. Outputs are numerators at scale 2^-1. */
void dyadic_scalar(size_t n,const int32_t *w,const int32_t *c,int32_t *m,int32_t *l);
bool dyadic_has_avx2(void);
void dyadic_avx2(size_t n,const int32_t *w,const int32_t *c,int32_t *m,int32_t *l);
/* Bit-transposed 64-element blocks; unused tail lanes are padded with 0. */
size_t dyadic_blocks(size_t n);
void dyadic_pack(size_t n,const int32_t *x,uint64_t *planes);
void dyadic_unpack(size_t n,const uint64_t *planes,int32_t *x);
void dyadic_bits(size_t blocks,const uint64_t *w,const uint64_t *c,
                 uint64_t *m,uint64_t *l);
#endif
