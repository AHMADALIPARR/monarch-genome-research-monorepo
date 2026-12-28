# Opposite winding and spectral identifiability

[TopologicalIdentifiability.agda](agda/TopologicalIdentifiability.agda) checks that an involutive reflection pairing the admissible mode spaces gives a two-way correspondence of nonzero generalized eigenmodes when it intertwines both stiffness and mass. The squared frequency is unchanged.

The exact two-mode example uses opposite signs for the off-diagonal stiffness, identity mass, and the even energy proxy `n²`. The two winding labels share squared frequencies 1 and 3, and no decoder of that record can recover both signs.

Run from this package with Agda 2.9.0:

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/TopologicalIdentifiability.agda
```

The two-mode example is not a discretized vortex Hessian. The abstract result assumes reflection respects the operator domain and boundary conditions. It does not establish a continuum vortex, its full spectrum, its energy, or its linear stability.
