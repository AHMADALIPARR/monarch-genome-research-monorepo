# Winding reconstruction and conformal elimination

| Module | Checked result |
| --- | --- |
| [TopologicalReconstruction.agda](agda/TopologicalReconstruction.agda) | Phase-current conjugation changes the orientation sign but not squared current. One orientation bit resolves the exact two-label spectral collision. |
| [ConformalElimination.agda](agda/ConformalElimination.agda) | Quadratic completion and Schur reduction under the stated operator assumptions. At the same background, the exact example has frozen stiffness +1 and relaxed stiffness −1. |

Run from this package with Agda 2.9.0:

```sh
for f in TopologicalReconstruction ConformalElimination; do
  agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda "agda/$f.agda" || exit
done
```

The reconstruction proof uses [TopologicalIdentifiability.agda](agda/TopologicalIdentifiability.agda) unchanged. A sign bit resolves the two-label collision but does not recover an unknown magnitude. The module does not prove the continuum circulation formula. The elimination proof assumes the conformal inverse exists; it does not compute a finite-disk vortex.

## Static versus dynamic records

[DynamicResonanceRecord.agda](agda/DynamicResonanceRecord.agda) varies only
the eliminated coordinate's mass. Both examples have frozen stiffness
+1 and relaxed stiffness −1. With `s = ω²`, the characteristic
polynomials are `s² − 3s − 2` and `2s² − 4s − 2`. Exact rational endpoint
signs give disjoint brackets for their negative real roots. A polynomial
certificate also shows they have no common root. The example checks the
full determinant at an eliminated-block pole rather than dividing through it.

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda -i ../monarch-nonlinear-solitons/agda agda/DynamicResonanceRecord.agda
```

## Bounded noise and calibration

- [NoiseBoundedReconstruction.agda](agda/NoiseBoundedReconstruction.agda)
  checks the two inverse identities and the sharp normalized error gain
  `4 + |ε|/2` for known calibration and bounded per-channel errors.
- [CalibrationIndependentReconstruction.agda](agda/CalibrationIndependentReconstruction.agda)
  checks the separate calibration-error term and a measurement collision
  when calibration is unknown. Measuring the sum and difference directly
  recovers both coordinates independently of ε, with unit worst-case gain.

Both modules use explicit ordered-scalar hypotheses for the error bounds.
No hardware noise or calibration model is assumed.

```sh
for f in NoiseBoundedReconstruction CalibrationIndependentReconstruction; do
  agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda -i ../monarch-nonlinear-solitons/agda "agda/$f.agda" || exit
done
```
