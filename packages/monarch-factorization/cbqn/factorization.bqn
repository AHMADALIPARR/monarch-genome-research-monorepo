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
# Integer numerators; all native cases are bounded and exactly representable.
Dot ← {+´𝕨×𝕩}
MM ⇐ {(<˘𝕨) Dot⌜ <˘⍉𝕩}
Eye ← {=⌜˜↕𝕩}
Trace ⇐ {+´⥊𝕩×Eye ≠𝕩}
Tensor ⇐ {
  a←𝕨 ⋄ b←𝕩
  n←≠a ⋄ k←≠b
  coords←{⟨⌊𝕩÷k,k|𝕩⟩}¨↕n×k
  {i‿j←𝕨 ⋄ l‿m←𝕩 ⋄ (i‿l⊑a)×j‿m⊑b}⌜˜coords
}
SwapTrace ⇐ {
  n←≠𝕩
  ! n=≠𝕨
  perm←(n×n|↕n×n)+⌊(↕n×n)÷n
  t←𝕨 Tensor 𝕩
  Trace ⍉perm⊏⍉t
}
Family ⇐ {
  m‿d←𝕩
  ! (m=⌊m)∧(d=⌊d)∧(1≤d)∧(d≤128)∧(|m)≤d
  r←4‿4⥊d‿0‿0‿m‿0‿0‿0‿0‿0‿0‿0‿0‿m‿0‿0‿d
  zi←4‿4⥊1‿0‿0‿0‿0‿1‿0‿0‿0‿0‿¯1‿0‿0‿0‿0‿¯1
  iz←4‿4⥊1‿0‿0‿0‿0‿¯1‿0‿0‿0‿0‿1‿0‿0‿0‿0‿¯1
  zz←4‿4⥊1‿0‿0‿0‿0‿¯1‿0‿0‿0‿0‿¯1‿0‿0‿0‿0‿1
  xx←⌽Eye 4
  MargA←{i‿j←𝕩 ⋄ +´{((𝕩+2×i)‿(𝕩+2×j))⊑r}¨↕2}
  MargB←{i‿j←𝕩 ⋄ +´{((i+2×𝕩)‿(j+2×𝕩))⊑r}¨↕2}
  coords←{⟨⌊𝕩÷2,2|𝕩⟩}¨↕4
  a←MargA¨coords ⋄ b←MargB¨coords
  pt←{i‿j←𝕨 ⋄ k‿l←𝕩 ⋄ (((2×i)+l)‿((2×k)+j))⊑r}⌜˜coords
  vec←0‿1‿¯1‿0
  ptq←vec Dot {vec Dot 𝕩}¨<˘pt
  ! ptq=¯2×m
  vplus←0‿1‿1‿0
  ptqplus←vplus Dot {vplus Dot 𝕩}¨<˘pt
  ! ptqplus=2×m
  values←{Trace r MM 𝕩}¨⟨zi,iz,zz,xx⟩
  pu←Trace r MM r
  sw←r SwapTrace r
  ! a≡d‿0‿0‿d ⋄ ! b≡a
  ! values≡0‿0‿(2×d)‿(2×m)
  ! (2×(d×d)+m×m)=pu
  ! sw=pu
  m‿d‿(Trace r)∾a∾b∾values∾pu‿sw‿ptq‿ptqplus
}
Alpha ⇐ {
  p‿d←𝕩
  ! (p=⌊p)∧(d=⌊d)∧(1≤d)∧(d≤128)∧(0≤p)∧p≤d
  q←d-p
  ma←(2×p)+6×q ⋄ mb←(3×p)+9×q
  product←(6×p)+54×q
  residual←(d×product)-ma×mb
  ! residual=24×p×q
  x←4‿4⥊1∾15⥊0 ⋄ y←4‿4⥊(15⥊0)∾1
  r←(p×x)+q×y
  shared←(p×x SwapTrace x)+q×y SwapTrace y
  independent←r SwapTrace r
  gap←(d×shared)-independent
  ! shared=d ⋄ ! independent=(p×p)+q×q ⋄ ! gap=2×p×q
  xp←4‿4⥊1‿0‿0‿1‿0‿0‿0‿0‿0‿0‿0‿0‿1‿0‿0‿1
  xm←4‿4⥊1‿0‿0‿¯1‿0‿0‿0‿0‿0‿0‿0‿0‿¯1‿0‿0‿1
  rm←(p×xp)+q×xm
  sp←(p×xp SwapTrace xp)+q×xm SwapTrace xm
  ip←rm SwapTrace rm
  gp←(d×sp)-ip
  ! sp=4×d ⋄ ! gp=8×p×q
  p‿d‿ma‿mb‿product‿residual‿shared‿independent‿gap‿sp‿ip‿gp
}
Control ⇐ {
  𝕩
  a←2‿2⥊1‿2‿3‿4 ⋄ b←3‿3⥊1‿2‿3‿4‿5‿6‿7‿8‿9
  ! (Trace a Tensor b)=(Trace a)×Trace b
  v←1‿0‿1‿0 ⋄ rho←×⌜˜v ⋄ perm←0‿1‿3‿2
  bell←⍉perm⊏⍉perm⊏rho
  ! bell≡4‿4⥊1‿0‿0‿1‿0‿0‿0‿0‿0‿0‿0‿0‿1‿0‿0‿1
  (Trace a)‿(Trace b)‿(Trace a Tensor b)∾⥊bell
}
