/* ========================================================================
 * SOVEREIGN LEVIATHAN NODE LICENSE
 * License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
 * SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
 * Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
 * ======================================================================== */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>

static void need(int ok) { if (!ok) { fputs("fixture check failed\n", stderr); exit(2); } }
static int mod3(int x) { int y=x%3; return y<0?y+3:y; }
static int idx(int a,int b,int c) { return 9*a+3*b+c; }
static void unpack(int k,int t[3]) { t[0]=k/9; t[1]=(k/3)%3; t[2]=k%3; }
static int cyidx(int p,int a,int b,int c) {
    int xyz[3]; xyz[p]=a; xyz[(p+1)%3]=b; xyz[(p+2)%3]=c;
    return idx(xyz[0],xyz[1],xyz[2]);
}
static int valid(int x) {
    int t[3]; unpack(x,t); return mod3(t[0]+t[1]+t[2])==0;
}
static int label(int x) {
    int t[3]; unpack(x,t); return mod3(t[1]-t[0]);
}
static int B(int x,int s) { return valid(x)&&label(x)==s; }
static void emit(int x) { printf("%d\n",x); }

static void plane(const int rho[3][3]) {
    /* Independent direct label/support encoding, not CBQN's matrix product. */
    int full[27][27];
    for(int x=0;x<27;x++) for(int y=0;y<27;y++)
        full[x][y]=valid(x)&&valid(y)?rho[label(x)][label(y)]:0;
    int tr=rho[0][0]+rho[1][1]+rho[2][2];
    for(int p=0;p<3;p++){
        int single[3][3]={{0}}, pair[9][9]={{0}}, recovery[3][3]={{0}};
        /* Trace the same lost coordinate in each raw physical entry. */
        for(int x=0;x<27;x++) for(int y=0;y<27;y++){
            int u[3],v[3]; unpack(x,u);unpack(y,v);
            int a=u[p], b=u[(p+1)%3], c=u[(p+2)%3];
            int ap=v[p], bp=v[(p+1)%3], cp=v[(p+2)%3];
            if(b==bp&&c==cp) single[a][ap]+=full[x][y];
            if(c==cp){
                int s=mod3(b-a), w=mod3(-a-b);
                int sp=mod3(bp-ap), wp=mod3(-ap-bp);
                pair[3*s+w][3*sp+wp]+=full[x][y];
            }
        }
        for(int s=0;s<3;s++) for(int sp=0;sp<3;sp++){
            need(single[s][sp]==(s==sp?tr:0));
            emit(single[s][sp]);
        }
        for(int s=0;s<3;s++) for(int sp=0;sp<3;sp++){
            for(int w=0;w<3;w++) for(int wp=0;wp<3;wp++){
                int value=pair[3*s+w][3*sp+wp];
                need(value==(w==wp?rho[s][sp]:0));
                if(w==wp) recovery[s][sp]+=value;
            }
            need(recovery[s][sp]==3*rho[s][sp]);
            emit(recovery[s][sp]);
        }
    }
}
static void state(const int q[6]){
    int d=0, real[3][3], imag[3][3];
    for(int i=0;i<6;i++){need(q[i]>=-1&&q[i]<=1);d+=q[i]*q[i];}
    need(d>0); emit(d);
    for(int i=0;i<3;i++) for(int j=0;j<3;j++){
        real[i][j]=q[i]*q[j]+q[i+3]*q[j+3];
        imag[i][j]=q[i+3]*q[j]-q[i]*q[j+3];
    }
    plane(real);plane(imag);
}
static int physical(int p,const int L[3][3],int x,int y){
    int a[3],b[3];unpack(x,a);unpack(y,b);
    if(a[(p+2)%3]!=b[(p+2)%3])return 0;
    int u=a[p],v=a[(p+1)%3],up=b[p],vp=b[(p+1)%3];
    return mod3(-u-v)==mod3(-up-vp)?L[mod3(v-u)][mod3(vp-up)]:0;
}
static void operators(const int L[3][3]){
    for(int p=0;p<3;p++) for(int x=0;x<27;x++) for(int i=0;i<3;i++){
        int result=0,logical=0;
        for(int y=0;y<27;y++)result+=physical(p,L,x,y)*B(y,i);
        for(int j=0;j<3;j++)logical+=B(x,j)*L[j][i];
        need(result==logical);emit(result);
    }
}
static void all(void){
    for(int p=0;p<3;p++){
        int seen[27]={0};
        for(int s=0;s<3;s++)for(int w=0;w<3;w++)for(int z=0;z<3;z++){
            int k=cyidx(p,mod3(w+s),mod3(w+2*s),z);
            need(!seen[k]);seen[k]=1;
        }
    }
    for(int i=0;i<3;i++)for(int j=0;j<3;j++){
        int g=0;for(int x=0;x<27;x++)g+=B(x,i)*B(x,j);
        need(g==(i==j?3:0));emit(g);
    }
    for(int i=0;i<9;i++){int e[3][3]={{0}};e[i/3][i%3]=1;plane(e);}
    for(int i=0;i<729;i++){
        int q[6], n=i, d=0;
        for(int j=5;j>=0;j--){q[j]=n%3-1;n/=3;d+=q[j]*q[j];}
        if(d)state(q);
    }
    for(int i=0;i<9;i++){int e[3][3]={{0}};e[i/3][i%3]=1;operators(e);}
    int L[3][3]={{0,0,0},{0,1,0},{0,0,2}};
    need(!valid(idx(0,0,1)));
    need(physical(0,L,idx(0,0,1),idx(0,0,1))==0);
    need(physical(1,L,idx(0,0,1),idx(0,0,1))==1);
    const int x[2]={0,0}, y[2]={0,1};
    need(x[0]==y[0] && x[1]!=y[1]);
}
int main(int argc,char **argv){
    if(argc==2&&!strcmp(argv[1],"startup")){puts("ready");return 0;}
    if(argc==2&&!strcmp(argv[1],"all")){all();return 0;}
    if(argc==8&&!strcmp(argv[1],"state")){
        int q[6];for(int i=0;i<6;i++){
            char *end;errno=0;long v=strtol(argv[i+2],&end,10);
            need(!errno&&end!=argv[i+2]&&!*end&&v>=-1&&v<=1);q[i]=(int)v;
        }
        state(q);return 0;
    }
    return 2;
}
