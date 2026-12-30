# Astronomical CLEAN reconstruction

A finite synthetic benchmark inspired by Högbom CLEAN. The model is a periodic
square astronomical brightness array with a deliberately singular, integer
cross-stencil beam. It is **not** the EHT observation operator, a black-hole
image, or a reproduction of EHT observational results.

![Synthetic crescent truth, dirty observation, recovered components and signed residual](fixtures/crescent.svg)

The panels are generated from the same native crescent replay used by the test
gate. Each panel is independently scaled; orange denotes negative values. The
component model is not a restored image. The dirty beam and residual retain
their native units (four times the peak-normalized convolution).

## Operator and conservation

```text
Synthetic brightness -> circular beam -> dirty image
                                          |
                           max-|residual| component
                                          |
                         +----------------+--------------+
                         |                               |
                    component model                 signed residual
                         |                               |
                         +---- beam(model) + residual ---+
                                          |
                                    dirty roundtrip
```

For image coordinates on an even square torus, the beam is

    B(x)[r,c] = 4*x[r,c] + x[r-1,c] + x[r+1,c] + x[r,c-1] + x[r,c+1].

The peak-normalized beam is B/4. Starting with M=0 and R=B(I), each
iteration finds the first row-major index maximizing |R|, sets
a=trunc(R[p]/8), adds a at p to M, and subtracts B(a delta_p) from R.
This is a quantized half-gain Högbom-style update: the dirty buffer is
scaled by four, the central weight is four, and division is toward zero.
A zero amplitude leaves the state unchanged; the fixed iteration budget
still emits a trace entry. No restoring beam, visibility calibration,
noise model, positivity enforcement of the estimated model, or convergence
claim is included.

The Coq rational point-component model proves D = B*M + R pointwise
after any finite sequence of component additions for any fixed beam.
It is independent of the peak-selection strategy. The native code asserts
the corresponding integer identity at every iteration; it is cross-tested,
not extracted from Coq. Accepted native dimensions are even squares from
4 to 64; iteration count 0 to 256; brightness integers 0 to 128.
Each runtime rejects a model or residual exceeding 2^40 in magnitude;
the next finite stencil and update stay inside exact binary64 integer
range under these guards. Fortran uses int64.

## What an observation cannot identify

For a two-pixel periodic beam [1,1], both nonnegative sources (1,0) and
(0,1) produce (1,1). Reusing the divisor-sum operator in
[RamanujanSums.v](../monarch-symbolic-geometry/proofs/RamanujanSums.v),
c_2 = (1,-1) is an exact invisible mode. No decoder of the observation
alone reconstructs both sources. Adding the signed independent probe
x0-x1 to the sum x0+x1 gives the division-free decoder
2*x0 = sum+diff, 2*x1 = sum-diff.

The two-dimensional cross beam has an analogous checkerboard null mode:
a cell of value h has four neighbors -h, so its response is zero.
Adding or removing that signed field from a constant background gives
the same dirty observation, and can preserve nonnegative brightness.
The native runners check the checkerboard cancellation on each fixture.
A zero residual proves a fit to the dirty image, not recovery of the
underlying brightness. A Ramanujan signature computed from the same
observations is not an independent measurement.

## Validation

```sh
make check-eht-reconstruction
make bench-eht-reconstruction
```

Requires Coq, GNU Fortran, CBQN (BQN), a C compiler for the existing
benchmark timer, and standard shell utilities. Set COQC, FC, CBQN, CC as
needed. No Python or external astronomical data is required.

On Coq 8.20.1 / OCaml 5.3.0, 13 new assumption checks and nine reused
Ramanujan checks closed under the global context. No admitted theorem or
new axiom. The gate verifies four 32×32 fixtures, 128 iterations each,
6 invalid-input rejections, and 13,312 integer outputs identical across
the two backends, including all dirty/model/residual cells and all
component traces. The four output digests are pinned in
[expected.sha256](fixtures/expected.sha256).

| Fixture | Initial residual squared norm | Final residual squared norm |
| --- | ---: | ---: |
| Point | 327680 | 20 |
| Double | 512000 | 40 |
| Ring | 20422656 | 329620 |
| Crescent | 74225664 | 8649538 |

The [raw benchmark](benchmark.csv) records seven timed fresh-process
batches per workload/backend, alternating execution order. Each measured
fixture batch repeats the full 128-iteration replay eight times, with
conservation and bounds checked during each replay. The final output is
compared byte-for-byte against the single-replay reference. Startup is
measured separately (imports/loading included); build time is excluded.
The shared existing POSIX measurement harness reports monotonic wall
time and peak child RSS. There are no floating-point image tolerances:
all records match exactly.

| Batch | CBQN median (ms) | Fortran median (ms) | CBQN max RSS (KiB) | Fortran max RSS (KiB) |
| --- | ---: | ---: | ---: | ---: |
| Startup | 7.537 | 2.820 | 4368 | 1048 |
| Point | 16.474 | 41.802 | 4624 | 1052 |
| Double | 24.383 | 49.281 | 4624 | 1052 |
| Ring | 23.014 | 59.719 | 4624 | 1052 |
| Crescent | 21.868 | 44.069 | 4624 | 1052 |

All 70 timed outputs matched their expected records. Measured 2026-12-30
UTC, Linux x86-64, Intel Xeon Platinum 8573C, GNU Fortran 14.2.0
(-O3 -fcheck=all), CBQN c7604dc (native x86-64, FFI disabled).
This is a checked end-to-end workload comparison, not a language-wide
ranking or a benchmark on ARM64/Jetson. No EHT data have been ingested.

## Scientific references

- Högbom, J. A. (1974), [Aperture Synthesis with a Non-Regular Distribution of Interferometer Baselines](https://ui.adsabs.harvard.edu/abs/1974A%26AS...15..417H/abstract).
- EHT Collaboration (2019), [First M87 Event Horizon Telescope Results IV: Imaging the Central Supermassive Black Hole](https://arxiv.org/abs/1906.11241).
- [CASA synthesis imaging documentation](https://casadocs.readthedocs.io/en/v6.7.0/notebooks/synthesis_imaging.html).
- [NIST DLMF §27.10, periodic number-theoretic functions](https://dlmf.nist.gov/27.10).

The proposed Ramanujan analysis is a separate experiment, not a claim
that EHT uses this kernel or that its image reconstruction is equivalent
to the symbolic geometry model.
