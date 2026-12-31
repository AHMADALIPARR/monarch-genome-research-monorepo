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

# Isospectral records and fixed-basis identifiability

```text
H1 = [0 0]          H2 = (1/2)[1 1]
     [0 1]                    [1 1]

Spectrum or spectral-function traces ──> same record
Fixed-basis P0 expectation            ──> 0 versus 1/2
```

Both matrices are symmetric projectors with trace 1 and characteristic
polynomial `x(x-1)`. The integer matrix with rows `(1,1)` and `(-1,1)`
conjugates H1 to H2. Its transpose is twice its inverse, so dividing it by
`sqrt(2)` gives a real orthogonal basis change.

[Isospectral.v](coq/Isospectral.v) uses the exact rational matrix and trace
operations in [TensorTrace.v](../monarch-factorization/coq/TensorTrace.v).
It proves that every positive trace moment is 1 and that each
`F(H) = a(I-H)+bH` has trace `a+b`. The two candidates cannot be
distinguished by a finite list of such traces, regardless of which rational
endpoint weights `(a,b)` are chosen. The full rational spectral-trace functions also coincide pointwise; no decoder respecting pointwise equality can distinguish the candidate labels. For the partition function,
the same two-eigenvalue identity over the reals gives
`Tr(exp(-βH)) = 1 + exp(-β)` under the usual spectral calculus.
The proof verifies its algebraic core over the rationals, not real
exponential calculus.

In the original basis, `Tr(H P0)` is 0 for H1 and 1/2 for H2, with
`P0 = diag(1,0)`. This distinguishes the two candidates, not arbitrary
Hamiltonians. Applying `F` to H1 and H2 gives off-diagonal responses
`0` and `(b-a)/2`, respectively. This applies componentwise to complex
spectral weights. For unitary time evolution it separates the fixed-basis
transition amplitudes whenever the two energy phases differ; equal phases
are a negative control. Neither an isospectral collision nor that one
probe identifies a general system's dynamics.

[MockThetaCongruence.v](../monarch-symbolic-geometry/proofs/MockThetaCongruence.v)
already checks the mock-theta congruence and exact residual. In a different
setting, [Dabholkar, Murthy and Zagier](https://arxiv.org/abs/1208.4074)
relate Fourier coefficients of a mock Jacobi form to single-centered
quarter-BPS black-hole degeneracies in specific N=4 string theories. No
identification of Monarch's finite matrix witness or mock-theta residual
with those degeneracies is asserted here.

## Verify

```sh
sh packages/monarch-isospectral-identifiability/check.sh
```

Override `COQC`, `CBQN`, and `FC` to use installed binaries. The check
requires Coq, CBQN and a GNU Fortran compiler; no dependency is skipped.
The matrix fixture uses independent native CBQN and Fortran arithmetic
for the integer numerators `2H`. It checks 21 moment orders (0–20) and
all 1,089 integer endpoint-weight pairs from −16 to 16, including equal
weights. The trace records use the scaled matrix or weights appropriate
to each row; off-diagonal separation is checked on the same scale.
Both runs compare 6,603 integer output lines byte for byte and verify
the recorded digest. All fixtures are synthetic.

[Fixed-form native replay and division/shift comparison](../../docs/FORTRAN77-REPLAY.md):
`make check-fortran77`, `make bench-fortran77`.
