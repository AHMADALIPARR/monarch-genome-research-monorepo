# Periodic bit-row kernels

Two native array implementations and an independent scalar C truth-table
implementation use the same convention: `left = x[i-1]`, `right = x[i+1]`,
with indices modulo width and synchronous update. Rule 30 is
`left xor (center or right)`; Rule 90 is `left xor right`.
Sampled co-activity counts indices with both bits set; its denominator is the
number of aligned samples, not a physical resonance measurement.

```sh
CBQN=BQN UIUA=uiua sh check.sh
CBQN=BQN UIUA=uiua taskset -c 0 sh bench.sh
```

Scripts accept absolute paths to CBQN and Uiua in those environment variables.
The C oracle and Linux measurement helper build using `CC` (default `cc`).
No language packages are installed or downloaded by either script.
The kernels are architecture-independent source. This run was x86-64 only;
Jetson/ARM64 timing is not established here.

## Fixtures and result identity

- One asymmetric 9-cell row, one step per rule: tests each output bit in
  order, plus exact co-activity `2/9` of the input and its Rule 30 result.
  Canonical result SHA-256:
  `3d1b395c771df9338d7d8ce43e5eba9ea5d6c67b9b010ce4fef84d67e9df1c7b`.
- Benchmark: one 4,093-cell row initialized by `i mod 11 < 3` for zero-based
  `i`, independently evolved by each rule for 2,048 steps. The two final rows
  are reduced with one-based weights, followed by the input's unit-shift
  co-activity count. There are 16,764,928 cell updates; no graph transformations
  are timed. The exact ordered record is `4404006 4567043 745`, SHA-256
  `9f9afc6a404a7fef641f5e7e6ee200e4b09158384898117b841a6222c70b66a2`.
  The weighted scores are regression checksums, not elementwise checks of
  every benchmark generation.

Both fixture assertions compare canonical output byte for byte with the C
oracle (tolerance zero). The checksum hashes that output, not the runtime or
the scientific hypothesis.

## Measured benchmark

Linux x86-64, Intel Xeon Platinum 8573C, pinned to CPU 0; GCC 14.2.0
(Debian 14.2.0-19, `-O3`), CBQN `c7604dc` (Singeli), Uiua 0.19.1.
One warm-up and seven timed fresh processes per workload/runtime, alternating
order. Every run was checked against the independent C oracle. The
[startup control and benchmark samples](benchmark.csv) include process
creation, interpreter/program loading, allocation and output. The startup
control only emits zero; startup timings are not subtracted.
RSS is the maximum observed per-process Linux `wait4` peak among the seven
timed runs; it includes the runtime. These timings are not kernel-only or
portable speed claims.

| Runtime | Startup median (ms) | Workload median (ms) | Workload min–max (ms) | Workload max RSS (KiB) |
| --- | ---: | ---: | ---: | ---: |
| Native C | 1.409 | 22.331 | 16.992–33.886 | 512 |
| CBQN | 9.277 | 15.447 | 11.352–24.079 | 4,376 |
| Uiua | 324.948 | 240.063 | 213.366–306.360 | 82,140 |
