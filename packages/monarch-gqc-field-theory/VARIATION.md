# Flat-background variation witness

[VariationalIdentifiability.agda](agda/VariationalIdentifiability.agda) checks the nonminimal stress-tensor identity on Cartesian Minkowski space with the fixed scalar `φ = x`. The curvature-dependent action density vanishes on the prescribed background, but the unrestricted metric variation evaluates to `ξ·diag(−2, 0, 2, 2)`. Reversing the derivative order gives the opposite tensor at unit coupling.

With Agda 2.9.0, run from this directory:

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/VariationalIdentifiability.agda
```

This is an exact integer check of a supplied variation identity, not a derivation of the general functional variation or a solution to the coupled field equations. The material polarization convention remains separate. See the [nonminimal stress tensor in Kontou and Sacchi](https://doi.org/10.1007/s10714-024-03245-5).
