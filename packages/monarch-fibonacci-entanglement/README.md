# Fibonacci and entanglement

A symbolic Fibonacci frequency mapping and a separate two-qubit reference model. Neither consumes DNA, and there is no asserted link between the two models.

```sh
make check-fibonacci-entanglement
ruby packages/monarch-fibonacci-entanglement/ruby/model.rb entanglement
ruby packages/monarch-fibonacci-entanglement/ruby/model.rb frequencies 10
```

The Ruby implementation has no gem dependencies. The frequency command emits CSV, not audio.

## Fibonacci word and frequency mapping

The Ruby reference makes the replacements `A → AB, B → A` simultaneously in each generation. Sequential global replacements would not implement this substitution. Starting at `A`, ten iterations give 144 symbols.

For zero-based index `k`, the projected weight is `0.618^(k + offset)`, with offset 0 for A and 1 for B. The maximum is 1 because every word begins with A. The supplied exponent 1.5 maps this weight to `440 × weight^1.5` Hz. This is a frequency map, not a Fourier spectrum, a physical energy measurement or a harmonic series. Frequencies fall below hearing without transposition; the CSV retains log-frequency when long runs underflow the linear float.

## Two-qubit fixture

Order: `|00>, |01>, |10>, |11>`. CNOT uses the first qubit as control. The input `[0.5, 0.5, 0.5, 0.5]` is separable and is unchanged by CNOT; its concurrence stays at zero and the readout is `[0.5, 0.5]`. A positive control prepares a Bell state by applying CNOT to `|+0>`; its concurrence is 1 up to floating-point error.

The proposed concurrence threshold selects the first maximal Born probability and returns the matching basis vector. It is a deterministic modeling rule, **not** a physical measurement or collapse law. The tests distinguish the Bell state before the gate from the selected basis state after it.

## Original material

- [Original mixed-language sketch](source/original-sketch.txt), preserved as submitted. The 256-qubit loop is pseudocode: `std.qh`, the expectation calculation, and a convergence bound are unspecified. It uses Ry.
- [Q# manifold step](source/ManifoldOptimization.qs), separated from the same sketch. It uses Rx, not Ry, so the two rotations are not presented as equivalent. The Q# fragment and 256-qubit loop are not compiled or simulated by the Ruby check.

## Exact CBQN scouts

Run `make check-array-scouts` with Ruby and CBQN on PATH (or set `RUBY` and `CBQN`).
Ruby supplies the 144-symbol word; CBQN maps it to open-chain bond weights with
`J_A=2`, `J_B=5` and runs the array fixtures. The kernel does not need Node,
square roots, division or an eigensolver.

| CBQN entry | Input | Output |
| --- | --- | --- |
| `Cnot` | Four real integer amplitude numerators | CNOT-permuted numerators |
| `Concurrence2` | Same | Unreduced pair `[4(ad−bc)^2, (a²+b²+c²+d²)^2]` |
| `MarginalRecord` | Same | `[c²+d², b²+d², a²+b²+c²+d²]` |
| `Couplings` | Dyadic: two strengths on the left, A/B word on the right | One weight per symbol |

Amplitude numerators in `[-4095,4095]` are exact in the kernel's numerical
envelope, and the all-zero input is rejected. The product and Bell witnesses
both give normalized marginals `[1/2,1/2]`, but their concurrence records
are `[0,16]` and `[4,4]`. The sweep checks 2,400 nonzero states over
`[-3,3]^4` and a guard suite rejects five invalid inputs. These are
finite computation checks, not an Agda proof or a 256-qubit simulation.
