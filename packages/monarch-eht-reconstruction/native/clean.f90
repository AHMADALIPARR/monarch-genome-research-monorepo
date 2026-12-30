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
module clean_kernel
  use iso_fortran_env, only: int64
  implicit none
contains
  function beam(x,n) result(y)
    integer, intent(in) :: n
    integer(int64), intent(in) :: x(n*n)
    integer(int64) :: y(n*n)
    integer :: r,c,i
    do r=0,n-1
      do c=0,n-1
        i=r*n+c+1
        y(i)=4*x(i)+x(modulo(r-1,n)*n+c+1)+x(modulo(r+1,n)*n+c+1) &
             +x(r*n+modulo(c-1,n)+1)+x(r*n+modulo(c+1,n)+1)
      end do
    end do
  end function
  subroutine run(truth,n,steps,m,residual,trace)
    integer, intent(in) :: n,steps
    integer(int64), intent(in) :: truth(n*n)
    integer(int64), intent(out) :: m(n*n),residual(n*n),trace(2*steps)
    integer(int64) :: dirty(n*n),delta(n*n),a
    integer :: k,i
    dirty=beam(truth,n)
    m=0
    residual=dirty
    do k=1,steps
      i=maxloc(abs(residual),dim=1)
      a=residual(i)/8_int64
      delta=0
      delta(i)=a
      m=m+delta
      residual=residual-beam(delta,n)
      if(any(dirty/=beam(m,n)+residual)) error stop 'conservation'
      if(any(abs(m)>2_int64**40).or.any(abs(residual)>2_int64**40)) error stop 'range'
      trace(2*k-1)=i-1
      trace(2*k)=a
    end do
  end subroutine
end module

program replay
  use clean_kernel
  implicit none
  character(4096) :: filename,arg
  integer :: n,steps,u,i,k,reps,stat
  integer(int64),allocatable :: truth(:),m(:),residual(:),trace(:),checker(:)
  call get_command_argument(1,filename)
  if(trim(filename)=='startup') then
    print '(A)', 'ready'
    stop
  end if
  if(command_argument_count()/=2) error stop 'usage: clean FIXTURE REPETITIONS'
  call get_command_argument(2,arg)
  read(arg,*,iostat=stat) reps
  if(stat/=0) error stop 'invalid repetitions'
  if(reps<1.or.reps>1000) error stop 'invalid repetitions'
  open(newunit=u,file=trim(filename),status='old',action='read')
  read(u,*) n
  read(u,*) steps
  if(n<4.or.n>64.or.modulo(n,2)/=0.or.steps<0.or.steps>256) error stop 'invalid dimensions'
  allocate(truth(n*n),m(n*n),residual(n*n),trace(2*steps),checker(n*n))
  do i=1,n*n
    read(u,*) truth(i)
    if(truth(i)<0.or.truth(i)>128) error stop 'invalid pixel'
    checker(i)=1-2*modulo((i-1)/n+modulo(i-1,n),2)
  end do
  read(u,*,iostat=stat)
  if(stat>=0) error stop 'extra fixture data'
  close(u)
  if(modulo(n,2)==0) then
    if(any(beam(checker,n)/=0)) error stop 'checkerboard null mode'
  end if
  do k=1,reps
    call run(truth,n,steps,m,residual,trace)
  end do
  print '(I0)', beam(truth,n),m,residual,trace
end program
