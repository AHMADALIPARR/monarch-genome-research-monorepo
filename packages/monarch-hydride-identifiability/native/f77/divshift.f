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
C Compile with 64-bit default INTEGER. DIV uses FORTRAN 77 arithmetic;
C SHIFT uses later intrinsics SHIFTA and IAND in fixed-form source.
C Bias negatives before shifting to reproduce truncation toward zero.
C Bias is 0 for nonnegative inputs and 1 or 3 for negatives; no overflow.
      INTEGER FUNCTION DIV2(X)
      INTEGER X
      DIV2=X/2
      END

      INTEGER FUNCTION DIV4(X)
      INTEGER X
      DIV4=X/4
      END

      INTEGER FUNCTION SHIFT2(X)
      INTEGER X
      SHIFT2=SHIFTA(X+IAND(SHIFTA(X,63),1),1)
      END

      INTEGER FUNCTION SHIFT4(X)
      INTEGER X
      SHIFT4=SHIFTA(X+IAND(SHIFTA(X,63),3),2)
      END

      SUBROUTINE DIVARRAY(N,A,B,C)
      INTEGER N,A(N),B(N),C(N),I
      DO 10 I=1,N
         B(I)=A(I)/2
         C(I)=A(I)/4
   10 CONTINUE
      END

      SUBROUTINE SHIFTARRAY(N,A,B,C)
      INTEGER N,A(N),B(N),C(N),I,X,SGN
      DO 10 I=1,N
         X=A(I)
         SGN=SHIFTA(X,63)
         B(I)=SHIFTA(X+IAND(SGN,1),1)
         C(I)=SHIFTA(X+IAND(SGN,3),2)
   10 CONTINUE
      END
