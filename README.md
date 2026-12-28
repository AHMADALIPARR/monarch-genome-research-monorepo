# Monarch / Genome Research

[![check](https://github.com/AHMADALIPARR/monarch-genome-research-monorepo/actions/workflows/check.yml/badge.svg)](https://github.com/AHMADALIPARR/monarch-genome-research-monorepo/actions/workflows/check.yml)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)

Source catalogs, ontologies, formal models, and executable checks. The
catalogs record where claims came from; proofs and tests apply to the code
and models, not to the underlying historical or clinical claims.

![Torus trajectory: 36 synthetic steps on a flat two-torus](docs/images/torus_trajectory.png)

## Run and verify

```sh
make check-layout   # package map, local links, and Agda headers
make check-agda     # all Agda sources, safe mode
make check-release  # required proofs, native checks, and DIRD validation
make check-geometry-cbqn  # compare CBQN geometry with the extracted Agda reference
make check-orch-or        # replay the synthetic gravity-collapse benchmark
```

[Release requirements and coverage](STATUS.md) · [Complete package map](docs/PACKAGES.md)
[CBQN geometry kernels](packages/monarch-comparative-geometry/cbqn/README.md) · [Orch-OR benchmark](packages/monarch-orch-or/README.md)

The release check fails if a required tool is missing. The existing
`make check` is a separate compatibility sweep that may report skips.

## Quantum channels and frequency combs

![Random I/Z and projective Z measurement produce different outcome records but the same average](docs/images/channel-instrument.svg)

[Channel witness](packages/monarch-quantum-invariants/agda/ChannelWitness.agda): random I/Z and projective Z measurement give the same dephasing map after discarding outcomes, even though the conditional states differ.

![Nine evenly spaced comb peaks with a two-tooth zoom comparing aligned and opposite phases](docs/images/harmonic-comb.svg)

[Spectral-state separation](packages/monarch-quantum-invariants/agda/PhotonResonance.agda): the same frequency probabilities can hide opposite relative phases. [Spectral reconstruction](packages/monarch-quantum-invariants/agda/SpectralReconstruction.agda) shows that the full two-mode spectrum plus X and Y expectations determines the state. The diagram illustrates exact math, not detector data.

## Tubulin wall

| Cutaway | Wall lattice | Cross-section |
| :---: | :---: | :---: |
| <a href="packages/monarch-cylindrical-geometry/images/tubulin-wall-cutaway.jpg"><img src="packages/monarch-cylindrical-geometry/images/tubulin-wall-cutaway.jpg" width="200" height="150" alt="Cutaway of the tubulin wall and lumen"></a> | <a href="packages/monarch-cylindrical-geometry/images/tubulin-wall-lattice.jpg"><img src="packages/monarch-cylindrical-geometry/images/tubulin-wall-lattice.jpg" width="200" height="150" alt="Side view of axial protofilaments"></a> | <a href="packages/monarch-cylindrical-geometry/images/tubulin-wall-cross-section.jpg"><img src="packages/monarch-cylindrical-geometry/images/tubulin-wall-cross-section.jpg" width="150" height="150" alt="End-on view of the tubulin wall and lumen"></a> |
| The wall’s inner surface bounds the hollow lumen; the outer surface faces outward. | Repeating αβ-tubulin dimers form protofilaments that run along the axial coordinate `z`. | The end-on view shows the radial wall thickness and the circumference around the lumen. |

These are schematics, not micrographs or evidence of expanded spacetime. The cross-section’s colors are illustrative: α- and β-tubulin alternate along a protofilament, not in separate radial layers. See [the cryo-EM lattice study](https://pmc.ncbi.nlm.nih.gov/articles/PMC4634897/). Click any image for the original.

[Cylindrical geometry package](packages/monarch-cylindrical-geometry/README.md#tubulin-wall)

## Torus plots

These plots use the checked-in [synthetic trace](packages/torus-chronology/data/torus_synthetic_trace.csv)
and [entropy metrics](packages/torus-chronology/data/torus_entropy_metrics.csv),
not observations.

![Torus occupancy: 8 by 8 bins per phase](docs/images/torus_occupancy.png)

![Synthetic torus metrics by phase](docs/images/entropy_metrics.png)

[Check coverage](STATUS.md) · [NDE and GCP entry points](docs/INTEGRATION.md) · [AGPL-3.0](LICENSE)
