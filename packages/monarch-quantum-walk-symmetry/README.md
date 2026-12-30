# Symmetry-preserving quantum walks

Exact Boolean orbit algebra, finite Johnson graph Hamiltonians, and a
rational unitary step. The two walks are different: a parity-conditioned
bit complement is not the Johnson graph adjacency operator, and neither
is an established model of physical wormhole dynamics.

## Algebraic invariants

For an even width N >= 2, let p(x) be the XOR of the bits of x and
W(x) = x XOR p(x)1, where 1 is the all-ones word. Then
W² = I and (W-I)² = 0 over F₂. The latter follows because the all-ones
word has even parity. The signed eigenvalues +1 and -1 coincide in F₂.

In the complex permutation lift each even-parity word is fixed, and the odd
words form complementary two-element orbits. Each pair has a sum
eigenvector (+1) and a difference eigenvector (-1). The exact multiplicities
are (3·2^(N-2), 2^(N-2)); in contrast, the half-turn on a cycle of length 2^N
has multiplicities (2^(N-1), 2^(N-1)). Thus these full permutation operators
cannot be similar. The Coq count uses exhaustive duplicate-free tuple
enumeration for arbitrary N, never a bounded table as a universal claim;
the integer sum/difference identities certify the two-element spectral
blocks, and the multiplicity inequality is proved for every N >= 2.

| N | States | Fixed | Paired orbits | +1 | -1 |
|---:|---:|---:|---:|---:|---:|
| 2 | 4 | 2 | 1 | 3 | 1 |
| 4 | 16 | 8 | 4 | 12 | 4 |
| 6 | 64 | 32 | 16 | 48 | 16 |
| 8 | 256 | 128 | 64 | 192 | 64 |
| 10 | 1024 | 512 | 256 | 768 | 256 |
| 12 | 4096 | 2048 | 1024 | 3072 | 1024 |

A restricted intertwiner exists on the odd-parity sector: encode each word
by the false-leading representative and an orientation bit. W reverses
that bit, preserving the representative. The decoder reconstructs the
original word. Indexing any enumerated set of m representatives by j in
[0,m), the side coordinate gives j or m+j; adding m modulo 2m exchanges
the sides. The Coq module proves both identities independently. The
geometric reciprocal invariant q+1/q has the same ambiguity, which the
oriented record q-1/q resolves by recovering 2q from their sum.

## Genuine graph walks

The Johnson graph J(n,k) has k-element subsets of an n-element set as
vertices. Adjacent subsets differ by one element exchange (Hamming
distance two). For n=2k, complement preserves the vertex set and the
adjacency relation, including when k is odd. This graph involution is
independent of the parity-conditioned W above.

```mermaid
flowchart LR
 A[Johnson adjacency H] --> P[Complement symmetry J]
 P --> E[Even sum basis V+]
 P --> O[Odd difference basis V-]
 E --> K[Reduced K+]
 O --> L[Reduced K-]
 E --> S[Orbit-sum measurement]
 O --> D[Independent differential probe]
```

For the genuine graph Hamiltonian H=A (adjacency), unnormalized bases
V+ and V- consist of sums/differences of complementary vertices.
The kernel checks H V± = V± K±, J²=I, HJ=JH, the Gram identities
V±ᵀV±=2I, and V+ᵀV-=0. Thus the subspaces are invariant under H, and
the corresponding power identities hold. CBQN checks the fourth power
in addition to the first. The complex exponential preserves these same
subspaces by its power-series definition; it is not numerically simulated
here. Orbit sums cannot see the odd-sector amplitude; an independent
difference probe recovers it.

| Graph | Vertices | Degree | Complement pairs |
|---|---:|---:|---:|
| J(4,2) | 6 | 4 | 3 |
| J(6,3) | 20 | 9 | 10 |
| J(8,4) | 70 | 16 | 35 |

For J(4,2), K+ has diagonal zero and off-diagonal 2, whereas K-=0.
The two-dimensional degenerate eigenvalue -2 and the eigenvalue 4 in
K+ differ from the three zero eigenvalues in K-. These are exact finite
matrix identities. The general complement automorphism is proved on
Boolean words, while the explicit matrix reduction is proved for J(4,2)
and runtime-checked for all three sizes.

## Exact unitary step

For J(4,2), write the Cayley transform C=(I+iH)^(-1)(I-iH).
The rational real and imaginary numerators R,S, over the shared
denominator 85, are

    R = 17 I - 68 J - 4 Ones
    S = 34 (I+J) - 18 Ones

