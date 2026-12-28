# Comparative matrix geometry

One transformation, two verification boundaries.

| Layer | Result |
| --- | --- |
| [Agda: matrix properties](agda/MatrixProperties.agda) | For any carrier supplying the stated ordered-field laws, the diagonal congruence gives `G(B) = diag(-1,B²,B²,B²)` with determinant `−B⁶`. For `B ≠ 0`, the determinant is negative, the kernel is trivial, and the inertia is `(3,1,0)`. At zero scale, the rank is 1 and there is a nonzero kernel vector. |
| [Agda: signed encoding](agda/SignedEncoding.agda) | The exact signed 16-bit output exists iff the integer scale is in `[-5,5]`. Encoding and decoding agree with the exact determinant there, with the negative sign preserved for nonzero scales. |
| [Alloy](alloy/Geometry.als) | Over `B ∈ {0,1,2}`, signed 8-bit arithmetic with overflow protection: unconditional nondegeneracy fails at 0, determinant preservation fails at nonzero scale 2. No counterexample to conditional nondegeneracy or diagonal signature preservation in that scope. |
| [CBQN geometry kernels](cbqn/README.md) | Batched Cartesian and cylindrical geometry; checked against executable Agda extracts. |
| [Native C check](native/check-encoding.c) | Tested all 65,536 signed 16-bit input scales: 11 accepted exactly, 65,525 rejected. This is an execution check, not Agda extraction or proof-to-ELF correspondence. |

The inertia proof classifies the diagonal eigenvalues independently of the determinant.
The algebra is pointwise, parameterized over explicit laws, with no postulates or concrete
real-number implementation. It does not establish global geometric equivalence.

## Overflow control

At `B=6`, the exact result is `−46656`. Deliberate 16-bit truncation produces
`0x49C0`, which decodes to `+18880`; both exactness and sign preservation fail.
The checked encoder rejects before multiplying.

## Run

With Agda 2.9.0, a C11 compiler and Java with the Alloy 6.2.0 distribution jar:

```sh
make check ALLOY_JAR=/absolute/path/to/org.alloytools.alloy.dist.jar
```

Run `make agda`, `make alloy ALLOY_JAR=…`, or `make native` separately.

The [OWL graph](ontology/comparative-geometry.ttl) records proof, encoding,
and execution separately. It distinguishes the [superseded v4 estimate](https://arxiv.org/abs/gr-qc/9905084v4)
from the [corrected v5](https://arxiv.org/abs/gr-qc/9905084v5) and
[published result](https://doi.org/10.1088/0264-9381/16/12/314).
These are theoretical estimates, not observations. Energy conditions and physical
realizability are outside this package.
