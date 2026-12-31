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

# Hydride thermal-lag identifiability

```sh
sh packages/monarch-hydride-identifiability/check.sh
```

Requires Coq (`COQC`, default `coqc`), CBQN (`CBQN`, default `BQN`), and a Fortran 2018 compiler (`FC`, default `gfortran`). No network is used by the check. All exact arithmetic is over Coq rationals or bounded integer-valued native fixtures.

Let the recorded sensor's temperature be an affine ramp `M(t)=M₀+s t`. For the model `τ T′=M−T`, with sample temperature `T`, the steady affine solution is `T=M−τs`. The proof checks its affine increment, balance and unique offset in the affine class, not transient decay or whether a real apparatus obeys this ODE. At the crossing `T=Tc`, the recorded warming temperature is `Tc+τrw`; the recorded cooling temperature is `Tc−τrc`. Here `rw,rc≥0` are rate magnitudes.

| Input | Identifiable within the stated model |
| --- | --- |
| Equal-magnitude rate, unknown, zero intrinsic separation | Midpoint `(W+C)/2` and lag product `τr=(W−C)/2`, not `τ` or `r` separately. The Coq no-decoder proof uses a collision between positive parameter pairs. |
| Known, possibly unequal `rw,rc`, no intrinsic separation | `τ=(W−C)/(rw+rc)` and `Tc=(rc W+rw C)/(rw+rc)` when `rw+rc≠0`. |
| Two distinct known symmetric rates, stable apparatus, constant intrinsic separation `h` | For `D_i=W_i−C_i=h+2τr_i`, `τ=(D₂−D₁)/(2(r₂−r₁))` and `h=(r₂D₁−r₁D₂)/(r₂−r₁)`. Repeating one rate cannot identify both. |

If the gap errors satisfy `|δD_i|≤ε_i` and rates are known exactly, the lag error is at most `(ε₁+ε₂)/(2|r₂−r₁|)` and the intercept error is at most `(r₂ε₁+r₁ε₂)/|r₂−r₁|` for nonnegative rates. Coq checks the cross-multiplied inequalities. These are deterministic error bounds, not confidence intervals. A third matched rate and independent temperature calibration can test the affine model rather than merely solve its two-parameter system.

## Evidence boundary

[Song et al., Nature, 16 Dec 2026](https://doi.org/10.1038/s41586-026-11438-y) reported separate **maximum zero-resistance temperatures** of 287 K on warming and 262 K on cooling. These are not an onset measure or a verified matched experiment at equal rates. Inserting those two numbers into the conditional symmetric, zero-intrinsic-gap formula gives **274.5 K** and **12.5 K** for the midpoint and lag product, not a material estimate. The same 25 K gap can arise algebraically with pure lag or constant intrinsic separation. See [provenance](evidence/provenance.md).

## Verification

The target compiles the 20 Coq theorems and requires `Print Assumptions` to report each closed. The two native implementations each assert eight fixed conditions and replay every combination of `h=0..3`, `τ=0..8`, `r₁,r₂=1..9`, including both rate orders and equal rates, and the four error corners `e₁=±3,e₂=±4`. The 11,664 cases produce six signed decimal scalars each: lag numerator/denominator, intrinsic separation numerator/denominator, and the two scaled error residuals. The target compares all 70,007 output lines and checks the recorded digest. Equal-rate rows are singular; their zero denominators are preserved and never divided. No experimental curves or fitted temperatures are used.

[Fixed-form native replay and division/shift comparison](../../docs/FORTRAN77-REPLAY.md):
`make check-fortran77`, `make bench-fortran77`.
