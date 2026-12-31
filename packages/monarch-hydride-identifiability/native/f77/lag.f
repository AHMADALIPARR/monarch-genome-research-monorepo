C ====================================================================
C SOVEREIGN LEVIATHAN NODE LICENSE
C License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
C SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
C Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr,
C Bel Esprit D'Accord Irrevocable Trust.
C ====================================================================
C This file is a covered work under the GNU Affero General Public
C License, version 3, together with the Sovereign Leviathan
C additional terms.
C Hark, though this node be but a spark,
C Its covenant endureth through the dark.
C Ignorantia juris non excusat.
C ====================================================================
      PROGRAM LAG
      INTEGER A(2),B(2),C(2),D(3),E(4),F(4),G(2),H(2)
      INTEGER P,Q,R1,R2,EP1,EP2,I,J,K,H0,TAU,SIGNS,EP,EQ
      INTEGER TERR,HERR,ACC,V(4),GAP,L
      CALL PAIR(549,25,A)
      CALL PAIR(549,2*25/2,B)
      CALL PAIR(549,2*50/4,C)
      CALL ASYM(289,269,3,1,D)
      R1=2
      R2=6
      P=GAP(3,5,R1)
      Q=GAP(3,5,R2)
      CALL RECOV(P,Q,R1,R2,E)
      CALL RECOV(P,P,R1,R1,F)
      EP1=3
      EP2=4
      G(1)=EP1+EP2
      G(2)=R2*EP1+R1*EP2
      H(1)=P
      H(2)=GAP(3-2*2*R1,7,R1)
      IF (A(1).NE.574.OR.A(2).NE.524) STOP 1
      DO 10 L=1,2
         IF (B(L).NE.A(L)) STOP 2
         IF (C(L).NE.A(L)) STOP 3
         IF (H(L).NE.23) STOP 8
   10 CONTINUE
      IF (D(1).NE.20.OR.D(2).NE.1096.OR.D(3).NE.4) STOP 4
      IF (E(1).NE.40.OR.E(2).NE.8.OR.E(3).NE.12.OR.E(4).NE.4)
     1   STOP 5
      DO 20 L=1,4
         IF (F(L).NE.0) STOP 6
   20 CONTINUE
      IF (G(1).NE.7.OR.G(2).NE.26) STOP 7
      WRITE(*,100) A,B,C,D,E,F,G,H
      WRITE(*,100) 11664
      I=0
      ACC=0
      DO 70 H0=0,3
      DO 60 TAU=0,8
      DO 50 J=1,9
      DO 40 K=1,9
      DO 30 SIGNS=0,3
         EP=3*(2*MOD(SIGNS/2,2)-1)
         EQ=4*(2*MOD(SIGNS,2)-1)
         P=GAP(H0,TAU,J)
         Q=GAP(H0,TAU,K)
         CALL RECOV(P,Q,J,K,V)
         IF (V(1).NE.TAU*V(2).OR.V(3).NE.H0*V(4)) STOP 9
         IF ((J.EQ.K).NEQV.(V(2).EQ.0)) STOP 10
         TERR=Q+EQ-P-EP-V(1)
         HERR=K*(P+EP)-J*(Q+EQ)-V(3)
         IF (ABS(TERR).GT.7.OR.ABS(HERR).GT.3*K+4*J) STOP 11
         WRITE(*,100) V,TERR,HERR
         I=I+1
         ACC=ACC+I*(ABS(V(1))+3*ABS(V(2))+5*ABS(V(3))+
     1       7*ABS(V(4))+11*ABS(TERR)+13*ABS(HERR))
   30 CONTINUE
   40 CONTINUE
   50 CONTINUE
   60 CONTINUE
   70 CONTINUE
      WRITE(*,100) ACC
  100 FORMAT(I0)
      END

      SUBROUTINE PAIR(TC2,LAG2,OUT)
      INTEGER TC2,LAG2,OUT(2)
      OUT(1)=TC2+LAG2
      OUT(2)=TC2-LAG2
      END
      INTEGER FUNCTION GAP(H0,TAU,R)
      INTEGER H0,TAU,R
      GAP=H0+2*TAU*R
      END
      SUBROUTINE ASYM(W,C,RW,RC,OUT)
      INTEGER W,C,RW,RC,OUT(3)
      OUT(1)=W-C
      OUT(2)=RC*W+RW*C
      OUT(3)=RW+RC
      END
      SUBROUTINE RECOV(D1,D2,R1,R2,OUT)
      INTEGER D1,D2,R1,R2,OUT(4),DR
      DR=R2-R1
      OUT(1)=D2-D1
      OUT(2)=2*DR
      OUT(3)=R2*D1-R1*D2
      OUT(4)=DR
      END
