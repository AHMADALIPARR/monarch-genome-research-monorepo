# Check coverage

A missing tool is reported as `SKIP`, not a pass. The root workflow runs
`make check`; the DIRD and x86-64 correspondence checks are separate.

| Root target | Coverage |
| --- | --- |
| `make check-c` | Regenerates the synthetic torus trace and metrics and diffs both against the tracked CSVs. |
| `make check-lean` | Type-checks the standalone hermetic graph, genome-cognition and NDE modules. CI pins Lean 4.12.0. |
| `make check-prolog` | Loads the registered Prolog modules, runs post-recovery and genome-cognition tests, and checks the GCP and torus evidence queries. |
| `make check-python` | Runs the genome-stack and NDE SPARQL suites and the genome-cognition validator. Requires RDFLib. |
| `make check-bqn` | Runs the hermetic graph witness when `bqn` is present. |

[NewtonPyramidChronology.lean](packages/torus-chronology/lean/NewtonPyramidChronology.lean)
imports Mathlib and is not covered by the standalone Lean target.

## DIRD catalog

Install `rdflib>=7` in your Python environment and run:

```sh
python3 packages/monarch-dird/validate.py
cd packages/monarch-dird
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/Inventory.agda
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/Invariants.agda
```

The validator checks RDF/XML and Turtle graph equality and the catalog
inventory. It does not verify original reports or run an OWL DL reasoner.
See the [package validation record](packages/monarch-dird/validation.txt).

## Binary correspondence

```sh
make -C packages/monarch-binary-invariant-demo/correspondence check
```

The [Agda model](packages/monarch-binary-invariant-demo/correspondence/InstructionCorrespondence.agda)
proves the EAX trace for all 32-bit input pairs within the defined
instruction subset. The native trace checks both XOR boundaries on the
actual mapped ELF bytes for 65,536 byte pairs and four wide cases. The
identity control fails at the first XOR boundary even though the final
value matches. EAX is restored to the input; CPU flags need not be.
This is not a full x86 proof or compiler verification.
