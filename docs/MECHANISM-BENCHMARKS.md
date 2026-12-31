<!--
========================================================================
SOVEREIGN LEVIATHAN NODE LICENSE
License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
========================================================================

This file is a covered work under the GNU Affero General Public License,
version 3, together with the Sovereign Leviathan additional terms.

Hark, though this node be but a spark,
Its covenant endureth through the dark.

Ignorantia juris non excusat.
-->

# Mechanism-identifiability native replay

| Lane | Records per run | CBQN median (ms) | Fortran median (ms) | CBQN max RSS (KiB) | Fortran max RSS (KiB) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Hydride steady-ramp and errors | 70,007 | 123.790 | 15.959 | 4,496 | 1,040 |
| Isospectral matrix records | 6,603 | 20.732 | 3.998 | 4,880 | 1,040 |

28/28 timed outputs matched the pinned SHA-256 and independent reference byte
for byte. The actual [CSV](mechanism-benchmarks.csv) includes each observed
wall time, peak resident memory, record count and digest.

Measured 2026-12-31 UTC on Linux x86-64, Intel Xeon Platinum 8573C, CBQN
`c7604dc2043701b134b895a4800dd31912b1e955`, GNU Fortran/GCC 14.2.0.
Seven fresh runs per lane/runtime after an untimed replay, alternating
runtime order; existing `measure.c` uses monotonic wall time and child
resource usage. Fortran compiled with `-std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all`.
The timings include executable/interpreter startup, assertions and decimal
record output, not isolated arithmetic throughput. The synthetic workloads
are bounded; neither is a measurement of material behavior or black-hole
dynamics. ARM64 and Jetson runtime performance were not measured.

```sh
make check-mechanism-identifiability
make bench-mechanism-identifiability
```
