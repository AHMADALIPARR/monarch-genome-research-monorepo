# Nonlinear wall checks

| Source | Checked result |
| --- | --- |
| [VacuumIdentifiability.agda](agda/VacuumIdentifiability.agda) | Preserves the original potential as a negative control. Checks both derivatives, the disordered saddle, the nonstationary proposed coherent endpoint, and the stationary conformal-factor equation. |
| [ValleyConstraintObstruction.agda](agda/ValleyConstraintObstruction.agda) | Keeps the replacement potential separate. Checks the three zero-energy stationary endpoints and their Hessian coefficients. For nonzero `K_B α`, the integrated constant-coefficient wall equation on the proposed valley cannot hold at two distinct nonzero amplitudes. |

The valley result takes the integrated static equation as input. The Derrick check differentiates `Egrad + s²Epot`; it assumes the continuum scaling law and an admissible dilation. Neither module constructs a coupled wall, solves a periodic problem, or derives a physical mechanism.

Run from this directory with Agda 2.9.0:

```sh
for f in VacuumIdentifiability ValleyConstraintObstruction; do
  agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda "agda/$f.agda" || exit
done
```
