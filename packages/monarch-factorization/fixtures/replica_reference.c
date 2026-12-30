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
typedef int64_t I;
static void emit(I v) { printf("%lld\n",(long long)v); }
static void need(int ok) { if(!ok) exit(2); }
static const I a[3][16]={
    {2,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2},
    {1,0,0,1,0,0,0,0,0,0,0,0,1,0,0,1}
};
static const I mixture[16]={1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1};
static I overlap(const I *x,const I *y,int k) {
    I t=0; for(int i=0;i<k;i++) for(int j=0;j<k;j++) t+=x[i*k+j]*y[j*k+i]; return t;
}
static void ensemble(I d,I p,I q) {
    I w[3]={p,q,d-p-q}, mean[16]={0}, sh=0, pair=0;
    for(int s=0;s<3;s++) {
        sh+=w[s]*overlap(a[s],a[s],4);
        for(int i=0;i<16;i++) mean[i]+=w[s]*a[s][i];
        for(int t=0;t<3;t++) for(int i=0;i<16;i++) {
            I v=a[s][i]-a[t][i]; pair+=w[s]*w[t]*v*v;
        }
    }
    I ind=overlap(mean,mean,4), gap=d*sh-ind;
    need(pair==2*gap && gap>=0);
    emit(d); emit(p); emit(q); emit(w[2]); emit(sh); emit(ind); emit(gap); emit(pair);
}
static I cycle(const I *a,int k,int n) {
    I t=0; unsigned count=1;
    for(int i=0;i<n;i++) count*= (unsigned)k;
    for(unsigned word=0;word<count;word++) {
        unsigned z=word; int v[6]; I w=1;
        for(int i=0;i<n;i++){v[i]=(int)(z%(unsigned)k);z/=(unsigned)k;}
        for(int i=0;i<n;i++) w*=a[v[i]*k+v[(i+1)%n]];
        t+=w;
    }
    return t;
}
static I matrix_power_trace(const I *a,int k,int n) {
    I cur[16]={0},next[16];
    for(int i=0;i<k;i++)cur[i*k+i]=1;
    for(int step=0;step<n;step++){
        for(int i=0;i<k;i++) for(int j=0;j<k;j++){
            I v=0; for(int l=0;l<k;l++)v+=cur[i*k+l]*a[l*k+j];
            next[i*k+j]=v;
        }
        for(int i=0;i<k*k;i++)cur[i]=next[i];
    }
    I x=0; for(int i=0;i<k;i++)x+=cur[i*k+i]; return x;
}
static I checked(const I *m,int k,int n) {
    I c=cycle(m,k,n); need(c==matrix_power_trace(m,k,n)); return c;
}
static void orders(int n) {
    I b=checked(a[2],4,n), m=checked(mixture,4,n);
    I p0=checked(a[0],4,n),p1=checked(a[1],4,n),den=1LL<<n;
    I t1[4]={1,2,-1,3},t2[4]={-2,0,3,1};
    need(b==den && m==2 && p0==b && p1==b);
    emit(n);emit(den);emit(b);emit(m);emit(p0+p1);emit(checked(t1,2,n));emit(checked(t2,2,n));
}
int main(int argc,char **argv) {
    if(argc==2&&strcmp(argv[1],"startup")==0){puts("ready");return 0;}
    if(argc!=1)return 2;
    for(I d=1;d<=8;d++)for(I p=0;p<=d;p++)for(I q=0;q<=d-p;q++)ensemble(d,p,q);
    for(int n=1;n<=6;n++)orders(n);
    return 0;
}
