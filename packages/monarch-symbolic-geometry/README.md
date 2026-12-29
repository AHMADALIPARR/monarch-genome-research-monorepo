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
- [Scheme rupture fixtures and layout checks](rupture/README.md)

## Composable 2D instructions

The Rule 30 and Rule 90 X/Y instructions transform a nonempty Boolean
matrix without changing its shape. X moves along columns and Y along rows,
with periodic wrap on the chosen axis. Rule 30 is `L XOR (C OR R)`;
Rule 90 is `L XOR R`. Cross-axis composition defines a derived 2D automaton,
not a new interpretation of either 1D rule.

```text
before -> STEP30X -> STEP90Y -> after
   |                            |
   +--------- RUPTURE ----------+
          changed, entry, exit -> NB-N022
```

`RUPTURE(before, after)` compares matching Boolean matrices. The masks are
`before XOR after`, `NOT before AND after`, and `before AND NOT after`.
Over one interval of duration `dt > 0` seconds, NB-N022 is
`(sum(entry) - sum(exit)) / dt`. This array operation is separate from the
historical METAMINE `M` opcode; it does not change the spatial VM.

The 5×5 fixture starts with live cells at zero-based `(1,0)` and `(3,1)`.
The two compositions produce opposite values at `(2,0)`:

```text
Composition       Cell (2,0)  Changed  Entry  Exit  Net
----------------  ----------  -------  -----  ----  ---
30X then 90Y           0         10       8     2    +6
90Y then 30X           1         11       9     2    +7
```

Run `make check-symbolic-rupture` for exact C/CBQN/Uiua comparison and Coq
partition, disjointness and population-balance proofs. Run
`make check-symbolic-rupture APL=apl` to include GNU APL. The fixture
compares 300 cell values, including all four single steps and both complete
rupture records. The Coq laws apply to finite paired observations; they do
not certify the runtime implementations.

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

## Exact periodic signatures

