# Monarch factorization

Finite-dimensional, exact rational models distinguishing independence,
classical shared-sector correlation, entanglement and replica preparation.
This is a mathematical benchmark, not a JT gravity, SYK or N=4 SYM
simulation or a derivation of gravitational path-integral cancellation.

## Mathematical boundaries

```mermaid
flowchart TD
 A[Two subsystems] --> B[Independent product]
 A --> C[Shared classical sector]
 A --> D[Entangled state]
 B --> E[Trace factorization]
 C --> F[Conditioned factorization]
 C --> G[Ensemble covariance]
 D --> H[Coherent observables]
 G --> I[Shared versus independent replicas]
 H --> I
 I --> J[Preparation-aware reconstruction]
```

### Independent traces and ensembles

For finite indexed rational matrices, tensor trace and matrix multiplication
factorize:

```text
Tr(A ⊗ B)                  = Tr(A) Tr(B)
(A ⊗ B)(C ⊗ D)              = AC ⊗ BD
Tr[(ρ ⊗ σ)(O_A ⊗ O_B)]      = Tr(ρ O_A) Tr(σ O_B)
```

The identities are proved by finite-sum algebra for arbitrary finite index
lists. Tensor-product trace factorization assumes the independent product;
unitarity alone does not imply it. The CNOT permutation sends the product
state |+0> to the Bell state, changing a factorizing Z observable into a
nonfactorizing correlation.

A binary shared sector α with probability p for the first sector gives
the exact connected residual:

    E[ab] - E[a]E[b] = p(1-p)(a0-a1)(b0-b1).

With sectors (a,b)=(2,3) and (6,9), and p=1/2, the mean product is 30,
product of means 24, residual 6. Either fixed sector has zero such
residual. The general finite centered-covariance identity assumes
normalized weights; the binary probability interpretation additionally
requires 0 <= p <= 1. Deterministic coarse-graining over a fixed sequence
can also produce covariance. This does not identify the underlying
physical origin of the averaging.

### Coherence family and entanglement

In basis (00,01,10,11), the real rational family is

    ρ(c) = (1/2) [[1,0,0,c],
                  [0,0,0,0],
                  [0,0,0,0],
                  [c,0,0,1]],   -1 <= c <= 1.

