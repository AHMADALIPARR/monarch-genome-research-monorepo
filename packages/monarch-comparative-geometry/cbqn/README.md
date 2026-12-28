# CBQN geometry kernels

Run `make check-geometry-cbqn` from the repository root with CBQN (`BQN`), Agda 2.9.0 and Node.js on PATH. For alternate executable paths, set `CBQN`, `AGDA` or `NODE`. The kernels themselves require only CBQN.

Import `geometry.bqn` with `•Import`. Each input row is independent; all values below are exact integers within the enforced domain. Column positions are in the order shown.

| Kernel | Input | Output |
| --- | --- | --- |
| `Cartesian` | Vector of integer scales `B`, from −255 through 255 | Table: `g_tt, g_xx, g_yy, g_zz, det, n_positive, n_negative, n_zero, rank`. |
| `Signed16` | Vector of integer scales `B`, from −5 through 5 | Vector of unsigned words holding the signed 16-bit determinant. |
| `Cylindrical` | Four columns `L, A_r, B, C`, each integer 0–32 | Table: `g_tt, g_rr, g_zz, g_phiphi, det, volume_density, lateral_area_density, circumference_per_radian`. |
| `ConformalCylindrical` | Three columns `L, B, rho`, each integer 0–16 | Same output as `Cylindrical`, evaluated at `(L, B, B, B*rho)`. |

The lateral area density is per coordinate axial length and per radian; multiply by the full angle to integrate around the cylinder. Zeros are allowed as algebraic boundary cases, including the cylindrical coordinate axis; a zero chart determinant is not a curvature test. There is no curvature calculation in these kernels. Cartesian intermediates are bounded by `255^6 < 2^53`; both cylindrical envelopes bound intermediates by `2^40`. `Signed16` rejects scale 6 instead of silently returning `0x49C0`.

## Agda cross-check

The replay safe-checks and extracts the existing [matrix](../agda/MatrixProperties.agda), [signed encoding](../agda/SignedEncoding.agda), and [cylindrical](../../monarch-cylindrical-geometry/agda/CylindricalGeometry.agda) modules to temporary JavaScript using Agda's backend. The harness supplies BigInt arithmetic to the extracted executable definitions. It checks every output field for 511 Cartesian scales, 11 signed words, 627 cylindrical samples and 731 conformal samples, plus shape and input guards. The two cylindrical grids include the coordinate axis, degenerate scale cases and the maximum supported inputs. The oracle also checks the constant-coordinate pullback in the conformal grid.

The CBQN source is a hand port, not generated BQN. The replay is a bounded differential execution check, not a proof of the CBQN runtime or backend.
