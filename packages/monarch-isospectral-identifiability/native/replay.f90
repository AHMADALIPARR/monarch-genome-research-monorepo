! ========================================================================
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
! ========================================================================

program isospectral_replay
  use, intrinsic :: iso_fortran_env, only: int64
  implicit none
  integer(int64) :: a(2,2), b(2,2), id(2,2), p(2,2)
  integer(int64) :: s(2,2), t(2,2), am(2,2), bm(2,2), x, y, w0, w1
  integer :: k

  ! Column-major storage, with exact integer numerators for 2H.
  a = reshape([0_int64,0_int64,0_int64,2_int64], [2,2])
  b = 1_int64
  id = reshape([1_int64,0_int64,0_int64,1_int64], [2,2])
  p = reshape([1_int64,0_int64,0_int64,0_int64], [2,2])
  s = reshape([1_int64,-1_int64,1_int64,1_int64], [2,2])
  t = transpose(s)
  if (any(matmul(a,a) /= 2_int64*a) .or. any(matmul(b,b) /= 2_int64*b)) stop 1
  if (any(matmul(s,t) /= 2_int64*id) .or. any(matmul(t,s) /= 2_int64*id)) stop 2
  if (any(matmul(matmul(s,a),t) /= 2_int64*b)) stop 3
  if (det(a) /= 0 .or. det(b) /= 0 .or. tr(a) /= 2 .or. tr(b) /= 2) stop 4
  if (tr(matmul(a,p)) /= 0 .or. tr(matmul(b,p)) /= 1) stop 5
  write (*,'(i0)') det(a), det(b), tr(a), tr(b), tr(matmul(a,p)), tr(matmul(b,p))

  am = id
  bm = id
  do k=0,20
    x = tr(am)
    y = tr(bm)
    if (x /= y .or. x /= merge(2_int64,2_int64**k,k==0)) stop 6
    write (*,'(i0)') k, x, y
    if (k < 20) then
      am = matmul(am,a)
      bm = matmul(bm,b)
    end if
  end do

  do w0=-16,16
    do w1=-16,16
      am = 2_int64*w0*id+(w1-w0)*a
      x = tr(am)
      bm = 2_int64*w0*id+(w1-w0)*b
      y = tr(bm)
      if (x /= y .or. x /= 2_int64*(w0+w1)) stop 7
      if (am(1,2) /= 0 .or. bm(1,2) /= w1-w0) stop 8
      write (*,'(i0)') w0, w1, x, y, am(1,2), bm(1,2)
    end do
  end do

contains
  pure function tr(m) result(r)
    integer(int64), intent(in) :: m(2,2)
    integer(int64) :: r
    r = m(1,1)+m(2,2)
  end function

  pure function det(m) result(r)
    integer(int64), intent(in) :: m(2,2)
    integer(int64) :: r
    r = m(1,1)*m(2,2)-m(1,2)*m(2,1)
  end function
end program
