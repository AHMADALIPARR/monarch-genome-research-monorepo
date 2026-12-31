! ========================================================================
! SOVEREIGN LEVIATHAN NODE LICENSE
! License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
! SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
! Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
! ========================================================================
! This file is a covered work under the GNU Affero General Public License,
! version 3, together with the Sovereign Leviathan additional terms.
! Hark, though this node be but a spark,
! Its covenant endureth through the dark.
! Ignorantia juris non excusat.
! ========================================================================
! The scale is 2^-1; exact integer numerators only, as in PR #45.
subroutine ref64(n,w,c,m,l) bind(C,name="ref64")
  use iso_c_binding, only: c_size_t,c_int64_t
  implicit none
  integer(c_size_t),value :: n
  integer(c_int64_t),intent(in) :: w(n),c(n)
  integer(c_int64_t),intent(out) :: m(n),l(n)
  integer(c_size_t) :: i
  do i=1,n
    m(i)=w(i)+c(i)
    l(i)=w(i)-c(i)
  end do
end subroutine
subroutine ref32(n,w,c,m,l) bind(C,name="ref32")
  use iso_c_binding, only: c_size_t,c_int32_t
  implicit none
  integer(c_size_t),value :: n
  integer(c_int32_t),intent(in) :: w(n),c(n)
  integer(c_int32_t),intent(out) :: m(n),l(n)
  integer(c_size_t) :: i
  do i=1,n
    m(i)=w(i)+c(i)
    l(i)=w(i)-c(i)
  end do
end subroutine
