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
      PROGRAM SPECTRAL
      INTEGER A(2,2),B(2,2),ID(2,2),P(2,2),S(2,2),T(2,2)
      INTEGER AM(2,2),BM(2,2),TMP(2,2),U(2,2)
      INTEGER I,J,K,W0,W1,X,Y,TR,DET,EXPECTED,AP,BP
      DATA A/0,0,0,2/,B/1,1,1,1/,ID/1,0,0,1/
      DATA P/1,0,0,0/,S/1,-1,1,1/
      DO 20 J=1,2
      DO 10 I=1,2
         T(I,J)=S(J,I)
   10 CONTINUE
   20 CONTINUE
      CALL MUL(A,A,TMP)
      CALL EQSCALE(TMP,A,2,1)
      CALL MUL(B,B,TMP)
      CALL EQSCALE(TMP,B,2,1)
      CALL MUL(S,T,TMP)
      CALL EQSCALE(TMP,ID,2,2)
      CALL MUL(T,S,TMP)
      CALL EQSCALE(TMP,ID,2,2)
      CALL MUL(S,A,TMP)
      CALL MUL(TMP,T,U)
      CALL EQSCALE(U,B,2,3)
      IF (DET(A).NE.0) STOP 4
      IF (DET(B).NE.0) STOP 4
      IF (TR(A).NE.2) STOP 4
      IF (TR(B).NE.2) STOP 4
      CALL MUL(A,P,TMP)
      AP=TR(TMP)
      CALL MUL(B,P,TMP)
      BP=TR(TMP)
      IF (AP.NE.0.OR.BP.NE.1) STOP 5
      WRITE(*,100) DET(A),DET(B),TR(A),TR(B),AP,BP
      CALL COPY(ID,AM)
      CALL COPY(ID,BM)
      DO 30 K=0,20
         X=TR(AM)
         Y=TR(BM)
         EXPECTED=2**K
         IF (K.EQ.0) EXPECTED=2
         IF (X.NE.Y.OR.X.NE.EXPECTED) STOP 6
         WRITE(*,100) K,X,Y
         IF (K.LT.20) THEN
            CALL MUL(AM,A,TMP)
            CALL COPY(TMP,AM)
            CALL MUL(BM,B,TMP)
            CALL COPY(TMP,BM)
         ENDIF
   30 CONTINUE
      DO 70 W0=-16,16
      DO 60 W1=-16,16
      DO 50 J=1,2
      DO 40 I=1,2
         AM(I,J)=2*W0*ID(I,J)+(W1-W0)*A(I,J)
         BM(I,J)=2*W0*ID(I,J)+(W1-W0)*B(I,J)
   40 CONTINUE
   50 CONTINUE
         X=TR(AM)
         Y=TR(BM)
         IF (X.NE.Y.OR.X.NE.2*(W0+W1)) STOP 7
         IF (AM(1,2).NE.0.OR.BM(1,2).NE.W1-W0) STOP 8
         WRITE(*,100) W0,W1,X,Y,AM(1,2),BM(1,2)
   60 CONTINUE
   70 CONTINUE
  100 FORMAT(I0)
      END

      SUBROUTINE MUL(A,B,C)
      INTEGER A(2,2),B(2,2),C(2,2),I,J
      DO 20 J=1,2
      DO 10 I=1,2
         C(I,J)=A(I,1)*B(1,J)+A(I,2)*B(2,J)
   10 CONTINUE
   20 CONTINUE
      END

      SUBROUTINE COPY(A,B)
      INTEGER A(2,2),B(2,2),I,J
      DO 20 J=1,2
      DO 10 I=1,2
         B(I,J)=A(I,J)
   10 CONTINUE
   20 CONTINUE
      END

      SUBROUTINE EQSCALE(A,B,SCALE,CODE)
      INTEGER A(2,2),B(2,2),SCALE,CODE,I,J
      DO 20 J=1,2
      DO 10 I=1,2
         IF (A(I,J).NE.SCALE*B(I,J)) THEN
            WRITE(*,*) 'MATRIX ASSERTION',CODE
            STOP 20
         ENDIF
   10 CONTINUE
   20 CONTINUE
      END

      INTEGER FUNCTION TR(A)
      INTEGER A(2,2)
      TR=A(1,1)+A(2,2)
      END
      INTEGER FUNCTION DET(A)
      INTEGER A(2,2)
      DET=A(1,1)*A(2,2)-A(1,2)*A(2,1)
      END
