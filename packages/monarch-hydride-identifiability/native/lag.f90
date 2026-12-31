! =======================================================================
! SOVEREIGN LEVIATHAN NODE LICENSE
! License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
! SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
! Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
! ========================================================================
!
! This file is a covered work under the GNU Affero General Public License,
! version 3, together with the Sovereign Leviathan additional terms.
!
! Hark, though this node be but a spark,
! Its covenant endureth through the dark.
!
! Ignorantia juris non excusat.
program thermal_lag
  use iso_fortran_env, only: int64
  implicit none
  integer(int64) :: a(2), b(2), c(2), d(3), e(4), f(4), g(2), h(2), p, q, r1, r2, eps1, eps2
  integer(int64) :: i, h0, tau, j, k, tErr, hErr, signs, ep, eq, accum, v(4)
  a = pair(549_int64, 25_int64)
  b = pair(549_int64, 2_int64*25_int64/2_int64)
  c = pair(549_int64, 2_int64*50_int64/4_int64)
  d = asymmetric(289_int64, 269_int64, 3_int64, 1_int64)
  r1 = 2_int64
  r2 = 6_int64
  p = gap(3_int64, 5_int64, r1)
  q = gap(3_int64, 5_int64, r2)
  e = recover(p,q,r1,r2)
  f = recover(p,p,r1,r1)
  eps1 = 3_int64
  eps2 = 4_int64
  g = [eps1+eps2, r2*eps1+r1*eps2]
  h = [p, gap(3_int64-2_int64*2_int64*r1,7_int64,r1)]
  if (any(a /= [574_int64,524_int64])) stop 1
  if (any(b /= a)) stop 2
  if (any(c /= a)) stop 3
  if (any(d /= [20_int64,1096_int64,4_int64])) stop 4
  if (any(e /= [40_int64,8_int64,12_int64,4_int64])) stop 5
  if (any(f /= 0_int64)) stop 6
  if (any(g /= [7_int64,26_int64])) stop 7
  if (any(h /= 23_int64)) stop 8
  write(*,'(i0)') a,b,c,d,e,f,g,h
  write(*,'(i0)') 11664
  i = 0_int64
  accum = 0_int64
  do h0=0,3
    do tau=0,8
      do j=1,9
        do k=1,9
          do signs=0,3
            ep = 3_int64*(2_int64*mod(signs/2_int64,2_int64)-1_int64)
            eq = 4_int64*(2_int64*mod(signs,2_int64)-1_int64)
            p = gap(h0,tau,j)
            q = gap(h0,tau,k)
            v = recover(p,q,j,k)
            if (v(1) /= tau*v(2) .or. v(3) /= h0*v(4)) stop 9
            if ((j==k) .neqv. (v(2)==0_int64)) stop 10
            tErr = q+eq-p-ep-v(1)
            hErr = k*(p+ep)-j*(q+eq)-v(3)
            if (abs(tErr)>7_int64 .or. abs(hErr)>3_int64*k+4_int64*j) stop 11
            write(*,'(i0)') v,tErr,hErr
            i = i+1_int64
            accum = accum + i*(sum([1_int64,3_int64,5_int64,7_int64]*abs(v)) &
              +11_int64*abs(tErr)+13_int64*abs(hErr))
          end do
        end do
      end do
    end do
  end do
  write(*,'(i0)') accum
contains
  pure function pair(tc2, lag2) result(out)
    integer(int64), intent(in) :: tc2, lag2
    integer(int64) :: out(2)
    out = [tc2+lag2, tc2-lag2]
  end function
  pure function gap(h0, tau, r) result(out)
    integer(int64), intent(in) :: h0, tau, r
    integer(int64) :: out
    out = h0 + 2_int64*tau*r
  end function
  pure function asymmetric(w,c,rw,rc) result(out)
    integer(int64), intent(in) :: w,c,rw,rc
    integer(int64) :: out(3)
    out = [w-c, rc*w+rw*c, rw+rc]
  end function
  pure function recover(d1,d2,r1,r2) result(out)
    integer(int64), intent(in) :: d1,d2,r1,r2
    integer(int64) :: out(4), dr
    dr = r2-r1
    out = [d2-d1, 2_int64*dr, r2*d1-r1*d2, dr]
  end function
end program thermal_lag
