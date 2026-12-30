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
f←•Import "factorization.bqn"
Eye ← {=⌜˜↕𝕩}
# Enumerate all index words explicitly, then contract each cyclic diagonal.
# Only small bounded fixtures are executed; no floating-point tolerance.
Cycle ⇐ {
  n←𝕨 ⋄ a←𝕩 ⋄ k←≠a
  ! (n=⌊n)∧(1≤n)∧(n≤6)∧(1≤k)∧k≤4
  ! (≢a)≡k‿k
  ! ∧´(4≥|⥊a)∧(⥊a)=⌊⥊a
  words←{k|⌊𝕩÷k⋆⌽↕n}¨↕k⋆n
  Weight←{
    x←𝕩 ⋄ y←1⌽x
    ×´{𝕩⊑a}¨<˘⍉>x‿y
  }
  +´Weight¨words
}
PowerTrace ⇐ {
  n←𝕨 ⋄ a←𝕩
  Step←{a f.MM 𝕩}
  f.Trace Step⍟n Eye ≠a
}
Checked ⇐ {
  v←𝕨 Cycle 𝕩
  ! v=𝕨 PowerTrace 𝕩
  v
}
# Three density matrices on a common denominator 2.
a0←4‿4⥊2∾15⥊0
a1←4‿4⥊(15⥊0)∾2
bell←4‿4⥊1‿0‿0‿1‿0‿0‿0‿0‿0‿0‿0‿0‿1‿0‿0‿1
mix←4‿4⥊1‿0‿0‿0‿0‿0‿0‿0‿0‿0‿0‿0‿0‿0‿0‿1
Ensemble ⇐ {
  d‿p‿q←𝕩 ⋄ r←d-p+q
  ! (d=⌊d)∧(1≤d)∧(d≤32)
  ! ∧´(0≤p‿q‿r)∧(p‿q‿r)=⌊p‿q‿r
  states←⟨a0,a1,bell⟩ ⋄ weights←p‿q‿r
  sum←+´weights×states
  shared←+´weights×{𝕩 f.SwapTrace 𝕩}¨states
  independent←sum f.SwapTrace sum
  gap←(d×shared)-independent
  Dist←{+´⥊(𝕨-𝕩)⋆2}
  pair←+´⥊(weights×⌜weights)×Dist⌜˜states
  ! pair=2×gap ⋄ ! gap≥0
  d‿p‿q‿r‿shared‿independent‿gap‿pair
}
Orders ⇐ {
  n←𝕩
  b←n Checked bell
  m←n Checked mix
  p0←n Checked a0 ⋄ p1←n Checked a1
  ! b=2⋆n ⋄ ! m=2 ⋄ ! p0=b ⋄ ! p1=b
  # Shared label at p=1/2. Numerator p0+p1; denominator 2*(2^n).
  # Independent mixture has numerator m and denominator 2^n.
  test1←n Checked 2‿2⥊1‿2‿¯1‿3
  test2←n Checked 2‿2⥊¯2‿0‿3‿1
  n‿(2⋆n)‿b‿m‿(p0+p1)‿test1‿test2
}
