# Monarch / Genome Research

[![check](https://github.com/AHMADALIPARR/monarch-genome-research-monorepo/actions/workflows/check.yml/badge.svg)](https://github.com/AHMADALIPARR/monarch-genome-research-monorepo/actions/workflows/check.yml)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)

Source catalogs, ontologies, formal models, and executable checks. The
catalogs record where claims came from; proofs and tests apply to the code
and models, not to the underlying historical or clinical claims.

![Torus trajectory: 36 synthetic steps on a flat two-torus](docs/images/torus_trajectory.png)

## Start here

| Package | What’s inside |
| --- | --- |
| [DIRD catalog](packages/monarch-dird/README.md) | OWL/Turtle catalog of 37 reports and 1,473 listed pages, plus Agda inventory and algebra checks. The report PDFs are not included. |
| [Binary invariant demo](packages/monarch-binary-invariant-demo/README.md) | Agda XOR involution, handwritten x86-64 assembly, ELF and instruction hex. |
| [Agda-to-ELF correspondence](packages/monarch-binary-invariant-demo/correspondence/README.md) | Agda model of the seven-byte routine and hardware single-stepping at both XOR boundaries. The native check covers 65,536 byte pairs plus four wider cases. |
| [Comparative matrix geometry](packages/monarch-comparative-geometry/README.md) | Agda diagonal-matrix proofs, Alloy counterexamples, and an exact signed 16-bit encoding with a sign-flip overflow witness. |
| [Quantum channel witness](packages/monarch-quantum-invariants/README.md) | Equal averaged dephasing maps, distinct outcome-conditioned operations. |

Run from the repository root:

```sh
make check
python3 packages/monarch-dird/validate.py
make -C packages/monarch-binary-invariant-demo/correspondence check
```

The first command runs the root C, Lean, Prolog, Python and BQN checks
when their tools are available. The DIRD validator needs RDFLib and runs
separately. The correspondence check needs Linux x86-64, Agda 2.9.0, a C
compiler and binutils. For the two DIRD Agda modules and check coverage,
see [STATUS.md](STATUS.md).

## Package map

| Area | Packages |
| --- | --- |
| Claims and recovery | [Claims corpus](packages/claims-corpus/README.md) · [Recovery](packages/recovery/README_monarch_recovery.md) · [Post-recovery](packages/post-recovery/README_post_recovery_cognition.md) |
| Models and execution | [Torus chronology](packages/torus-chronology/README_monarch_torus_v4.md) · [Hermetic graph](packages/hermetic-graph/README.md) · [Binary invariant demo](packages/monarch-binary-invariant-demo/README.md) |
| Ontologies and queries | [Genome stack](packages/genome-stack/README_genome_graph_v8.md) · [Genome-cognition bridge](packages/genome-cognition/README.md) · [DIRD catalog](packages/monarch-dird/README.md) |
| Study summaries and aggregates | [NDE studies](packages/nde-v10/README.md) · [GCP import](packages/gcp-import-v11/README.md) |

## Torus plots

These plots use the checked-in [synthetic trace](packages/torus-chronology/data/torus_synthetic_trace.csv)
and [entropy metrics](packages/torus-chronology/data/torus_entropy_metrics.csv),
not observations.

![Torus occupancy: 8 by 8 bins per phase](docs/images/torus_occupancy.png)

![Synthetic torus metrics by phase](docs/images/entropy_metrics.png)

[Check coverage](STATUS.md) · [NDE and GCP entry points](docs/INTEGRATION.md) · [AGPL-3.0](LICENSE)
