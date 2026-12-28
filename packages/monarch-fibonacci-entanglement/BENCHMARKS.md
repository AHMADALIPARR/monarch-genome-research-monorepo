# Array scout runtime benchmarks

```sh
make check-fibonacci-entanglement check-array-scouts check-uiua-scouts
make --no-print-directory -s bench-array-scouts
```

Prerequisites: Ruby, CBQN (`BQN`) and Uiua 0.19.1. Use `RUBY`, `CBQN` and
`UIUA` to select executables. The wrapper emits CSV. It runs each child
once before timing, then measures seven fresh processes per runtime and workload,
rotating runtime order. Every process must exit successfully and return the
expected integer checksum. Elapsed wall time includes interpreter startup,
source loading, allocations, and checksum reduction. The reported time per
item amortizes all those costs; it is not an isolated operation latency.

| Workload | Items per process | Expected checksum |
| --- | ---: | ---: |
| Fibonacci words | 12,000 regenerated words, cycling generations 5–10 | 1,528,000 |
| Two-qubit scout | 65,536 states cycling 256 small integer input vectors | 21,463,040 |

The word checksum adds length plus three times the B count for every word.
The state checksum sums the squared-concurrence pair and position-weighted
joint Born record after a CNOT. Inputs are deterministic and nonzero. Ruby
uses simultaneous text substitution for words and a separate exact-integer
reference for states. CBQN and Uiua use the native repository kernels.
The timed CBQN implementations include their input guards; the Uiua finite
fixture functions do not implement the same guard policy. These are a comparison
of the chosen workloads and implementations, not a language-wide ranking.
The existing untimed CBQN fixture also checks weighted-chain flux and ZZ
correlation. Neither is included in these cross-runtime timings.

## Measured run

2026-12-28 UTC, Linux x86-64, Intel Xeon Platinum 8573C, pinned to CPU 0.
Ruby 3.3.14, Uiua 0.19.1 (no-audio build), CBQN
`c7604dc2043701b134b895a4800dd31912b1e955` (Singeli x86-64, FFI disabled).
Base: Monarch `acf2547`, with the harness and shared Uiua bindings in this patch.

`taskset -c 0 make --no-print-directory -s bench-array-scouts`

| Workload | Runtime | Median ms | Min–max ms | ns/item |
| --- | --- | ---: | ---: | ---: |
| Fibonacci words | Ruby reference | 782.437 | 725.803–828.820 | 65203.1 |
| Fibonacci words | CBQN | 14.014 | 12.958–23.250 | 1167.8 |
| Fibonacci words | Uiua | 255.047 | 232.970–319.671 | 21253.9 |
| Two-qubit scout | Ruby reference | 147.912 | 142.127–156.607 | 2257.0 |
| Two-qubit scout | CBQN | 101.235 | 92.245–125.065 | 1544.7 |
| Two-qubit scout | Uiua | 906.043 | 829.993–959.004 | 13825.1 |
