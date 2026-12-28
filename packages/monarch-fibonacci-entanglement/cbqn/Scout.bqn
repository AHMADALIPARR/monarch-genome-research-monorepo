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

# Native Fibonacci substitution via the equivalent two-word recurrence.
# Starting pair (A,B); (u,v) -> (u concatenated with v,u).
FibWord ⇐ {
  "expected generation 0..20" ! (0=≠≢𝕩)∧(1=•Type 𝕩)
  "expected generation 0..20" ! (𝕩=⌊𝕩)∧(0≤𝕩)∧𝕩≤20
  Step ← {u‿v←𝕩 ⋄ ⟨u∾v,u⟩}
  ⊑ (Step⍟𝕩) ⟨"A","B"⟩
}

# Joint Born numerator, in computational basis order, plus denominator.
JointRecord ⇐ {
  x ← State 𝕩
  p ← x×x
  p∾+´p
}

# Z tensor Z expectation numerator and denominator.
CorrelationZZ ⇐ {
  p ← (State 𝕩)⋆2
  (+´p×1‿¯1‿¯1‿1)‿(+´p)
}

# Open chain: one integer weight per bond, N+1 site amplitudes.
# Bounded inputs keep all products, sums, and energies exact in binary64.
ChainFlux ⇐ {
  j ← 𝕨
  x ← 𝕩
  "expected nonempty bond vector and N+1 site vector" ! (1=≠≢j)∧(1=≠≢x)∧(1≤≠j)∧(1+≠j)=≠x
  "chain length exceeds envelope" ! (≠j)≤20000
  "expected integer bond weights 0..4095" ! (∧´1=•Type¨j)∧(∧´j=⌊j)∧(∧´0≤j)∧∧´j≤4095
  "expected integer sites within envelope" ! (∧´1=•Type¨x)∧(∧´x=⌊x)∧∧´(|x)≤4095
  d ← (¯1↓x)-1↓x
  flux ← j×d
  (flux∾0)-0∾flux
}
