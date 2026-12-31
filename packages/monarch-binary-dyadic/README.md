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
========================================================================
-->

# Binary dyadic arithmetic

A temperature pair of integer numerators `W,C` at scale `2^-k` has exact
midpoint and signed half-gap numerators `W+C,W-C` at scale `2^-(k+1)`.
For `k=0`, the conditional 287 K / 262 K fixture is represented by
549 and 25 with one fractional bit. No integer division, rounding or
floating-point operation occurs in the arithmetic kernel.

The prior [thermal model](../monarch-hydride-identifiability/README.md)
already uses exact scaled integers and general rational recovery.
This benchmark changes storage width and layout, not the physical model.
Non-dyadic ratios retain numerator and denominator; no approximation
or empirical calibration is implied.

## Representations

| Backend | Input / output storage | Notes |
| --- | --- | --- |
| Fortran 64 | signed 64-bit | Independent vector reference for the same numerator identity |
| Fortran 32 | signed 32-bit | Width comparison within one compiler |
| C scalar 32 | signed 32-bit | Vectorization disabled |
| AVX2 | eight signed 32-bit lanes | Runtime feature check, scalar fallback |
| Bitplanes | 32 planes × 64 independent values | Bit-sliced carry and borrow |

All implementations accept the same signed inputs in [-2³⁰,2³⁰−1].
The sum fits [-2³¹,2³¹−2], the difference fits [-2³¹+1,2³¹−1].
Admission rejects the entire batch if either value is outside the
specified range; the checked narrowing writes nothing on failure.
This conservative square bound does not assert that every possible
wider pair must overflow. Compute kernels require admitted inputs and
distinct buffers of the specified length.

Bitplane addition for each lane uses `p=a XOR b`, output `p XOR carry`,
then `carry=(a AND b) OR (p AND carry)`. Subtraction uses
`p XOR borrow`, then `borrow=(NOT a AND b) OR (NOT p AND borrow)`.
Each bitwise operation acts on 64 independent values in parallel.
The carry/borrow chain is essential; an isolated XOR is addition
in F₂, not addition of binary integers. Tail lanes are zero-padded,
and output decoding uses signed two's-complement values.

[DyadicArithmetic.v](coq/DyadicArithmetic.v) proves 15 closed results:
range safety, exact recovery and injectivity, the thermal fixture and
odd-numerator obstruction, the two full-bit truth tables, arbitrary
equal-length carry/borrow conservation, and uniqueness of the signed
representative modulo 2³². These are mathematical statements about
the specified arithmetic, not a compiler-level proof of the C object.

## Verification

```sh
make check-binary-dyadic
taskset -c 0 make bench-binary-dyadic   # Linux affinity where available
```

Overrides: `COQC`, `CC`, `FC`. Coq 8.20.1, OCaml 5.3.0,
GCC/GNU Fortran 14.2.0. The check first reruns the existing Fortran
thermal replay and verifies its 70,007-record pin. All new backends
are checked elementwise against the exact 64-bit integer arithmetic:
130 positive tail sizes, 16,384 exhaustive small pairs, 1,048,583 seeded
pairs with signed extremes, and four transactional invalid-input cases.
The AVX2 path ran on the recorded x86-64 host. On other architectures
the scalar and bitplane paths are available; no ARM64 run is claimed.

Canonical little-endian output (two signed 32-bit numerators per pair):
8,388,664 bytes, SHA-256
`babffa62a87e31726e34ad641fa208418b90a27b1bdde83ee4c54af1ed44ced8`.
Each timed result was checked per element, then hashed outside the
timed region (FNV-1a-64 `27e5531dc5244bb9`).

## Compute-only timing

| Backend | Preliminary median (ms) | Final median (ms) | Final range (ms) |
| --- | ---: | ---: | ---: |
| Fortran 64 | 294.410 | 229.389 | 190.773–565.688 |
| Fortran 32 | 105.877 | 99.416 | 94.721–144.956 |
| C 32 scalar | 124.121 | 111.687 | 88.989–228.735 |
| AVX2 | 119.590 | 105.080 | 71.388–119.666 |
| Prepacked bitplanes | 87.325 | 70.395 | 61.022–86.941 |

One batch is 32 passes over 1,048,583 pairs (33,554,656 pairs,
67,109,312 numerator operations). Bitplane conversion is deliberately
outside these five computational timings and measured separately:

| Conversion (one pass, both arrays) | Preliminary median (ms) | Final median (ms) |
| --- | ---: | ---: |
| Pack input arrays | 183.816 | 145.978 |
| Unpack output arrays | 190.401 | 141.547 |

Measured on Dec 31, 2026 UTC, Linux x86-64, Intel Xeon Platinum 8573C,
CPU 0 pinned; all arithmetic components compiled -O3, Fortran with
-fcheck=all, scalar C with -fno-tree-vectorize, AVX2 explicit intrinsics.
Two separate series of seven warmed batches per variant (forward/reverse
order alternating), all 98 timed outputs matched the exact record.
The final benchmark process peak RSS was 66,440 KiB, covering ALL
allocated representations and reference arrays, not a per-backend
measurement. Per-element storage is 8 bytes per 64-bit array or 4 bytes
per 32-bit array (including bitplanes, except padded tail lanes).

Both timing series exclude input generation, admission, allocation,
serialization, output validation, hashing, printing and interpreter startup
from the timed region. Pack and unpack are measured in dedicated rows,
not hidden inside the kernel figure. [Preliminary rows](benchmark-preliminary.csv)
and [final rows](benchmark.csv) preserve every observed time. The
prepacked bitplane kernel had the smallest median, but input/output
transposition dominates a single pass with conventional array layout.
No portable speed superiority or material discovery follows from the
synthetic replay.
