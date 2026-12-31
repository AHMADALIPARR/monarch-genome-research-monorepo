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
      PROGRAM DRIVER
      INTEGER N,ROUNDS
      PARAMETER (N=1048576,ROUNDS=32)
      INTEGER A(N),B(N),C(N),I,K,X,MINI,MAXI,ACC,DIV2,DIV4
      INTEGER SHIFT2,SHIFT4
      CHARACTER*8 MODE
      CALL GETARG(1,MODE)
      IF (BIT_SIZE(I).NE.64) STOP 1
      MAXI=9223372036854775807
      MINI=-MAXI-1
      DO 10 I=1,N
         A(I)=MOD(I*104729,4294967296)-2147483648
   10 CONTINUE
      A(1)=MINI
      A(2)=MINI+1
      A(3)=MINI+2
      A(4)=MINI+3
      A(5)=MAXI
      A(6)=MAXI-1
      A(7)=MAXI-2
      A(8)=MAXI-3
      A(9)=0
      IF (MODE.EQ.'check') THEN
         IF (SHIFT2(-3).NE.-1) STOP 2
         IF (SHIFTA(-3,1).NE.-2) STOP 2
         IF (SHIFT4(-3).NE.0) STOP 3
         IF (SHIFTA(-3,2).NE.-1) STOP 3
         DO 20 X=-65536,65535
            IF (DIV2(X).NE.SHIFT2(X)) STOP 4
            IF (DIV4(X).NE.SHIFT4(X)) STOP 5
   20    CONTINUE
         CALL DIVARRAY(N,A,B,C)
         DO 25 I=1,N
            IF (B(I).NE.A(I)/2.OR.C(I).NE.A(I)/4) STOP 10
   25    CONTINUE
         CALL SHIFTARRAY(N,A,B,C)
         DO 30 I=1,N
            IF (B(I).NE.A(I)/2.OR.C(I).NE.A(I)/4) STOP 6
   30    CONTINUE
         IF (B(1).NE.-4611686018427387904) STOP 7
         IF (C(1).NE.-2305843009213693952) STOP 8
         WRITE(*,100) N,131072
         STOP
      ELSE IF (MODE.EQ.'divide') THEN
         DO 40 K=1,ROUNDS
            CALL DIVARRAY(N,A,B,C)
   40    CONTINUE
      ELSE IF (MODE.EQ.'shift') THEN
         DO 50 K=1,ROUNDS
            CALL SHIFTARRAY(N,A,B,C)
   50    CONTINUE
      ELSE
         STOP 9
      ENDIF
C Bounded checksum avoids signed overflow even at the int64 extremes.
      ACC=0
      DO 60 I=1,N
         ACC=MOD(ACC+MOD(B(I),1000000007)+MOD(C(I),1000000007),
     1       1000000007)
   60 CONTINUE
      WRITE(*,100) N,ROUNDS,ACC
  100 FORMAT(I0)
      END
