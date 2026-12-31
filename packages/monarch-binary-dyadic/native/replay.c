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
#define _POSIX_C_SOURCE 200809L
#include "dyadic.h"
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>
#define N ((size_t)1048583)
#define REPS 32
extern void ref64(size_t,const int64_t*,const int64_t*,int64_t*,int64_t*);
extern void ref32(size_t,const int32_t*,const int32_t*,int32_t*,int32_t*);
static void require(bool yes,const char *msg) { if(!yes){fprintf(stderr,"FAIL %s\n",msg);exit(1);} }
static void *alloc(size_t n,size_t size) { void *p=calloc(n,size);require(p!=NULL,"allocation");return p; }
static uint32_t next(uint32_t *s) { uint32_t x=*s; x^=x<<13;x^=x>>17;x^=x<<5;return *s=x; }
static void fill(size_t n,int64_t *w,int64_t *c) {
    uint32_t seed=UINT32_C(0x243f6a88);
    for(size_t i=0;i<n;i++){
        w[i]=(int64_t)(next(&seed)&UINT32_C(0x7fffffff))+DYADIC_LO;
        c[i]=(int64_t)(next(&seed)&UINT32_C(0x7fffffff))+DYADIC_LO;
    }
    if(n>=5){
        w[0]=287;c[0]=262;
        w[1]=DYADIC_LO;c[1]=DYADIC_LO;
        w[2]=DYADIC_HI;c[2]=DYADIC_HI;
        w[3]=DYADIC_HI;c[3]=DYADIC_LO;
        w[4]=DYADIC_LO;c[4]=DYADIC_HI;
    }
}
typedef struct {
    size_t n,blocks;
    int64_t *w,*c,*m64,*l64;
    int32_t *wn,*cn,*m,*l;
    uint64_t *wp,*cp,*mp,*lp;
} Data;
static Data make_data(size_t n) {
    Data d={.n=n,.blocks=dyadic_blocks(n)};
    size_t k=d.blocks*32;
    d.w=alloc(n,sizeof(*d.w));d.c=alloc(n,sizeof(*d.c));
    d.m64=alloc(n,sizeof(*d.m64));d.l64=alloc(n,sizeof(*d.l64));
    d.wn=alloc(n,sizeof(*d.wn));d.cn=alloc(n,sizeof(*d.cn));
    d.m=alloc(n,sizeof(*d.m));d.l=alloc(n,sizeof(*d.l));
    d.wp=alloc(k,sizeof(*d.wp));d.cp=alloc(k,sizeof(*d.cp));
    d.mp=alloc(k,sizeof(*d.mp));d.lp=alloc(k,sizeof(*d.lp));
    return d;
}
static void dispose(Data d) {
    free(d.w);free(d.c);free(d.m64);free(d.l64);
    free(d.wn);free(d.cn);free(d.m);free(d.l);
    free(d.wp);free(d.cp);free(d.mp);free(d.lp);
}
static void verify64(Data d) {
    for(size_t i=0;i<d.n;i++) {
        require(d.m64[i]==d.w[i]+d.c[i] && d.l64[i]==d.w[i]-d.c[i],"Fortran64");
        require(d.m64[i]+d.l64[i]==2*d.w[i] && d.m64[i]-d.l64[i]==2*d.c[i],"roundtrip");
    }
}
static void verify32(Data d) {
    for(size_t i=0;i<d.n;i++)
        require((int64_t)d.m[i]==d.w[i]+d.c[i] && (int64_t)d.l[i]==d.w[i]-d.c[i],"numerator parity");
}
enum {F64,F32,SCALAR,AVX2,BITPLANES,PACK,UNPACK,BACKENDS};
static const char *names[]={"fortran64","fortran32","c32-scalar","avx2","bitplanes","pack-inputs","unpack-outputs"};
static void run(Data d,int kind) {
    switch(kind){
        case F64: ref64(d.n,d.w,d.c,d.m64,d.l64);break;
        case F32: ref32(d.n,d.wn,d.cn,d.m,d.l);break;
        case SCALAR: dyadic_scalar(d.n,d.wn,d.cn,d.m,d.l);break;
        case AVX2: dyadic_avx2(d.n,d.wn,d.cn,d.m,d.l);break;
        case BITPLANES: dyadic_bits(d.blocks,d.wp,d.cp,d.mp,d.lp);break;
        case PACK: dyadic_pack(d.n,d.wn,d.wp);dyadic_pack(d.n,d.cn,d.cp);break;
        case UNPACK: dyadic_unpack(d.n,d.mp,d.m);dyadic_unpack(d.n,d.lp,d.l);break;
        default: require(false,"unknown variant");
    }
}
static void admit(Data d) { require(dyadic_admit(d.n,d.w,d.c,d.wn,d.cn),"admission"); }
static void prepare(Data d){ admit(d);run(d,PACK);run(d,BITPLANES);run(d,UNPACK);verify32(d); }
static void validate(Data d,int kind) {
    if(kind==F64){verify64(d);return;}
    if(kind==PACK){
        dyadic_unpack(d.n,d.wp,d.m);dyadic_unpack(d.n,d.cp,d.l);
        for(size_t i=0;i<d.n;i++)require(d.m[i]==d.wn[i] && d.l[i]==d.cn[i],"pack roundtrip");
        return;
    }
    if(kind==BITPLANES)run(d,UNPACK);
    verify32(d);
}
static uint64_t hash(Data d,int kind) {
    uint64_t h=UINT64_C(14695981039346656037);
    for(size_t i=0;i<d.n;i++) {
        int64_t x=kind==F64?d.m64[i]:d.m[i], y=kind==F64?d.l64[i]:d.l[i];
        for(int k=0;k<4;k++){h^=((uint32_t)x>>(8*k))&255u;h*=UINT64_C(1099511628211);}
        for(int k=0;k<4;k++){h^=((uint32_t)y>>(8*k))&255u;h*=UINT64_C(1099511628211);}
    }
    return h;
}
static void write_records(Data d,const char *path) {
    FILE *f=fopen(path,"wb");require(f!=NULL,"open records");
    for(size_t i=0;i<d.n;i++){
        uint32_t a=(uint32_t)d.m64[i], b=(uint32_t)d.l64[i];
        unsigned char row[8];
        for(int k=0;k<4;k++){row[k]=(unsigned char)(a>>(8*k));row[4+k]=(unsigned char)(b>>(8*k));}
        require(fwrite(row,1,8,f)==8,"write records");
    }
    require(fclose(f)==0,"close records");
}
static void guard_tests(void) {
    int64_t w[2]={287,0},c[2]={262,0};
    int32_t wn[2],cn[2];
    for(int i=0;i<4;i++){
        w[1]=c[1]=0;
        int64_t v=(i%2)?DYADIC_HI+1:DYADIC_LO-1;
        if(i<2)w[1]=v;else c[1]=v;
        wn[0]=wn[1]=cn[0]=cn[1]=12345;
        require(!dyadic_admit(2,w,c,wn,cn),"reject out of range");
        require(wn[0]==12345&&wn[1]==12345&&cn[0]==12345&&cn[1]==12345,"transactional rejection");
    }
}
static void check_data(Data d) {
    prepare(d);
    for(int k=0;k<BACKENDS;k++){run(d,k);validate(d,k);}
}
static int64_t ns(void) {
    struct timespec t;require(clock_gettime(CLOCK_MONOTONIC,&t)==0,"clock");
    return INT64_C(1000000000)*t.tv_sec+t.tv_nsec;
}
int main(int argc,char **argv) {
    require(argc>=2,"mode check <records> or bench");
    bool bench=strcmp(argv[1],"bench")==0;
    require(bench || (argc==3 && strcmp(argv[1],"check")==0),"invalid mode");
    guard_tests();
    if(!bench){
        for(size_t n=1;n<=130;n++){Data t=make_data(n);fill(n,t.w,t.c);check_data(t);dispose(t);}
        Data t=make_data(16384);
        for(size_t i=0;i<t.n;i++){t.w[i]=(int64_t)(i/128)-64;t.c[i]=(int64_t)(i%128)-64;}
        check_data(t);dispose(t);
    }
    Data d=make_data(N);fill(N,d.w,d.c);check_data(d);
    /* The final check_data call leaves the reference and all data valid. */
    run(d,F64);verify64(d);uint64_t expected=hash(d,F64);
    if(!bench){
        require(d.m64[0]==549&&d.l64[0]==25,"reported pair");
        write_records(d,argv[2]);
        printf("PASS 4 rejects; 130 tail sizes; 16384 exhaustive pairs; %zu seeded pairs; AVX2=%d; hash=%016" PRIx64 "\n",d.n,dyadic_has_avx2(),expected);
    } else {
        printf("round,variant,pairs,repetitions,wall_ms,fnv64\n");
        for(int r=0;r<7;r++){
            for(int j=0;j<BACKENDS;j++){
                int k=(r%2)?BACKENDS-1-j:j;
                if(k==AVX2&&!dyadic_has_avx2())continue;
                int reps=k==PACK||k==UNPACK?1:REPS;
                /* Every variant is warmed up, allocation and input admission outside timer. */
                run(d,k);
                int64_t start=ns();
                for(int i=0;i<reps;i++)run(d,k);
                int64_t elapsed=ns()-start;
                validate(d,k);
                if(k==PACK){run(d,BITPLANES);run(d,UNPACK);verify32(d);}
                uint64_t h=hash(d,k);
                require(h==expected,"timed output hash");
                printf("%d,%s,%zu,%d,%.6f,%016" PRIx64 "\n",r+1,names[k],d.n,reps,(double)elapsed/1e6,h);
            }
        }
    }
    struct rusage usage;
    require(getrusage(RUSAGE_SELF,&usage)==0,"rusage");
    fprintf(stderr,"process_peak_rss_kib=%ld\n",usage.ru_maxrss);
    dispose(d);
    return 0;
}
