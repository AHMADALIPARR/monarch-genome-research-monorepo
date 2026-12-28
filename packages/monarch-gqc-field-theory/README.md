# GQC coupling reduction

[CouplingReduction.agda](agda/CouplingReduction.agda) checks three algebraic reductions under explicit scalar laws.

| Sector | Checked result |
| --- | --- |
| Polarization–curvature | The Einstein-tensor term reduces to the two coefficients `α + β` and `λ − α/2`. A one-parameter shift leaves the action unchanged. |
| Four-dimensional Einstein background | The contractions then agree in the scaled basis, leaving only `λ + β/4 − α/4` in the original basis. A formal probe distinguishes the direction lost under this restriction. |
| Electromagnetic | Absorbing the extra scalar term into `h` preserves the coefficient. Staying in a restricted model family requires closure under that shift. |

The proof uses `w = P²R/4` as a formal contraction coordinate to avoid division in the scalar interface. It neither realizes the formal probes with physical metrics nor derives field equations, coherence protection, a biological mechanism, or collapse dynamics.

Run from this directory with Agda 2.9.0:

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/CouplingReduction.agda
```

[Flat-background variation witness](VARIATION.md)