Coq proves trace one, positivity of its full real quadratic form, both
marginals I/2, Z expectations, X correlation = c, purity
(1+c²)/2, and negative partial-transpose quadratic forms for c>0
and c<0. Symmetry is explicit in the matrix, so the real quadratic-form
positivity also extends to complex vectors by splitting real and imaginary
parts. The [Peres criterion](https://arxiv.org/abs/quant-ph/9604005)
implies entanglement for nonzero c; the criterion itself is not formalized
here. At c=0 the explicit classical diagonal mixture is separable.

| Observable | Bell c=1 | Classical mixture c=0 |
|---|---:|---:|
| Reduced state A | I/2 | I/2 |
| Reduced state B | I/2 | I/2 |
| Z ⊗ I | 0 | 0 |
| I ⊗ Z | 0 | 0 |
| Z ⊗ Z | 1 | 1 |
| Connected Z correlation | 1 | 1 |
| X ⊗ X | 1 | 0 |
| Global purity | 1 | 1/2 |
| Entangled (Peres witness) | Yes | No |

Equal Z records do not identify coherence. Purity loses the sign of c,
whereas X⊗X recovers c within this family. This is not universal mixed-state
tomography.

### Critical replica distinction

For independently prepared copies, the right-SWAP permutation satisfies

    Tr[(A ⊗ B) SWAP] = Tr(AB).

For identical states this is the purity. However, if the two copies sample
the **same** classical sector, the two-copy state is an ensemble of
products rather than a product of ensemble averages. For real symmetric
finite matrices A and B, define ρ̄ = pA + (1-p)B. The exact identity is

    Shared SWAP      = p Tr(A²) + (1-p) Tr(B²)
    Independent SWAP = Tr(ρ̄²)
    Shared - independent = p(1-p) Σᵢⱼ (Aᵢⱼ - Bᵢⱼ)².

The gap is nonnegative for probability weights and zero in a fixed sector.
For orthogonal pure sectors |00> and |11> with p=1/2, the single copy
is the classical mixture, but shared SWAP = 1 and independent SWAP = 1/2.

| Preparation | Single-copy Z correlation | Single-copy XX | Two-copy SWAP |
|---|---:|---:|---:|
| Bell (independent copies) | 1 | 1 | 1 |
| Classical mixture (independent labels) | 1 | 0 | 1/2 |
| Classical mixture (shared label) | 1 | 0 | 1 |

Consequently **even the Z record augmented by SWAP is non-injective when
replica preparation is unknown**. A decoder recovering the coherence
from this record in both scenarios is formally impossible. A
preparation log and an independent phase-sensitive probe resolve the
specific ambiguity. Neither an observed connected correlator nor a
replica SWAP of 1 on its own establishes entanglement or a gravitational
wormhole.

## Coq modules

| Module | Closed assumption checks |
|---|---:|
| TensorTrace.v | 8 |
| AlphaEnsemble.v | 5 |
| BellMixture.v | 15 |
| CoherenceFamily.v | 12 |
| ReplicaSwap.v | 3 |
| SharedAlpha.v | 7 |
| NonIdentifiability.v | 6 |
| FiniteEnsemble.v | 11 |
| CyclicReplica.v | 9 |
| AllOrderNonIdentifiability.v | 12 |
| Total | 88 |

```sh
make check-factorization
make bench-factorization
make bench-replica-calculus
```

Coq 8.20.1 / OCaml 5.3.0: all 88 named assumption checks closed under the
global context. No new axioms or admits. CBQN c7604dc implements tensor
products, traces, reduced states, partial transpose, SWAP and both replica
preparations using bounded integer numerators. C11 independently evaluates
the same fixtures. For the native coherence family c=m/d, the matrix
numerators share denominator 2d; purity and SWAP use denominator (2d)^2.
For the α fixture p=k/d the shared and independent SWAP numerators are
recorded with their respective denominators. The integer output order is
defined in the replay and reference sources.

All 288 signed coherence cases (d=1..16, -d<=m<=d) and 152 binary
ensemble cases (d=1..16, 0<=k<=d) pass; 7,315 integer records match
byte-for-byte, including the tensor and CNOT controls; eight invalid
requests are rejected. The output SHA-256 is pinned in
[expected.sha256](fixtures/expected.sha256). No floating-point error
tolerance is used.

[Raw benchmark](benchmark.csv), 2026-12-30 UTC, Linux x86-64, Intel Xeon
Platinum 8573C, GCC 14.2.0, CBQN c7604dc native build (FFI disabled).
Seven fresh processes per workload/backend, alternating order after a
single full replay. Every measured output is compared to its expected
record. Wall time includes startup, verification and output serialization;
compilation is excluded.

| Workload | CBQN median ms | C median ms | CBQN max RSS KiB | C max RSS KiB |
|---|---:|---:|---:|---:|
| Startup | 10.508 | 1.469 | 4496 | 384 |
| Full replay | 58.797 | 2.145 | 5008 | 512 |

All 28 measured batches matched. The CBQN kernel asserts additional
identities; these are end-to-end runtime measurements, not an equal
instruction-count comparison or ARM64 benchmark.

## General finite ensembles and higher-order replicas

For a finite probability distribution with real symmetric rational sector
matrices ρᵢ and normalized nonnegative weights pᵢ:

    ρ̄ = Σᵢ pᵢ ρᵢ
    S_shared - S_independent
      = (1/2) Σᵢ Σⱼ pᵢ pⱼ ||ρᵢ - ρⱼ||²_HS.

FiniteEnsemble.v proves the scalar pairwise variance identity by finite
sums, then lifts each matrix entry into the Hilbert–Schmidt squared norm.
It proves nonnegativity and the exact equality condition: the gap is zero
if and only if all positive-weight sector matrices agree entrywise on the
specified finite index set. Zero-weight labels impose no equality condition.

For an arbitrary finite matrix A and positive replica order n,

    Tr(P_n A^⊗n) = Tr(A^n)

is defined and proved in CyclicReplica.v via the actual tensor entries.
It enumerates all length-n index tuples and multiplies the entries joining
each index to the next cyclically. The trace of the resulting contraction
is equal to the trace of the matrix power by induction on the length of
the open chain. The theorem covers arbitrary finite index lists and
positive orders over rational entries, not just the six tested orders.
The zero-replica contraction has the scalar convention 1; it is not
identified with the trace of the ordinary identity matrix.

The independent-label tensor theorem also directly enumerates all length-n
sector label words and weights each by the product of its probabilities.
The result is the tensor entry of the averaged single-copy state raised
to the tensor power, for index tuples of equal length n. Thus the
independent preparation is distinguished from the shared-label mixture
rather than silently imposing the product structure.

For the Bell state and the equal mixture of |00> and |11>:

| Replica order n | Bell | Independent mixture | Shared-label mixture |
|---:|---:|---:|---:|
| 1 | 1 | 1 | 1 |
| 2 | 1 | 1/2 | 1 |
| 3 | 1 | 1/4 | 1 |
| 4 | 1 | 1/8 | 1 |
| 5 | 1 | 1/16 | 1 |
| 6 | 1 | 1/32 | 1 |
| All positive n | 1 | 2^(1−n) | 1 |

AllOrderNonIdentifiability.v proves the last row for every positive n
using the idempotent or scaled-idempotent property of the actual matrices.
The two ambiguous preparations also share the single-copy Z record.
For any finite list of positive orders, canonical rational records are
literally equal; no deterministic decoder of that finite record can recover
their different X coherence. For all orders simultaneously, the
observation functions are pointwise equal. No decoder respecting that
observational equality can recover both coherence values. That
extensionality requirement is explicit in the theorem; no functional
extensionality axiom is used. These are not claims about arbitrary
entangling replica measurement operators outside the stated record.

### Native higher-order verification

The separate [replica benchmark](replica-benchmark.csv) preserves the
original binary benchmark unchanged. CBQN and C enumerate all 164
three-sector weight tuples with integer denominator 1..8, directly
checking the doubled pairwise-variance numerator. They also independently
contract the cyclic diagonal and compute matrix-power traces for orders
1..6 on four density matrices and two signed rational-matrix numerator
fixtures. The additional output has 1,354 bit-exact integer records,
including the denominator and shared/independent numerators. Seven
invalid input cases are rejected. The existing check gate includes
the additional proof and native replay.

| Workload | CBQN median ms | C median ms | CBQN max RSS KiB | C max RSS KiB |
|---|---:|---:|---:|---:|
| Startup | 16.882 | 2.330 | 5008 | 384 |
| Replica replay | 97.543 | 2.695 | 5008 | 512 |

Seven fresh-process batches per workload/backend, 28/28 exact matches,
startup and serialization included, on the same toolchain family and CPU
model (2026-12-30 UTC). The original benchmark remains separately
recorded. These are bounded native replays; the arbitrary-order identities
are the Coq results.

## Literature and scope

- [Saad, Shenker, Stanford (2019), JT gravity as a matrix integral](https://arxiv.org/abs/1903.11115).
- [Marolf and Maxfield (2020), Transcending the ensemble](https://arxiv.org/abs/2002.08950).
- [Almheiri et al. (2020), Replica Wormholes and the Entropy of Hawking Radiation](https://arxiv.org/abs/1911.12333).
- [Saad et al., Wormholes without averaging](https://arxiv.org/abs/2103.16754).
- [Saad, Shenker and Yao, Comments on wormholes and factorization](https://arxiv.org/abs/2107.13130).

The matrix-integral interpretation motivates ensemble covariance models;
factorization in a fixed decoupled boundary theory is a different
condition from a shared-sector or entangled preparation. The cited
fixed-coupling toy-model analysis does not establish a nonperturbative
cancellation theorem for AdS5 × S5. The finite identities here neither
compute a Page curve nor resolve the higher-dimensional factorization
problem. Quantum-walk sectors and gravitational α sectors are not
identified.
