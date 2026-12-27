# Channel–instrument separation

Two qubit instruments can agree after their outcome records are discarded.
They need not agree when the outcomes are retained.

[ChannelWitness.agda](agda/ChannelWitness.agda) proves the averaged
matrix maps are equal entrywise for arbitrary 2×2 inputs over the stated
additive laws. Conjugation by Z and the two basis projections are
defined entrywise. The maps use the same denominator: for input
denominator D, the common output denominator is 2D. Both numerators
retain the doubled diagonal entries and erase the off-diagonal entries.

With the exact input |+⟩, both instruments give I/2 after averaging.
The random I/Z instrument has conditional states |+⟩ and |−⟩;
the projective Z measurement has conditional states |0⟩ and |1⟩.
The checked witness shows the |+⟩ branch equals neither projective
branch, even if the outcomes are relabeled.

From this package directory:

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/ChannelWitness.agda
```

Checked with Agda 2.9.0. This gives CWP and GQC a common mathematical
test case, not a geometry-to-channel coupling. Coordinate covariance,
biological claims, objective collapse, and teleportation are out of scope.
