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
#include "dyadic.h"
#include <limits.h>
#if defined(__x86_64__) && defined(__GNUC__)
#include <immintrin.h>
#endif

bool dyadic_admit(size_t n,const int64_t *w,const int64_t *c,int32_t *wn,int32_t *cn) {
    for (size_t i=0;i<n;i++)
        if (w[i]<DYADIC_LO || w[i]>DYADIC_HI || c[i]<DYADIC_LO || c[i]>DYADIC_HI)
            return false;
    for (size_t i=0;i<n;i++) { wn[i]=(int32_t)w[i]; cn[i]=(int32_t)c[i]; }
    return true;
}
void dyadic_scalar(size_t n,const int32_t *w,const int32_t *c,int32_t *m,int32_t *l) {
    for (size_t i=0;i<n;i++) { m[i]=w[i]+c[i]; l[i]=w[i]-c[i]; }
}
bool dyadic_has_avx2(void) {
#if defined(__x86_64__) && defined(__GNUC__)
    return __builtin_cpu_supports("avx2")!=0;
#else
    return false;
#endif
}
#if defined(__x86_64__) && defined(__GNUC__)
__attribute__((target("avx2")))
static void avx2_impl(size_t n,const int32_t *w,const int32_t *c,int32_t *m,int32_t *l) {
    size_t i=0;
    for (;n-i>=8;i+=8) {
        __m256i a=_mm256_loadu_si256((const __m256i *)(const void *)(w+i));
        __m256i b=_mm256_loadu_si256((const __m256i *)(const void *)(c+i));
        _mm256_storeu_si256((__m256i *)(void *)(m+i),_mm256_add_epi32(a,b));
        _mm256_storeu_si256((__m256i *)(void *)(l+i),_mm256_sub_epi32(a,b));
    }
    dyadic_scalar(n-i,w+i,c+i,m+i,l+i);
}
#endif
void dyadic_avx2(size_t n,const int32_t *w,const int32_t *c,int32_t *m,int32_t *l) {
#if defined(__x86_64__) && defined(__GNUC__)
    if (dyadic_has_avx2()) { avx2_impl(n,w,c,m,l); return; }
#endif
    dyadic_scalar(n,w,c,m,l);
}
size_t dyadic_blocks(size_t n) { return n/64+(n%64!=0); }
void dyadic_pack(size_t n,const int32_t *x,uint64_t *planes) {
    for (size_t j=0;j<dyadic_blocks(n);j++) {
        for (size_t b=0;b<32;b++) planes[j*32+b]=0;
        for (size_t i=0;i<64 && j*64+i<n;i++) {
            uint32_t u=(uint32_t)x[j*64+i];
            for (size_t b=0;b<32;b++) planes[j*32+b]|=(uint64_t)((u>>b)&1u)<<i;
        }
    }
}
void dyadic_unpack(size_t n,const uint64_t *planes,int32_t *x) {
    for (size_t j=0;j<dyadic_blocks(n);j++) {
        for (size_t i=0;i<64 && j*64+i<n;i++) {
            uint32_t u=0;
            for (size_t b=0;b<32;b++) u|=(uint32_t)((planes[j*32+b]>>i)&1u)<<b;
            int64_t z=(int64_t)u;
            if (u>INT32_MAX) z-=INT64_C(4294967296);
            x[j*64+i]=(int32_t)z;
        }
    }
}
void dyadic_bits(size_t blocks,const uint64_t *w,const uint64_t *c,
                 uint64_t *m,uint64_t *l) {
    for (size_t j=0;j<blocks;j++) {
        uint64_t carry=0,borrow=0;
        for (size_t b=0;b<32;b++) {
            size_t i=j*32+b;
            uint64_t a=w[i],v=c[i],p=a^v;
            m[i]=p^carry; l[i]=p^borrow;
            carry=(a&v)|(p&carry);
            borrow=(~a&v)|(~p&borrow);
        }
    }
}
