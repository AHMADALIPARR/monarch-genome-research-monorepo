# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Sovereign Leviathan node; see repository LICENSES covenant.
# Seven-site open triangular cell; abstract architecture/context record.
points ← ⟨¯1‿0,¯1‿1,0‿¯1,0‿0,0‿1,1‿¯1,1‿0⟩
Adj ← {q‿r←𝕨-𝕩 ⋄ 1=⌈´|q‿r‿(q+r)}
rows ← {p←𝕩 ⋄ {p Adj 𝕩}¨points}¨points
! (24=+´+´¨rows)
! (6=+´3⊑rows)
quiet ← 1‿2‿3‿0
noisy ← 1‿2‿3‿1
! ((3↑quiet)≡3↑noisy)
! (¬ (quiet≡noisy))
•Out "PASS SubstrateInterface"
