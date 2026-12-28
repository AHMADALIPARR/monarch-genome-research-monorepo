# Cylindrical metric invariants

[CylindricalGeometry.agda](agda/CylindricalGeometry.agda) checks a diagonal cylindrical metric with lapse `L`, radial scale `Aᵣ`, axial scale `B`, and angular scale `C`.

## Tubulin wall

| Cutaway | Wall lattice | Cross-section |
| :---: | :---: | :---: |
| <a href="images/tubulin-wall-cutaway.jpg"><img src="images/tubulin-wall-cutaway.jpg" width="200" height="150" alt="Cutaway of the tubulin wall and lumen"></a> | <a href="images/tubulin-wall-lattice.jpg"><img src="images/tubulin-wall-lattice.jpg" width="200" height="150" alt="Side view of axial protofilaments"></a> | <a href="images/tubulin-wall-cross-section.jpg"><img src="images/tubulin-wall-cross-section.jpg" width="150" height="150" alt="End-on view of the tubulin wall and lumen"></a> |
| The wall’s inner surface bounds the hollow lumen; the outer surface faces outward. | Repeating αβ-tubulin dimers form protofilaments that run along the axial coordinate `z`. | The end-on view shows the radial wall thickness and the circumference around the lumen. |

These are schematics, not micrographs or evidence of expanded spacetime. The cross-section’s colors are illustrative: α- and β-tubulin alternate along a protofilament, not in separate radial layers. See [the cryo-EM lattice study](https://pmc.ncbi.nlm.nih.gov/articles/PMC4634897/). Click any image for the original.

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
