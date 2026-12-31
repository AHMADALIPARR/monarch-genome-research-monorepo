# Holographic reconstruction

Exact finite quantum error-correcting code and non-isometric descent
obstruction. These are algebraic models, not an implementation of
general relativity, SYK, replica wormholes or a black-hole metric.

## Three-qutrit erasure code

```text
logical density rho
        |
        | B rho B^T / 3
        v
27-dimensional physical density
        |
        +-- one share --------> trace(rho) I / 3
        |
        +-- any cyclic pair --> basis permutation (s,w)
                                |
                                v
                             rho ⊗ I / 3
                                |
                             trace junk
                                v
                               rho
```

The three trits form a modular arithmetic code. For logical basis label s
and summation label r, the unnormalized embedding B is supported on
`(r,r+s,r+2s) mod 3`. Each column has three distinct unit entries.

    B^T B = 3I
    rho_encoded = B rho B^T / 3

The normalization cancels the square roots in density calculations.
The codewords are supported exactly by the condition
a+b+c=0 modulo 3. The proofs use the finite trit type, not an unchecked
integer range. Coq reuses the existing finite rational sums in
[TensorTrace.v](../monarch-factorization/coq/TensorTrace.v).

For each authorized cyclic pair AB, BC or CA, define a basis permutation

    (u,v) -> (s,w) = (v-u,-u-v) mod 3
    (s,w) -> (u,v) = (w+s,w+2s) mod 3.

The inverse identities hold on all nine pair basis coordinates, not only
on a known logical basis state. After the third share is traced out and
the pair is permuted, the matrix entries are

    decoded(s,w;s',w') = rho(s,s') * delta(w,w') / 3.

Tracing over w yields rho, including arbitrary off-diagonal entries.
The unauthorized single-share entries are trace(rho) delta(u,u')/3.
For trace-one states this is I/3. Real and imaginary rational matrix
parts satisfy both identities independently, so complex rational density
entries and their coherence are recovered. This is stronger than merely
retrieving the classical label s. The arbitrary-entry linear identities
do not require positivity; the physical interpretation is for density
matrices. The generalization to arbitrary complex scalars by extension
of real linearity is mathematical context, not a separate Coq result.

## Logical operators and restricted equivalence

In the decoded pair basis an arbitrary rational logical operator L acts
as L on s and as identity on the junk and erased coordinates. The
permutation between these coordinates and the physical space has explicit
two-sided inverse proofs. Thus the three physical representatives
satisfy, entrywise,

    O_AB B = O_BC B = O_CA B = B L.

The same real coefficient identities extend to the separately represented
imaginary part. These representatives need not coincide outside the
code subspace. For the logical digit observable diag(0,1,2), the raw basis
coordinate (0,0,1) is off-code; the AB and BC representatives evaluate
to 0 and 1 respectively. This is an exact negative control, not a claim
that different arbitrary observables are interchangeable.

## Non-isometric descent

For an additive encoding V and logical map L, equality of V(x),V(y)
is equivalent to V(x-y)=0 under explicit difference/zero hypotheses.
Consequently fiber compatibility is equivalent to preservation of ker V:

    V x = V y -> V (L x) = V (L y)
    L(ker V) subseteq ker V.

The former is necessary for a decoder of the induced logical action.
Sufficiency constructs a descent D using an explicitly supplied
representative of each inhabited fiber; it uses no choice axiom.
The action is determined on the image, with no claim of uniqueness
outside it. With difference, zero and scalar compatibility of V and L,
D preserves these operations on the image, independently of the choice
of representatives. For vector spaces these are the linearity laws on
the image; an arbitrary extension outside the image need not be linear.

For V(x,y)=x, identity and Pauli Z descend. Pauli X does not: (0,0) and
(0,1) have the same image but different transformed images. A universal
decoder of the original vector likewise cannot exist.

## Formal modules

| Module | Scope |
| --- | --- |
| [CodeIsometry.v](coq/CodeIsometry.v) | Exact Gram, support and density-encoding identity |
| [TernarySecretSharing.v](coq/TernarySecretSharing.v) | Pair bijection, single-share trace independence |
| [ErasureRecovery.v](coq/ErasureRecovery.v) | All matrix-entry erasure recovery, both complex rational planes |
| [LogicalOperators.v](coq/LogicalOperators.v) | Packed basis permutation, arbitrary logical action intertwining |
| [RestrictedEquivalence.v](coq/RestrictedEquivalence.v) | Multiple representatives and off-code counterexample |
| [KernelObstruction.v](coq/KernelObstruction.v) | Fiber/kernel iff, explicit descent, image linearity laws, no-decoder witness |
| [ReconstructionComposition.v](coq/ReconstructionComposition.v) | Recovery after re-encoding via different authorized pairs |

## Verification

```sh
make check-holographic-reconstruction
make bench-holographic-reconstruction
```

Native Coq 8.20.1 / OCaml 5.3.0. Forty-one new assumption queries and
eight reused TensorTrace queries close under the global context.
No admitted proof or new axiom.

CBQN c7604dc and independent C11 reference (GCC 14.2.0) compare exact
integer numerator records with explicit density denominators. The native
gate checks 728 nonzero complex pure-state numerator vectors with each
component in {-1,0,1}, nine matrix units and nine logical operator matrix
units. Each pair checks the entire decoded matrix before tracing junk;
each single share checks its entire reduced matrix. The runtime verifies
both planes and all three pairs, the full Gram matrix, an off-code
representative witness and a projection collision. The reference uses
direct raw triple support and partial traces; CBQN uses matrix products
and basis permutations. All 82,034 emitted integer records match the
[pinned SHA-256](fixtures/expected.sha256). Five malformed input cases
are rejected by each runtime. No floating-point tolerance is used.

## Literature

- [Almheiri, Dong and Harlow (2015), Bulk locality and quantum error correction in AdS/CFT](https://arxiv.org/abs/1411.7041).
- [Dong, Harlow and Wall (2016), Reconstruction of bulk operators within the entanglement wedge](https://arxiv.org/abs/1601.05416).
- [Akers et al. (2022), The black hole interior from non-isometric codes and complexity](https://arxiv.org/abs/2207.06536).
- [Parrikar et al. (2024), Relational bulk reconstruction from modular flow](https://arxiv.org/abs/2403.02377).

The finite code does not establish that a gravitational Hilbert space has
this encoding. The descent obstruction alone does not analyze complexity
protection, state-specific reconstruction or a Page curve.

## Recorded benchmark

| Workload | CBQN median ms | C median ms | CBQN max RSS KiB | C max RSS KiB |
| --- | ---: | ---: | ---: | ---: |
| Startup / setup | 7.582 | 1.924 | 4624 | 384 |
| Full replay | 724.750 | 27.178 | 8592 | 512 |

Measured 2026-12-31 UTC on Linux x86-64, Xeon Platinum 8573C,
CBQN c7604dc, GCC 14.2.0. Seven alternating fresh processes per
workload and backend after initial parity replay. All 28 measured
outputs match the expected records. CBQN startup includes its fixed
array setup; C has no equivalent setup outside the full replay.
Full wall time includes assertions and serialization, not compilation.
The [raw CSV](benchmark.csv) records each time, peak RSS and checksum.
These are end-to-end workload timings, not a comparison of equal
instruction counts or ARM64 measurements.
