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
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
typedef int64_t I;
static void emit(I v) { printf("%lld\n",(long long)v); }
static I trace(const I *a,int n) {
    I t=0; for(int i=0;i<n;i++) t+=a[i*n+i]; return t;
}
static void tensor(const I *a,int n,const I *b,int m,I *out) {
    int s=n*m;
    for(int i=0;i<n;i++) for(int j=0;j<m;j++)
        for(int k=0;k<n;k++) for(int l=0;l<m;l++)
            out[(i*m+j)*s+k*m+l]=a[i*n+k]*b[j*m+l];
}
static I overlap(const I *a,const I *b,int n) {
    I t=0; for(int i=0;i<n;i++) for(int j=0;j<n;j++) t+=a[i*n+j]*b[j*n+i]; return t;
}
static I swap_trace(const I *a,const I *b,int n) {
    I t[256]; int m=n*n; tensor(a,n,b,n,t);
    I out=0; for(int i=0;i<n;i++) for(int j=0;j<n;j++) out+=t[(i*n+j)*m+j*n+i];
    return out;
}
static void family(I m,I d) {
    I r[16]={0}; r[0]=r[15]=d; r[3]=r[12]=m;
    emit(m); emit(d); emit(trace(r,4));
    for(int which=0;which<2;which++) for(int i=0;i<2;i++) for(int j=0;j<2;j++) {
        I v=0; for(int k=0;k<2;k++) {
            int a=which==0?2*i+k:2*k+i, b=which==0?2*j+k:2*k+j;
            v+=r[a*4+b];
        }
        emit(v);
    }
    const I zi[16]={1,0,0,0,0,1,0,0,0,0,-1,0,0,0,0,-1};
    const I iz[16]={1,0,0,0,0,-1,0,0,0,0,1,0,0,0,0,-1};
    const I zz[16]={1,0,0,0,0,-1,0,0,0,0,-1,0,0,0,0,1};
    const I xx[16]={0,0,0,1,0,0,1,0,0,1,0,0,1,0,0,0};
    emit(overlap(r,zi,4)); emit(overlap(r,iz,4)); emit(overlap(r,zz,4)); emit(overlap(r,xx,4));
    emit(overlap(r,r,4)); emit(swap_trace(r,r,4));
    I v[4]={0,1,-1,0},ptq=0;
    for(int i=0;i<4;i++) for(int j=0;j<4;j++) ptq+=v[i]*r[(2*(i/2)+j%2)*4+2*(j/2)+i%2]*v[j];
    emit(ptq);
    I w[4]={0,1,1,0},ptplus=0;
    for(int i=0;i<4;i++) for(int j=0;j<4;j++) ptplus+=w[i]*r[(2*(i/2)+j%2)*4+2*(j/2)+i%2]*w[j];
    emit(ptplus);
}
static void alpha(I p,I d) {
    I q=d-p;
    I a=p*2+q*6,b=p*3+q*9,z=p*6+q*54;
    I r[16]={0},x[16]={0},y[16]={0};
    x[0]=y[15]=1;
    for(int i=0;i<16;i++) r[i]=p*x[i]+q*y[i];
    I shared=p*swap_trace(x,x,4)+q*swap_trace(y,y,4);
    I independent=swap_trace(r,r,4);
    emit(p);emit(d);emit(a);emit(b);emit(z);emit(d*z-a*b);
    emit(shared);emit(independent);emit(d*shared-independent);
    I xp[16]={0},xm[16]={0},rm[16]; xp[0]=xp[15]=xp[3]=xp[12]=1;
    xm[0]=xm[15]=1; xm[3]=xm[12]=-1;
    for(int i=0;i<16;i++) rm[i]=p*xp[i]+q*xm[i];
    I sp=p*swap_trace(xp,xp,4)+q*swap_trace(xm,xm,4),ip=swap_trace(rm,rm,4);
    emit(sp);emit(ip);emit(d*sp-ip);
}
static void control(void) {
    I a[4]={1,2,3,4},b[9]={1,2,3,4,5,6,7,8,9},t[36];
    tensor(a,2,b,3,t); emit(trace(a,2)); emit(trace(b,3)); emit(trace(t,6));
    int cnot[4]={0,1,3,2}; I v[4]={1,0,1,0};
    for(int i=0;i<4;i++) for(int j=0;j<4;j++) emit(v[cnot[i]]*v[cnot[j]]);
}
int main(int argc,char **argv) {
    if(argc==2&&strcmp(argv[1],"startup")==0) { puts("ready"); return 0; }
    if(argc!=1) return 2;
    for(I d=1;d<=16;d++) for(I m=-d;m<=d;m++) family(m,d);
    for(I d=1;d<=16;d++) for(I p=0;p<=d;p++) alpha(p,d);
    control(); return 0;
}
