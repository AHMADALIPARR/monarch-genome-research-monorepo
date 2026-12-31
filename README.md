# Monarch / Genome Research

[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)
[![Formal verification](https://img.shields.io/badge/Agda-2.9.0-6254a2.svg)](packages/monarch-stack-integration/README.md)
[![Array runtime](https://img.shields.io/badge/Array%20runtime-CBQN%20%2F%20Uiua-087e8b.svg)](packages/monarch-fibonacci-entanglement/README.md)

**Formal geometry · quantum information · genome ontology · native array scouts**

![Monarch genome, substrate models, formal verification and semantic integration architecture](docs/images/monarch-stack.svg)

| Agda source modules | Packages | Finite lattice edges | Quantum-mind RDF triples |
| ---: | ---: | ---: | ---: |
| 39 | 32 | 144 | 198 |

The research stack combines safe Agda models, native array computation, independently checked references and queryable provenance. GQC (Geometric Quantum Cognition), CWP (Cognitive Warp Pockets), and TRC (total resonance sum of a photon) are research concepts; the formal results concern specified abstract systems, not demonstrated biological or gravitational mechanisms.

## Array scouts — measured benchmarks

![CBQN, Uiua and Ruby benchmark medians for Fibonacci words and two-qubit states](docs/images/array-scout-benchmarks.svg)

| Workload | CBQN | Uiua | Ruby reference |
| --- | ---: | ---: | ---: |
| 12,000 Fibonacci words | **14.014 ms** | 255.047 ms | 782.437 ms |
| 65,536 two-qubit states | **101.235 ms** | 906.043 ms | 147.912 ms |

**42/42 timed batches matched their expected checksums.** CBQN was fastest on both workloads in the recorded run.

Measured 2026-12-28 UTC, Linux x86-64, Intel Xeon Platinum 8573C (CPU 0), Ruby 3.3.14, Uiua 0.19.1, CBQN `c7604dc`. Seven fresh processes per runtime/workload after warm-up; medians include startup, loading, allocation and reduction. Guard policies differ across implementations. These results are workload-specific, not language-wide rankings or biological simulations.

[Full benchmark methodology and ranges](packages/monarch-fibonacci-entanglement/BENCHMARKS.md) · [Array scout source](packages/monarch-fibonacci-entanglement/README.md)

```sh
make check-fibonacci-entanglement
make check-array-scouts
make check-uiua-scouts
make bench-array-scouts
```

## Fibonacci / entanglement / TRC

![Fibonacci substitution and exact product-state versus Bell-state information witnesses](docs/images/array-scout-information.svg)

Native CBQN and Uiua generate Fibonacci words and evaluate finite quantum-state arrays; Ruby is the independent oracle. CBQN additionally checks weighted-chain flux, joint probabilities and ZZ correlations. Equal marginal probabilities can conceal different pure-state concurrence.

| Information boundary | Formal model |
| --- | --- |
| Channel vs. conditional instrument | [ChannelWitness](packages/monarch-quantum-invariants/agda/ChannelWitness.agda) |
| Spectral populations vs. relative phase | [PhotonResonance](packages/monarch-quantum-invariants/agda/PhotonResonance.agda) |
| Full two-mode state reconstruction | [SpectralReconstruction](packages/monarch-quantum-invariants/agda/SpectralReconstruction.agda) |
| Hidden modes and differential probes | [SymmetryObservability](packages/monarch-topological-vortex/agda/SymmetryObservability.agda) |
| Noise and calibration independence | [CalibrationIndependentReconstruction](packages/monarch-topological-vortex/agda/CalibrationIndependentReconstruction.agda) |
| Fixed geometry vs. quantum channel | [GeometryChannel](packages/monarch-quantum-mind/agda/GeometryChannel.agda) |

## Symbolic geometry

![Deterministic constructions: Seed and Flower of Life, Metatron graph, Vesica Piscis, Sierpinski gasket and a periodic square lattice](packages/monarch-symbolic-geometry/geometry/constructions.svg)

Coordinate-generated constructions. The symbolic VM traces moves on square, hexagonal, periodic and explicit graphs; geometry and activation measurements are distinct.
On the 16,764,928-update periodic array fixture, median wall time was 15.447 ms (CBQN), 22.331 ms (C), and 240.063 ms (Uiua), including process startup. [Method, peak RSS and exact checksums](packages/monarch-symbolic-geometry/array-kernels/BENCHMARKS.md).

[Engine and original NB registry](packages/monarch-symbolic-geometry/README.md) · [Validation protocols](packages/monarch-symbolic-geometry/statistics/README.md)

```sh
make check-symbolic-geometry
make bench-symbolic-geometry
```

### Signed rupture lattice and emergent alphabet

<p align="center">
  <img src="packages/monarch-symbolic-geometry/rupture/monarch_rupture_lattice.gif" width="392" alt="Animated signed rupture masks on a 49 by 49 lattice; green entries and red exits">
</p>
<p align="center"><em>Recorded cellular-automaton rupture sequence: green = entry, red = exit. Native 49×49 GIF reconstructed from the signed coordinates and recorded frame delays.</em></p>

```text
BEFORE -- Rule 30 / Rule 90 --> AFTER
   |                              |
   +---------- RUPTURE -----------+
                |
       ENTRY / EXIT MASKS
          |           |
       TALLY       COORDINATES
          |           |
   Exact fractions   Toroidal canonicalization
          +-----------+
                      |
               Symbol registry
                      |
          Weighted transition graph
```

| Recorded corpus | Count |
| --- | ---: |
| Source frames | 428 |
| Consecutive runs / encoded GIF frames | 282 |
| Distinct signed masks | 33 |
| Classes under each of five equivalence policies | 33 |
| Adjacent-frame transitions (self-steps) | 427 (146) |
| Distinct directed transition edges | 127 |

The Rule 30/90 array instructions operate along either axis with periodic wrap. Entry and exit masks preserve polarity; Coq proves their disjointness and population balance. Scheme keeps geometric equivalence separate from numerical tally and semantic assignment. The 9×9 corner and central clusters both have density $4/81=1/21+1/567$ but differ on a bounded plane; they are translations on the torus. All 33 observed signed masks remain distinct under the tested policies. Their executable semantics are unassigned.

[Rupture source and Scheme canonicalization](packages/monarch-symbolic-geometry/rupture/README.md) · [Exact unit fractions](packages/monarch-symbolic-geometry/rupture/EGYPTIAN.md) · [Alphabet registry reference](packages/monarch-symbolic-geometry/rupture/alphabet.expected.sexp)

```sh
make check-symbolic-rupture
make check-symbolic-rupture-scheme
make check-symbolic-alphabet
```

### Ramanujan arithmetic and reconstruction

| Arithmetic layer | Verified scope |
| --- | --- |
| [Ramanujan sums](packages/monarch-symbolic-geometry/proofs/RamanujanSums.v) | Exact divisor-weighted periodic signatures; modulus-nine witness |
| [Toroidal correlation](packages/monarch-symbolic-geometry/proofs/ToroidalCorrelation.v) | Joint translation invariance; global polarity collision |
| [Logarithmic weights](packages/monarch-symbolic-geometry/proofs/LogarithmicWeights.v) | Finite additive factor identities, not analytic logarithm proofs |
| [Signed Möbius inversion](packages/monarch-symbolic-geometry/proofs/MobiusSigned.v) | Two-channel ternary recovery; two-sided divisor inversion over F₂ |
| [Integer partitions](packages/monarch-symbolic-geometry/proofs/PartitionSeries.v) / [mock theta](packages/monarch-symbolic-geometry/proofs/MockTheta.v) | Independent exact coefficient checks through degree 64 |
| [Mock theta congruence](packages/monarch-symbolic-geometry/proofs/MockThetaCongruence.v) | All-degree Durfee-series congruence modulo 4; integral residual; mod-8 counterexample |
| [Bounded tau](packages/monarch-symbolic-geometry/proofs/QLAMBoundedTau.v) / [partition bridge](packages/monarch-symbolic-geometry/proofs/PartitionTauBridge.v) | Euler-product and partition reciprocity through degree 31 |

$$
\mu=s(1-2b),\qquad P_D(q)\equiv f(q)\pmod{4},\qquad D(q)=\frac{P_D(q)-f(q)}{4}.
$$

The all-degree congruence concerns the positive Durfee series and the signed inverse-square series; their agreement with the existing coefficient evaluators is separately checked through degree 64. Neither the common residue nor the relative residual alone determines absolute coefficients. At degree two, $P_D=2$ and $f=-2$, with $D=1$, an exact mod-4 collision separated by mod 8.

[Original sources](packages/monarch-symbolic-geometry/proofs/sources/SOURCE-INDEX.md) · [Theorem provenance ledger](packages/monarch-symbolic-geometry/proofs/sources/THEOREM-LEDGER.tsv)

```sh
make check-symbolic-proofs
```

## Astronomical reconstruction

[Finite CLEAN benchmark](packages/monarch-eht-reconstruction/README.md) pairs exact rational residual conservation with a Ramanujan null-mode counterexample, and cross-checks four synthetic images in CBQN and Fortran.

![Synthetic crescent: source, dirty observation, reconstructed components and residual](packages/monarch-eht-reconstruction/fixtures/crescent.svg)

*Four panels from the same synthetic native replay. Orange marks negative values; each panel is independently scaled. The component model is not a restored EHT image.*

$$D=B*M_k+R_k$$

The residual is retained exactly after every finite component update. A checkerboard null mode of the periodic beam shows that a perfect observation fit does not identify the original brightness. The native gate matched **13,312** integer outputs across four 32×32 fixtures, each with 128 steps; 70/70 timed batches matched. [Coq conservation](packages/monarch-eht-reconstruction/coq/CleanResidual.v) · [Raw benchmarks](packages/monarch-eht-reconstruction/benchmark.csv).

```sh
make check-eht-reconstruction
make bench-eht-reconstruction
```

## Quantum walk symmetry

[Parity and Johnson graph invariants](packages/monarch-quantum-walk-symmetry/README.md) distinguish full permutation spectral multiplicity from restricted orbit intertwiners. Coq verifies a rational unitary step on J(4,2); CBQN and C replay exact graph matrices.

### Cayley dynamics and sector recovery

```mermaid
flowchart LR
  H["Johnson Hamiltonian"] --> P["Complement symmetry"]
  P --> E["Even sector"]
  P --> O["Odd sector"]
  E --> U["Exact Cayley step"]
  O --> U
  U --> R["Normalized sector recovery"]
```

$$U=(I+iH)^{-1}(I-iH),\qquad HV_\pm=V_\pm K_\pm,\qquad V_\pm^TV_\pm=2I.$$

For even Boolean width $N$, the full parity-dependent permutation has signed multiplicities $(3\cdot2^{N-2},2^{N-2})$, different from the equally split cyclic half-turn. A restricted orbit correspondence remains possible. The genuine Johnson graph complement gives sum/difference invariant sectors; [CayleyDynamics.v](packages/monarch-quantum-walk-symmetry/coq/CayleyDynamics.v) extends the correspondence to arbitrary discrete step counts under explicit intertwining and denominator hypotheses. For J(4,2), recovery uses $V_\pm^T/2$ and common denominator $85^n$ after $n$ steps.

| Graph | Vertices | Degree | Complement pairs |
| --- | ---: | ---: | ---: |
| J(4,2) | 6 | 4 | 3 |
| J(6,3) | 20 | 9 | 10 |
| J(8,4) | 70 | 16 | 35 |

[Merged dynamical proof gate](https://github.com/AHMADALIPARR/monarch-genome-research-monorepo/pull/38): 82 closed Coq assumption checks, 13,466 matching native integer records, five invalid inputs rejected. Rational Cayley evolution is not continuous-time exponential evolution or a physical wormhole model.

```sh
make check-quantum-walk-symmetry
make bench-quantum-walk-symmetry
```

## Factorization and replica preparation

[Factorization benchmarks](packages/monarch-factorization/README.md) distinguish independent tensors, classical shared-sector averages, and entanglement. The exact SWAP variance identity and replica-preparation collision extend the reconstruction calculus.

### Finite ensembles and cyclic replica calculus

For finite real symmetric rational sector matrices and normalized nonnegative weights:

$$S_{\mathrm{shared}}-S_{\mathrm{independent}}=\frac{1}{2}\sum_{i,j}p_ip_j\|\rho_i-\rho_j\|_{\mathrm{HS}}^2.$$

The gap vanishes exactly when all positive-weight sector matrices agree on the specified index set. For every positive replica order $n$, cyclic contraction satisfies $\mathrm{Tr}(P_n A^{\otimes n})=\mathrm{Tr}(A^n)$.

| Observation | Bell state | Independent mixture | Shared-label mixture |
| --- | ---: | ---: | ---: |
| Local Z records | 0 | 0 | 0 |
| Connected ZZ | 1 | 1 | 1 |
| Two-copy SWAP | 1 | 1/2 | 1 |
| Cyclic moment, order $n\geq1$ | 1 | $2^{1-n}$ | 1 |
| Single-copy XX coherence | 1 | 0 | 0 |

Even the entire sequence of cyclic moments plus the selected Z records cannot distinguish the Bell state from a shared-label classical preparation. The phase-sensitive observable distinguishes this pair. The theorem concerns these specified records, not arbitrary replica measurements.

[FiniteEnsemble](packages/monarch-factorization/coq/FiniteEnsemble.v) · [CyclicReplica](packages/monarch-factorization/coq/CyclicReplica.v) · [AllOrderNonIdentifiability](packages/monarch-factorization/coq/AllOrderNonIdentifiability.v)

**88 closed Coq assumption checks** across ten modules; 7,315 original plus 1,354 higher-order exact native records matched, with 164 three-sector probability fixtures and cyclic orders 1–6. The arbitrary-order identities are proved in Coq, rather than inferred from those bounded runtime fixtures.

```sh
make check-factorization
make bench-factorization
```

```sh
make bench-replica-calculus
```

### Native reconstruction and replica benchmarks

| Workload | CBQN median ms | Independent backend median ms | Timed matches |
| --- | ---: | ---: | ---: |
| [CLEAN: point](packages/monarch-eht-reconstruction/benchmark.csv) | 16.474 | 41.802 (Fortran) | 14/14 |
| CLEAN: double | 24.383 | 49.281 (Fortran) | 14/14 |
| CLEAN: ring | 23.014 | 59.719 (Fortran) | 14/14 |
| CLEAN: crescent | 21.868 | 44.069 (Fortran) | 14/14 |
| [Johnson symmetry](packages/monarch-quantum-walk-symmetry/benchmark.csv) | 82.333 | 5.626 (C) | 14/14 |
| [Factorization](packages/monarch-factorization/benchmark.csv) | 58.797 | 2.145 (C) | 14/14 |
| [Higher-order replicas](packages/monarch-factorization/replica-benchmark.csv) | 97.543 | 2.695 (C) | 14/14 |

Recorded 2026-12-30 UTC, Linux x86-64, Xeon Platinum 8573C, CBQN `c7604dc`, GCC/GFortran 14.2.0. Seven fresh-process batches per backend/workload; CLEAN batches repeat each 128-step replay eight times. Medians include startup, assertions and serialization; compilation is excluded. Startup-only measurements, peak RSS and output hashes are in the linked CSVs. Assertion loads differ, so the table is an end-to-end workload comparison.

## Lattice geometry / quantum substrates

![Three open hexagonal shells with 7, 19 and 37 sites and graph Laplacian identities](docs/images/monarch-lattice.svg)

| Model | Representation |
| --- | --- |
| [Cylindrical geometry](packages/monarch-cylindrical-geometry/README.md) | Metric, area and volume invariants |
| [Hexagonal bundle](packages/monarch-hexagonal-bundle/README.md) | Graph Laplacian, flux and energy |
| [Orch-OR](packages/monarch-orch-or/README.md) | Finite branch-energy models and replay |
| [Quantum-mind interface](packages/monarch-quantum-mind/README.md) | Orch-OR, Posner spin labels and QBD field proxies |
| [GQC field theory](packages/monarch-gqc-field-theory/README.md) | Coupling reduction and variational identifiability |
| [Integrated stack](packages/monarch-stack-integration/README.md) | Pinned Agda/CBQN witnesses, RDF/XML, Turtle, SPARQL |

The genome graph distinguishes biological entities, mathematical models and unverified mapping hypotheses. Posner clusters are not gene products; the lattice and field fixtures are synthetic.

## Grid-cell topology and trajectory replay

[Biological replay](packages/monarch-toroidal-cognition/README.md) uses public rat grid-cell recordings, not synthetic trajectories. Native C++ bins spikes, Ripser measures persistent features, and CBQN wraps phase increments for a held-out path-lifting test.

| Rat R, module 1, day 2 (open field) | Result |
| --- | ---: |
| 50 ms bins / cells / spikes | 47,740 / 189 / 936,749 |
| 5 s held-out trajectory RMSE | 24.7 cm |
| Zero-motion baseline RMSE | 23.4 cm |

The recorded pilot did not recover a clean torus signature or outperform zero motion. The independent [Julia lattice calibration and native Ripser tools](packages/monarch-toroidal-cognition/calibration/README.md) compare square and hexagonal metrics, held-out circular error, and activity-only persistent homology. An imposed torus is not evidence of biological topology.

## Torus chronology

![Torus trajectory: 36 synthetic steps on a flat two-torus](docs/images/torus_trajectory.png)

[Trace](packages/torus-chronology/data/torus_synthetic_trace.csv) · [Entropy metrics](packages/torus-chronology/data/torus_entropy_metrics.csv) · [Torus package](packages/torus-chronology/README_monarch_torus_v4.md)

## Run and verify

```sh
make check-layout
make check-agda
make check-stack
make check-geometry-cbqn
make check-orch-or
make check-release
```

The strict release gate checks layout, Agda, native execution, RDF and the integrated stack, including the geometry extraction replay. Missing required tools fail the gate. The separate compatibility sweep `make check` may report skips. The array-scout checks and benchmark are explicit additional targets.

[Release requirements](STATUS.md) · [Complete package map](docs/PACKAGES.md) · [NDE and GCP entry points](docs/INTEGRATION.md) · [AGPL-3.0](LICENSE) · [Sovereign Leviathan covenant](LICENSES/LicenseRef-Sovereign-Leviathan-SL-AGPL3-001.txt)

### Historical rewriting

[Historical confluence](packages/monarch-historical-confluence/README.md) — generic Agda normalization metatheory and synthetic fixtures.

The historical lane now includes the [indexed numeral grammar and sound-law calculus](packages/monarch-historical-confluence/README.md): exact lexical evidence, stage-indexed traces, native finite witnesses and a bridge to constructive confluence. An identity analogy edge formally obstructs termination of the unrestricted sound-step relation. Run `make check-historical-confluence`.

## Holographic reconstruction

[Three-qutrit code](packages/monarch-holographic-reconstruction/README.md): distinct authorized pairs reconstruct the same logical density matrix, including off-diagonal coherence. A non-isometric projection only permits logical operators that respect its information-loss fibers to descend to the encoded image. Exact Coq identities and native CBQN/C fixtures are separate from black-hole spacetime claims.

```sh
make check-holographic-reconstruction
make bench-holographic-reconstruction
```

## Binary fixed-point arithmetic

[Binary dyadic kernels](packages/monarch-binary-dyadic/README.md) retain the
midpoint and lag as integer numerators at scale 2⁻¹. Coq bounds the signed
32-bit domain and proves carry/borrow conservation; independent Fortran,
scalar C, AVX2 and prepacked bitplane implementations are checked against
identical records. The compute-only timing separately records transposition
costs.

`make check-binary-dyadic` · `make bench-binary-dyadic`

## Mechanism identifiability

| Research lane | Ambiguity | Additional observation |
| --- | --- | --- |
| [Hydride transition model](packages/monarch-hydride-identifiability/README.md) | A steady symmetric ramp pair determines the transition midpoint and lag–rate product, not the two parameters separately. | Independently calibrated ramp rates and repeat sweeps. |
| [Isospectral dynamics](packages/monarch-isospectral-identifiability/README.md) | Equal energy spectra and partition traces do not determine a Hamiltonian relative to a fixed observation basis. | A basis-sensitive observable distinguishes the exact two-model witness. |

Reported La–Sc–H transition temperatures are not fitted thermal parameters. The quantum model is finite-dimensional and does not establish black-hole microphysics; the separate mock modular arithmetic results remain arithmetic identities.

```sh
make check-mechanism-identifiability
```

[Native replay benchmarks](docs/MECHANISM-BENCHMARKS.md) — 28/28 timed outputs matched; quantitative results are synthetic.

[Fixed-form FORTRAN 77 replay](docs/FORTRAN77-REPLAY.md) — the existing
hydride and isospectral integer outputs reproduce exactly; literal
power-of-two division and corrected shifts are compared with native
disassembly and timed batches.
