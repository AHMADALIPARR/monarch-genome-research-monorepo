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
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

enum { MAX_VERTICES=70 };
static int a[MAX_VERTICES][MAX_VERTICES], j[MAX_VERTICES][MAX_VERTICES];
static int kp[MAX_VERTICES][MAX_VERTICES], km[MAX_VERTICES][MAX_VERTICES];
static unsigned pop(unsigned x) {
    unsigned p=0; while(x) { p+=x&1U; x>>=1; } return p;
}
static unsigned walk(unsigned x, unsigned mask) {
    return pop(x)%2 ? x^mask : x;
}
static void need(int ok) { if(!ok) exit(2); }
static void emit(int x) { printf("%d\n",x); }
static void matrix(int n,int mat[MAX_VERTICES][MAX_VERTICES]) {
    for(int i=0;i<n;i++) for(int k=0;k<n;k++) emit(mat[i][k]);
}
static void orbit(unsigned n) {
    unsigned count=1U<<n, mask=count-1, fixed=0, pairs=0;
    for(unsigned x=0;x<count;x++) {
        unsigned y=walk(x,mask);
        need(walk(y,mask)==x);
        need(pop(x)%2==pop(y)%2);
        if(x==y) fixed++;
        else if(x<y) pairs++;
    }
    emit((int)n); emit((int)count); emit((int)fixed); emit((int)pairs);
    emit((int)(fixed+pairs)); emit((int)pairs);
}
static void graph(unsigned n) {
    unsigned bits[MAX_VERTICES], mask=(1U<<n)-1U;
    int d=0;
    for(unsigned x=0;x<(1U<<(n-1U));x++) {
        if(pop(x)==n/2U) { need(d<MAX_VERTICES/2); bits[d++]=x; }
    }
    for(int i=0;i<d;i++) bits[i+d]=bits[i]^mask;
    int m=2*d, sa=0, sp=0, sm=0;
    for(int i=0;i<m;i++) for(int k=0;k<m;k++) {
        a[i][k]=(pop(bits[i]^bits[k])==2U);
        j[i][k]=((bits[i]^mask)==bits[k]);
        sa+=a[i][k];
    }
    for(int i=0;i<d;i++) for(int k=0;k<d;k++) {
        kp[i][k]=a[i][k]+a[i][k+d];
        km[i][k]=a[i][k]-a[i][k+d];
        need(a[i+d][k]+a[i+d][k+d]==kp[i][k]);
        need(a[i+d][k]-a[i+d][k+d]==-km[i][k]);
        sp+=kp[i][k]; sm+=km[i][k];
    }
    emit((int)n); emit(m); emit(d); emit(sa); emit(sp); emit(sm);
    matrix(m,a); matrix(m,j); matrix(d,kp); matrix(d,km);
}
static void cayley(void) {
    /* Exact real and imaginary numerator fixtures independently evaluated. */
    for(int part=0;part<2;part++) for(int i=0;i<6;i++) for(int k=0;k<6;k++) {
        int id=i==k, j2=(i+3)%6==k;
        emit(part==0 ? 17*id-68*j2-4 : 34*(id+j2)-18);
    }
}
int main(int argc, char **argv) {
    if(argc==2 && strcmp(argv[1],"startup")==0) { puts("ready"); return 0; }
    if(argc!=1) return 2;
    for(unsigned n=2;n<=12;n+=2) orbit(n);
    for(unsigned n=4;n<=8;n+=2) graph(n);
    cayley();
    return 0;
}
