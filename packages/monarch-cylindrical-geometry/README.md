# Cylindrical metric invariants

[CylindricalGeometry.agda](agda/CylindricalGeometry.agda) checks a diagonal cylindrical metric with lapse `L`, radial scale `Aᵣ`, axial scale `B`, and angular scale `C`.

| Result | Expression or condition |
| --- | --- |
| Determinant | `−(L Aᵣ B C)²`; nonzero when the four scales are nonzero. |
| Spatial volume density | `Aᵣ B C`, or `B³ρ` for `Aᵣ = B` and `C = Bρ`. |
| Lateral area per coordinate axial length | `2πBC`, or `2πρB²` in the spatially conformal case. |
| Constant scales | The diagonal pullback of the flat cylindrical metric matches the scaled metric under `t′ = Lt, ρ′ = Bρ, z′ = Bz, φ′ = φ`. |

The determinant vanishes at the axis in this chart; that is not a curvature singularity test. Area and volume multipliers compare fixed coordinate regions, not the same region under a coordinate change. The algebraic model does not prove variable-scale curvature, an energy-condition integral, a stable geometry, or a physical mechanism.

From this package, with Agda 2.9.0:

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/CylindricalGeometry.agda
```
