<!--
========================================================================
SOVEREIGN LEVIATHAN NODE LICENSE
License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
========================================================================

This file is a covered work under the GNU Affero General Public License,
version 3, together with the Sovereign Leviathan additional terms.

Hark, though this node be but a spark,
Its covenant endureth through the dark.

Ignorantia juris non excusat.
-->

# Fixed-form FORTRAN 77 arithmetic replay

The existing free-form Fortran 2018 kernels are unchanged. The fixed-form
ports use explicit scalar loops, subroutines, and 2×2 integer matrices,
with six-column labels and the 72-column statement boundary. GNU Fortran's
`-fdefault-integer-8` selects signed 64-bit integers; FORTRAN 77 itself did
not standardize a 64-bit INTEGER kind. The `I0` output edit descriptor is
a later language feature used to preserve the existing decimal output bytes.
The arithmetic benchmark's `GETARG`, `BIT_SIZE`, `SHIFTA` and `IAND` are
also extensions or later-standard intrinsics, not ANSI FORTRAN 77.
No historical compiler is asserted: both source dialects use the same
GNU Fortran 14.2.0 native compiler.

## Power-of-two division

For nonnegative integers one right shift divides by 2; two divide by 4.
Signed truncation differs from a bare arithmetic shift for negative odd
inputs. For example, `-3/2=-1`, whereas `SHIFTA(-3,1)=-2`.
The corrected form for 64-bit integers is

```fortran
      Q2=SHIFTA(X+IAND(SHIFTA(X,63),1),1)
      Q4=SHIFTA(X+IAND(SHIFTA(X,63),3),2)
```

The bias is zero for nonnegative X and 1 or 3 for negative X, respectively.
It therefore cannot overflow even at the signed minimum or maximum.
This is a truncating integer operation, not exact rational division.
For the thermal recovery equations and spectral half-weights, the
existing numerator/denominator representation must be retained whenever
the quotient is nonintegral. Variable denominators are not replaced
by a bit shift.

On x86-64, GNU Fortran already strength-reduces integer literal divisions.
Observed `objdump -d` of the `-O3` scalar object (no runtime checks):

```asm
div2_ and shift2_:
  mov  rdx, [rdi]
  mov  rax, rdx
  shr  rax, 63
  add  rax, rdx
  sar  rax, 1
  ret

div4_:
  mov  rdx, [rdi]
  test rdx, rdx
  lea  rax, [rdx+3]
  cmovns rax, rdx
  sar  rax, 2
  ret

shift4_:
  mov  rdx, [rdi]
  mov  rax, rdx
  sar  rax, 63
  and  eax, 3
  add  rax, rdx
  sar  rax, 2
  ret
```

Neither literal division uses IDIV. For division by two the plain and
explicit shift implementations have identical instruction bytes apart
from their addresses and alignment. For division by four the compiler
chooses a different sign-correction sequence.

## Correctness

| Fixture | Result |
| --- | ---: |
| Hydride decimal records | 70,007 byte-identical |
| Isospectral decimal records | 6,603 byte-identical |
| Scalar signed values, both divisors | 131,072 |
| Array values, each implementation, both divisors | 1,048,576 |
| Array workload: 32 passes, two quotients per input | 67,108,864 |
| Array replay checksum | 254393010 |

The hydride and isospectral output hashes match the already committed
PR #45 pins. The scalar checks exhaust the stated contiguous range,
while the array replay includes signed 64-bit extrema and adjacent
values. These are runtime checks, not a new Coq theorem or an empirical
material calibration.

## Benchmarks

| Workload | Variant | Unpinned median (ms) | CPU 0 median (ms) | CPU 0 min–max (ms) |
| --- | --- | ---: | ---: | ---: |
| Hydride replay | Fortran 2018 | 25.715 | 20.748 | 18.968–28.310 |
| Hydride replay | Fixed form | 25.641 | 20.369 | 19.158–24.168 |
| Isospectral replay | Fortran 2018 | 5.469 | 5.976 | 3.695–10.610 |
| Isospectral replay | Fixed form | 6.798 | 4.306 | 2.035–8.043 |
| Array /2, /4 | Literal division | 321.218 | 251.757 | 213.488–412.016 |
| Array /2, /4 | Corrected shifts | 225.056 | 292.493 | 212.497–377.431 |

Both benchmark series matched all output checksums (84/84 timed
batches total). [Unpinned records](fortran77-benchmarks-unpinned.csv) and
[CPU-0 pinned records](fortran77-benchmarks-pinned.csv) retain wall time,
peak RSS and SHA-256 for every run. Peak RSS in the pinned series:
1,040 KiB for either hydride dialect; 1,036/1,040 KiB for modern/legacy
isospectral; 25,620 KiB for either array variant.

Measured 2026-12-31 UTC on Linux x86-64, Intel Xeon Platinum 8573C, GCC
and GNU Fortran 14.2.0. For each series, seven fresh processes per variant,
alternating order after an untimed replay; `-O3 -Wall -Wextra -Werror
-fcheck=all` for both dialects. The array benchmark performs equal
32-pass workloads with a separate compiled kernel object, not one scalar
operation per process. Timings cover process startup, initialization,
array passes and checksum/output. Runtime ranges overlap substantially;
the apparent shift advantage reverses on pinning. These measurements do
not establish a portable speed advantage. Prefer exact division or
numerator/denominator arithmetic unless smaller machine-specific
benchmarks demonstrate a reproducible benefit.

```sh
make check-fortran77
make bench-fortran77
taskset -c 0 make bench-fortran77   # Linux affinity, where available
make inspect-fortran77
```

The last command disassembles the object for the current architecture.
ARM64/Jetson machine-code and timings were not measured.
