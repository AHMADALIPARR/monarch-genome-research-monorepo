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
