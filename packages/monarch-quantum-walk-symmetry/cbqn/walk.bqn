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
# Boolean words, most significant bit first. Bounded native fixtures.
Words ⇐ {n←𝕩 ⋄ {2|⌊𝕩÷2⋆⌽↕n}¨↕2⋆n}
Parity ⇐ {2|+´𝕩}
Walk ⇐ {2|𝕩+Parity 𝕩}
Dif ⇐ {(≠𝕩)⥊Parity 𝕩}
Orient ⇐ {s←⊑𝕩 ⋄ ⟨s,2|𝕩+s⟩}
Restore ⇐ {s‿w←𝕩 ⋄ 2|w+s}
Half ⇐ {s‿w←𝕩 ⋄ ⟨1-s,w⟩}
Orbit ⇐ {
  n←𝕩
  ! (n=⌊n)∧(2≤n)∧(n≤12)∧0=2|n
  words←Words n
  p←Parity¨words
  out←Walk¨words
  ! words≡Walk¨out
  ! p≡Parity¨out
  ! ∧´(1-p)=words≡¨out
  ! ∧´{(n⥊0)≡Dif Dif 𝕩}¨words
  ! words≡Restore¨Orient¨words
  odd←p/words
  ! (Orient¨Walk¨odd)≡Half¨Orient¨odd
  fixed←+´1-p
  pairs←+´{0=⊑𝕩}¨odd
  ! fixed=2⋆n-1
  ! pairs=2⋆n-2
  n‿(≠words)‿fixed‿pairs‿(fixed+pairs)‿pairs
}
Dot ← {+´𝕨×𝕩}
MM ⇐ {(<˘𝕨) Dot⌜ <˘⍉𝕩}
Eye ⇐ {=⌜˜↕𝕩}
Graph ⇐ {
  n←𝕩
  ! (n=⌊n)∧(4≤n)∧(n≤8)∧0=2|n
  words←Words n
  reps←((0=⊑¨words)∧(n÷2)=+´¨words)/words
  d←≠reps
  verts←reps∾({1-𝕩}¨reps)
  Hamming←{+´𝕨≠𝕩}
  a←2=Hamming⌜˜verts
  small←Eye d
  j←d⌽Eye 2×d
  vp←small∾small
  vm←small∾-small
  kp←d↑a MM vp
  km←d↑a MM vm
  ! a≡⍉a
  ! (Eye 2×d)≡j MM j
  ! (a MM j)≡j MM a
  ! (a MM vp)≡vp MM kp
  ! (a MM vm)≡vm MM km
  ! (2×small)≡(⍉vp) MM vp
  ! (2×small)≡(⍉vm) MM vm
  ! (d‿d⥊0)≡(⍉vp) MM vm
  ! ∧´((n÷2)⋆2)=+˝⍉a
  # Exact K^4 comparison: dynamics remain in each subspace.
  pow←a MM a MM a MM a
  ! (pow MM vp)≡vp MM kp MM kp MM kp MM kp
  ! (pow MM vm)≡vm MM km MM km MM km MM km
  ⟨a,j,vp,vm,kp,km⟩
}
Cayley4 ⇐ {
  𝕩
  a‿j‿vp‿vm‿kp‿km←Graph 4
  id←Eye 6
  ones←6‿6⥊1
  r←(17×id)-(68×j)+4×ones
  s←(34×(id+j))-18×ones
  ! (85×id)≡r-a MM s
  ! (¯85×a)≡s+a MM r
  ! (85×85×id)≡((⍉r) MM r)+(⍉s) MM s
  ! ((⍉r) MM s)≡(⍉s) MM r
  ! (j MM r)≡r MM j
  ! (j MM s)≡s MM j
  ! (85×vm)≡r MM vm
  ! (0×vm)≡s MM vm
  ⟨r,s⟩
}
