# Monarch / Genome Research

[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)
[![Formal verification](https://img.shields.io/badge/Agda-2.9.0-6254a2.svg)](packages/monarch-stack-integration/README.md)
[![Array runtime](https://img.shields.io/badge/Array%20runtime-CBQN%20%2F%20Uiua-087e8b.svg)](packages/monarch-fibonacci-entanglement/README.md)

**Formal geometry · quantum information · genome ontology · native array scouts**

![Monarch genome, substrate models, formal verification and semantic integration architecture](docs/images/monarch-stack.svg)

| Agda source modules | Packages | Finite lattice edges | Quantum-mind RDF triples |
| ---: | ---: | ---: | ---: |
| 31 | 27 | 144 | 198 |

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

## Astronomical reconstruction

[Finite CLEAN benchmark](packages/monarch-eht-reconstruction/README.md) pairs exact rational residual conservation with a Ramanujan null-mode counterexample, and cross-checks four synthetic images in CBQN and Fortran.

```sh
make check-eht-reconstruction
make bench-eht-reconstruction
```

## Quantum walk symmetry

[Parity and Johnson graph invariants](packages/monarch-quantum-walk-symmetry/README.md) distinguish full permutation spectral multiplicity from restricted orbit intertwiners. Coq verifies a rational unitary step on J(4,2); CBQN and C replay exact graph matrices.

```sh
make check-quantum-walk-symmetry
make bench-quantum-walk-symmetry
```

## Factorization and replica preparation

[Factorization benchmarks](packages/monarch-factorization/README.md) distinguish independent tensors, classical shared-sector averages, and entanglement. The exact SWAP variance identity and replica-preparation collision extend the reconstruction calculus.

```sh
make check-factorization
make bench-factorization
```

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
