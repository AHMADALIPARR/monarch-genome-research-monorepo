# Monarch stack integration

SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001

Baseline: ddcf735e8a9de4933436e72ea339754e95e43ca8. The source Agda modules are unchanged. The manifest pins every tracked Agda source by Git blob ID. Each source module has a separately scoped finite CBQN witness; this is not a compiler, extraction of arbitrary Agda terms, or proof of general theorems in BQN. General theorems and their assumptions remain in Agda.

## Local gates

    make check-agda
    make check-stack
    make check-release

Set CBQN to the installed CBQN executable if necessary. The stack lane requires real execution and fails on missing tools, stale inventory, unexpected witness output, or RDF mismatches. Catalog-only inspection is available with `python3 packages/monarch-stack-integration/validate.py --catalog-only`; it does not run CBQN or constitute release verification. No execution status is pre-credited in the ontology.

## Representation

The finite triangular lattice uses integer axial coordinates (q,r), neighbors at hex distance one, and open boundaries. Shells 1, 2, and 3 contain 7, 19, and 37 sites, with 12, 42, and 90 undirected edges. CBQN derives adjacency from coordinates and checks graph flux, constant kernel witness and the energy identity. Turtle and RDF/XML expose the same sites, edges, source hashes, witness scopes, and genome-model mappings; the SPARQL checks join them with existing genome-stack and genome-cognition namespaces.

The genome/expression/protein/assembly/resonance/cognition links are explicitly typed MappingHypothesis, not causal or experimental claims. The geometry is a synthetic abstraction, not a genome sequence, a biological simulation, or a proof of GQC/CWP. No genomic identifiers or measurements are fabricated. Query 05 joins the existing gene-expression class through the explicitly unverified assembly mapping to the linked mathematical modules, source paths and finite witness scopes. Query 03 requires both mapped classes to exist in the merged graph.

Status at authoring: CBQN and Agda runtime unavailable in authoring session. This change is a reviewable implementation, not a verified release. Missing previously discussed modules must be imported from their original checked sources, not reconstructed from chat descriptions; any new Agda file fails the pinned inventory check until the manifest, witnesses and RDF are deliberately updated.

## Quantum-mind substrate extension

The integrated inventory now includes the six new source modules under `packages/monarch-quantum-mind/`. The manifest pins both source and CBQN kernel blobs. The validator checks both RDF/XML–Turtle pairs, eleven explicit mapping hypotheses, and runs each of the six kernels with its expected witness labels. Existing source modules remain unchanged. The three substrate interfaces are abstract research models; their genome and geometric relationships are not empirically credited.

The branch also incorporates main's independent Orch-OR and extracted-geometry changes. `CollapseInvariant.agda` is pinned to the existing Orch-OR CBQN replay (including its imported kernel); the upstream geometry extraction replay runs as part of the strict stack lane. These checks are not replaced by finite hand-authored witnesses. The main merge baseline is 1cb8e697dc111ff0e7810edeb69119c96ed0154d.
