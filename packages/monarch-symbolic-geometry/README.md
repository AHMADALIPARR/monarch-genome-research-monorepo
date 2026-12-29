# Monarch Symbolic Geometry Engine

```text
METAMINE vocabulary -> C++ spatial VM -> canonical execution trace
Batch 01 registry   -> Haskell algebra -> time, context and graph records
Coordinates         -> Ruby geometry  -> graphs, transformations and SVG
Activation samples  -> CBQN / Uiua    -> co-activity and periodic automata
                  +--> Julia stats    -> held-out contrasts and controls
                  +--> Monarch Ripser -> activity-only persistence intervals
Abstract relations  -> Coq            -> checked invariants
```

```mermaid
flowchart LR
  B["Glyphs + topology"] --> M["Bounded spatial VM"]
  I["Input tape"] --> M
  M --> T["Trace + TRANSFORMS"]
  T --> G["Graphs and boundaries"]
  A["Activation matrix"] --> C["Array co-activity"]
  A --> R["Julia PCA → native Ripser"]
  P["Aligned positions + phases"] --> L["Julia lattice calibration"]
```

![Six coordinate-generated constructions](geometry/constructions.svg)

Seed and Flower of Life, a Metatron graph, a Vesica Piscis, a Sierpinski gasket,
and a periodic square lattice. These are geometric constructions,
not evidence of physical or supernatural effects.

## Batch 01

```text
Operator           NB-ID     Runtime
-----------------  --------  -------------------------------------------
SYMBOL_RESONANCE   NB-N001   Exact sampled and piecewise time co-activity
SYMBOL_DRIFT       NB-N016   Cosine distance; zero norm rejected
SYMBOL_INVERSION   NB-N008   Unresolved; no implementation
SYMBOL_RECURSION   NB-N007   TRANSFORMS graph traversal and composition
SYMBOL_ENTROPY     NB-N019   Bits, nats, normalized, rolling, conditional
SYMBOL_ATTRACTOR   NB-N017   Unresolved; no implementation
SYMBOL_BOUNDARY    NB-N019   Internal, external and crossing-edge sets
NET_RATE           NB-N022   Entry minus exit events per second
```

[Original metadata and provenance](metadata/PROVENANCE.md) ·
[Original definitions](metadata/operators.tsv) ·
[Original falsifiable hypotheses](metadata/hypotheses.tsv) ·
[Prolog registry relations](relations/registry.pl) ·
[Operational refinements](statistics/README.md)

An ID is independent of glyphs and coordinates. A symbol record carries
canonical ID, geometry variants, contextual components, activation spans,
transform history, neighbors and provenance. The Haskell encoder orders sets,
maps and timestamped records deterministically. TRANSFORMS may contain cycles;
depth applies to the acyclic reachable subgraph. Graph boundaries are not
a geometric manifold boundary. A torus has no manifold boundary.

The temporal co-activity integral is exact for piecewise constant coverage:
gaps and overlap are errors. Discrete co-activity gives each sample equal
duration. A state change at the newer snapshot is an entry or exit, sampled
over a half-open interval in seconds. Entropy uses `0 log 0 = 0`; an
empty empirical distribution is undefined. Transition entropy conditions the
next symbol on the current symbol. These are computational measurements, not
physical resonance.

## Run

```sh
make check-symbolic-geometry
make bench-symbolic-geometry
```

The validation target needs a C and C++17 compiler, Ruby, GHC, CBQN, Uiua,
Julia, native Ripser, SWI-Prolog and Coq. Tool overrides are `CC`, `CXX`,
`RUBY`, `GHC`, `CBQN`, `UIUA`, `JULIA`,
`RIPSER`, `SWIPL`, and `COQC`. The measured array benchmark is linked
below. Neither target downloads data or installs dependencies.

- [VM instructions, input format and trace](symbolic-vm/README.md)
- [Deterministic SVG generator](geometry/render.rb)
- [Coq definitions and assumptions](proofs/SymbolicGeometry.v)
- [Array benchmark](array-kernels/BENCHMARKS.md)

## Toroidal measurements

`topology/SymbolicTorus.jl profile square|hex side activity.csv [output_prefix]`
accepts time rows with one binary column per site in row-major order. It
reports density, edge co-activity, edge count and the shortest exact finite
repeat, if two cycles are observed. With a prefix it passes only the activity
columns to the existing Julia/native Ripser pipeline. It never uses imposed
torus coordinates to score empirical persistence. Square and hex modes use
different Gram matrices and shortest periodic distances.
`SymbolicTorus.jl calibrate phase.csv` calls the existing calibration on aligned
positions and phases; learned orientation and metric depend on that input.

Coq checks exact integer and finite abstract laws, not floating-point geometry,
entropy bounds, or correspondence to the C++ interpreter. Tests here are
synthetic. The separate [biological grid-cell package](../monarch-toroidal-cognition/README.md)
retains its recording provenance and measured trajectory baseline. No narrative
or biological hypothesis is validated by these synthetic trials.