[RamanujanSums.v](proofs/RamanujanSums.v) formalizes a finite
divisor-weighted integer kernel. See [DLMF §27.10.5](https://dlmf.nist.gov/27.10.E5)
for the Möbius divisor formula from
[Ramanujan's 1918 paper](https://ramanujan.sirinudi.org/Volumes/published/ram21.pdf).
Coq checks periodicity when the table divisors divide the proposed period
and checks evenness for all nonzero table divisors. For modulus 9 the
nonzero rows are `(3,-3)` and `(9,9)`; the exact residue sequence is
`[6, 0, 0, -3, 0, 0, -3, 0, 0]`. This does not implement a general
Möbius coefficient generator or prove the complex-exponential formula.

The signed projection pairs each coordinate on a lattice axis with a weight.
Wrapping any coordinate modulo 9 preserves the response. Translating all
coordinates shifts the response phase by the same amount.
A score at a fixed phase is not generally translation-invariant. The
negative control uses trains at `{0,3,6}` and `{1,4,7}`: both yield zero
at all nine phases, even though their occupied sites differ. One modulus
does not identify every periodic structure. No signature analysis of the
recorded GIF or biological data is claimed.

Run `make check-symbolic-proofs` to compile the Coq geometry modules and check
the printed assumptions. The logarithmic layer is separate: for the
exact fixture density `4/81`, the self-information of a green hit is
`-ln(4/81) = 4 ln 3 - 2 ln 2`, about `3.00815` nats. This is not the
entropy of the full two-color distribution or a geometry identifier.
Log approximation bounds and theta functions are not formalized here.

[Source index and theorem provenance](proofs/sources/SOURCE-INDEX.md) track
the original logarithmic divisor identities separately from the new
[ToroidalCorrelation.v](proofs/ToroidalCorrelation.v) construction.
Monarch sums the signed pair weights against
`c9(x1-x2) * c9(y1-y2)` over the ordered pair list. Moving both input
patterns together on the torus leaves the cross-score unchanged.
The 9×9 corner and center fixtures both have autocorrelation score 144.
A simultaneous global polarity reversal also leaves the score unchanged:
the product of two weights cannot distinguish reversing both signs.
Keep the signed canonical key when polarity matters.

### Bounded Ramanujan tau cross-check

[QLAMBoundedTau.v](proofs/QLAMBoundedTau.v) reuses QLAM's exact
truncated Euler product and its finite nonvanishing proof for indices
1 through 31. Its out-of-window sentinel is not a mathematical tau
value, and the unrestricted Lehmer wrapper is not imported.

[TauRecurrence.v](proofs/TauRecurrence.v) computes `sigma1(k)` by direct
divisor enumeration and checks that the integer residual
`(n-1)*tau(n) + 24*sum(sigma1(k)*tau(n-k), k=1..n-1)` vanishes
at every index from 2 through 31. This is a finite
cross-check of the Euler-product coefficients, not a general proof
of the analytic logarithmic derivative or of Lehmer's conjecture.
Run `make check-symbolic-proofs` for the assumption checks.

### Signed Möbius arithmetic and F₂ inversion

[MobiusSigned.v](proofs/MobiusSigned.v) separates the projection of a
signed integer into one bit from inversion of the divisor-zeta transform.

| μ | Square-free bit s | Negative bit b | F₂ projection |
|---:|---:|---:|---:|
| +1 | 1 | 0 | 1 |
|  0 | 0 | 0 | 0 |
| −1 | 1 | 1 | 1 |

For supplied prime exponents, the product of the prime-power Möbius
values is decoded exactly as `s(1−2b)`. The proof covers arbitrary exponent
lists and the fixtures 1, 2, 3, 4, 6, 12 and 30. For an arbitrary integer,
even retaining nonzero membership and polarity cannot recover magnitude
(e.g. 1 and 3). No primality or factorization algorithm is claimed.

For each positive integer n, define the F₂ zeta transform by XOR of
f(d) over all positive divisors d of n. The recursive inverse XORs the
observed value at n with the already recovered proper-divisor values.
Coq proves both inverse identities pointwise for every index, verifies
the exact divisor membership criterion, and proves that integer
divisor summation commutes with parity reduction. Index zero is
independent and is excluded from divisors. Applying the inverse to a
projected integer record recovers the original function's parity,
not the original integers.

The entry/exit masks from `SymbolicGeometry.v` convert to the same
two channels (change, exit), and the `ToroidalCorrelation.v` site maps
preserve these channels. Coordinate translation does not erase polarity.

Run `make check-symbolic-proofs` for the 24 additional printed
assumption checks. The existing DMZ implementation is unchanged.

### Integer partitions and mock theta series

```text
Existing QLAM polynomial kernel  +  sigma1 divisor kernel
            |
            +-- PartitionSeries: reciprocal Euler product / pentagonal table
            |         |
            |         +-- explicit partition enumeration
            |         +-- 5, 7, 11 congruence checks
            |
            +-- MockTheta: f(q) / omega(q)
            |         +-- Dyson rank parity / signed reconstruction
            |         +-- independent odd-part two-color coefficient recursion
            |
            +-- PartitionTauBridge: P(q)^24 * Delta(q) = q
```

[PartitionSeries.v](proofs/PartitionSeries.v) implements
`P(q) = product(1-q^m)^(-1), m >= 1` by degree-bounded products. A separate
pentagonal evaluator implements Euler's recurrence, including the alternating
pairs of generalized pentagonal offsets. Its recurrence holds for every
index; its equality to the product is verified in degrees 0–64.
The 5, 7 and 11 congruences are checked on all 28 relevant indices below 65,
not proved globally. Independent explicit partition enumeration agrees
in degrees 0–18.

[MockTheta.v](proofs/MockTheta.v) computes the third-order series
`f(q) = sum q^(n*n)/prod(1+q^j)^2` (j=1..n) and
`omega(q) = sum q^(2*n*(n+1))/prod(1-q^(2*j+1))^2` (j=0..n)
using exact signed integer coefficients through degree 64. The
inverse-square coefficient recurrence is checked symbolically.
The f(q) coefficients agree with even-minus-odd Dyson ranks in degrees
0–18; the omega(q) coefficients agree with an independent two-color
odd-part recursion through degree 64.

For any finite partition list, its count P and signed rank balance F
reconstruct the two rank populations by `2E=P+F` and `2O=P-F`.
The rank-balance parity equals count parity. The computed f(q) and P(q)
windows agree modulo 2 through degree 64, but at degree 2 their integer
coefficients are −2 and +2. This is a second signed-information
collision connecting to the Möbius F₂ layer.

[PartitionTauBridge.v](proofs/PartitionTauBridge.v) verifies the
reciprocal product through degree 64, the divisor-sum recurrence
`n*p(n)=sum sigma1(k)*p(n-k)` for 1–64, and the product
`Delta(q)*P(q)^24=q` in degrees 0–31 using the existing tau snapshot.
The product and coefficient proofs are finite; no convergence,
modularity, or mock modular transformation theorem is credited.

Primary sources and exact verification scope are in
[the source index](proofs/sources/SOURCE-INDEX.md).
Run `make check-symbolic-proofs` for native Coq assumption checks.

### Mod-4 congruence and exact residual

[MockThetaCongruence.v](proofs/MockThetaCongruence.v) proves an all-degree
coefficientwise congruence, distinct from the finite window checks.
For multiplicity k, the positive inverse-square coefficient is k+1
and the signed coefficient is (-1)^k(k+1). Their difference is zero
for even k and 2(k+1), a multiple of four, for odd k. Induction over
the factors and each finite coefficient sum proves that the positive
Durfee expression P_D and f(q) are congruent modulo four at every degree.
The positive Durfee expression is the classical partition generating
function. The classical Euler/Durfee equivalence is cited rather than
introduced as a Coq axiom; equality with the existing sparse product
and mock theta kernels is checked independently in degrees 0–64.

```text
degree            0   1   2   3   4   5   6
P_D               1   1   2   3   5   7  11
f                 1   1  -2   3  -3   3  -5
D=(P_D-f)/4       0   0   1   0   2   1   4
```

The residual is integral at every degree, with exact round-trip
`P_D=f+4D`, `f=P_D-4D`. Neither the shared residue nor the relative
residual alone identifies the absolute pair: (2,−2) and (6,2) yield
the same record (2,1). Adding the quotient of f fixes that ambiguity.
The modulus-eight counterexample at degree two separates 2 from −2.
Through degree 18, `2D` agrees with the independently enumerated
odd-rank population. The tau-reciprocal computation remains a bounded
identity; its general formal-series proof is not part of this module.