Coq and CBQN verify R-HS=85I, S+HR=-85H, and
RᵀR+SᵀS=85²I, RᵀS=SᵀR. Both numerators commute with J; the odd sector
is fixed by this step. This is an exact unitary rational Cayley step,
not the continuous-time propagator e^(-iH) at t=1 or a tunneling result.

## Native validation

```sh
make check-quantum-walk-symmetry
make bench-quantum-walk-symmetry
```

Coq 8.20.1 / OCaml 5.3.0: 25 assumption checks in ParityInvolution.v
and 22 in JohnsonReduction.v, all closed under the global context.
No admitted theorem or new axiom. CBQN c7604dc and independent C11
reference (GCC 14.2.0): 13,466 integer outputs match byte-for-byte,
including all graph adjacency, complement and quotient matrices and
the Cayley numerators; five invalid runtime inputs are rejected.
Exact output SHA-256 is pinned in fixtures/expected.sha256.

[Measured batches](benchmark.csv), 2026-12-30 UTC, Linux x86-64,
Intel Xeon Platinum 8573C. Seven fresh processes per workload/backend,
alternating order after an initial full replay; each output compared
against its exact reference. Wall time includes startup, checks and
serialization; compilation excluded.

| Workload | CBQN median ms | C reference median ms | CBQN max RSS KiB | C max RSS KiB |
|---|---:|---:|---:|---:|
| Startup | 14.496 | 1.650 | 4368 | 384 |
| Full replay | 82.333 | 5.626 | 5008 | 640 |

All 28 timed outputs matched. CBQN asserts more matrix identities than
the output-generating C reference, so these are end-to-end replay
measurements, not equivalent instruction-count or language rankings.
The symbolic geometry POSIX measurement harness is reused.

## Research provenance

- [Di Molfetta, Brachet and Debbasch (2013), massless Dirac walks](https://arxiv.org/abs/1212.5821).
- [Arrighi, Facchini and Forets, curved spacetime walks](https://arxiv.org/abs/1505.07023).
- [Bao, Su and Usatyuk (2019), wormhole traversability via quantum random walks](https://arxiv.org/abs/1906.01672).
- [Jafferis et al. (2022), quantum processor wormhole model](https://www.nature.com/articles/s41586-022-05424-3).
- [Kobrin et al. (2025), small commuting model critique](https://www.nature.com/articles/s41586-025-08939-7) and [authors' reply](https://www.nature.com/articles/s41586-025-08995-z).

The literature motivates unitary and symmetry-preserving reductions,
channel tests and independent validation. This package is a discrete
algebraic benchmark, not a gravity simulation, a reproduction of SYK or
ER=EPR, a physical channel-capacity claim, or a demonstrated novel
physical correspondence. No sealed source code is imported.

## Dynamical extension (draft: native proof gate pending)

This follow-up preserves the Hamiltonian, basis and exact Cayley step
from the spectral milestone. In the J(4,2) even sector,

    Re(U+) = (-51 I - 8 Ones)/85
    Im(U+) = (68 I - 36 Ones)/85

and U- = I in the odd sector. The shared denominator 85 corresponds to
C=(I+iH)^(-1)(I-iH), not exp(-iH). The even operator is not the identity;
its particular invariant states are not assumed to move.

CayleyDynamics.v contains a dimension-independent pointwise transport
argument under explicit add/subtract, Hamiltonian, scalar transport,
Cayley solve and target denominator injectivity hypotheses. Iteration
and left-inverse recovery are formulated for arbitrary natural step
counts. The concrete J(4,2) layer expands the imported matrices and
uses complex integer numerators, with a common positive denominator
85^n. The normalized decoder is V^T/2 because V^T V=2I. This is not
a claim that V is an orthonormal embedding. Exact rational equality
uses Qeq; the odd numerator is scaled by the denominator, so the
represented state is stationary.

The existing make check-quantum-walk-symmetry gate includes the new
module and checks every printed assumption. The 47 prior checks remain
in the original modules; the 35 additional assumption queries are
planned, not observed as passing. No Coq runtime was available when
this draft was prepared. An independent BigInt arithmetic replay
checked 2,322 assertions: 12 Cayley column equations and both real and
imaginary sector embedding/recovery identities for seven fixtures
per sector at steps 0 through 32, plus odd stationary identities.
That replay is supplemental arithmetic evidence, not a proof-gate
result or a newly benchmarked native workload.

No change to the Hamiltonian, native kernels, original benchmark data,
or sealed source. No physical wormhole or ER=EPR claim.
