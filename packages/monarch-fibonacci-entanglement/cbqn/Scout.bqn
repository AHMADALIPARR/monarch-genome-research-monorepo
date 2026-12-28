# =======================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
#
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
#
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
#
# Ignorantia juris non excusat.
# ========================================================================

# For real amplitude numerators. The common amplitude scale cancels.
# Each exact intermediate is at most 16×4095^4 < 2^53.
State ← {
  "expected four amplitude numerators" ! (⟨4⟩)≡≢𝕩
  "amplitudes must be numeric" ! ∧´1=•Type¨𝕩
  "amplitudes outside exact integer envelope" ! ∧´(|𝕩)≤4095
  "amplitudes must be integers" ! ∧´𝕩=⌊𝕩
  "the all-zero vector is not a state" ! ∨´𝕩≠0
  𝕩
}

Cnot ⇐ { 0‿1‿3‿2⊏State 𝕩 }

Concurrence2 ⇐ {
  x ← State 𝕩
  a‿b‿c‿d ← x
  det ← (a×d)-b×c
  norm ← +´x×x
  (4×det×det)‿(norm×norm)
}

# [numerator for q0=1, numerator for q1=1, common denominator].
MarginalRecord ⇐ {
  x ← State 𝕩
  a‿b‿c‿d ← x×x
  (c+d)‿(b+d)‿(+´a‿b‿c‿d)
}

# Given fixed ordered strengths J_A, J_B, assign one strength per bond.
Couplings ⇐ {
  a‿b ← 𝕨
  "expected a Fibonacci word represented as an A/B string" ! 1=≠≢𝕩
  isA ← 𝕩='A'
  isB ← 𝕩='B'
  "word contains a symbol other than A or B" ! ∧´isA∨isB
  (a×isA)+b×isB
}
