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

## Recovery with the outcome record

[ConditionalRecovery.agda](agda/ConditionalRecovery.agda) proves that
applying the recorded I/Z branch again restores the input. The proof
uses involutive negation of the off-diagonal entries.

For projective Z measurement, the distinct inputs |+⟩ and |−⟩ give the
same full labeled record: the two subnormalized branch states coincide,
so their probabilities and normalized states also coincide. No decoder
from that record can recover both inputs.

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/ConditionalRecovery.agda
```

## Ideal qubit teleportation

[Teleportation.agda](agda/Teleportation.agda) expands Bell preparation,
CNOT, and Alice's Hadamard in the computational basis. Her two bits select
Bob's correction: `00 → I`, `01 → X`, `10 → Z`, `11 → ZX` (rightmost
operator acts first). Each branch has probability 1/4 for a normalized
input under the stated squared-norm laws.

The corrected density map is the identity. Discarding the record before
correction leaves Bob with I/2 for every unit-trace qubit input. The exact
|+⟩ and |−⟩ witness rules out universal recovery without the bits. This is
a receiver-marginal no-signaling proof for this protocol.

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/Teleportation.agda
```

## Spectral-state separation

[PhotonResonance.agda](agda/PhotonResonance.agda) proves that 2×2 states
with equal diagonals agree on every diagonal observable, including all
energy moments in a two-mode frequency basis. The exact |+⟩ and |−⟩ states
have the same spectral record, but a superposition-basis measurement gives
opposite deterministic outcomes. No decoder of the spectral record can
recover both states.

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/PhotonResonance.agda
```

## Spectral reconstruction

[SpectralReconstruction.agda](agda/SpectralReconstruction.agda) reconstructs
any trace-one Hermitian 2×2 matrix from its three Pauli expectations under
the stated scalar laws. Every pair of Pauli axes fails on an exact
counterexample. In particular, |+i⟩ and |−i⟩ agree on X and Z but have opposite
Y expectations. If the diagonal is already known, it determines Z, so only
X and Y need to be added.

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/SpectralReconstruction.agda
```

Checked with Agda 2.9.0. This gives CWP and GQC a common mathematical
test case, not a geometry-to-channel coupling. Coordinate covariance,
biological claims, objective collapse are out of scope.
