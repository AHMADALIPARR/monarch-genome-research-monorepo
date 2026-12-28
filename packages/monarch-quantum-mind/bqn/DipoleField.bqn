# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Sovereign Leviathan node; see repository LICENSES covenant.
# Finite scalar three-site field; no claim of physical water coherence.
field ← 1‿4‿2
adj ← ⟨0‿1‿1,1‿0‿1,1‿1‿0⟩
Lap ← {a←𝕨 ⋄ x←𝕩 ⋄ {i←𝕩 ⋄ +´((i⊑x)-x)×(i⊑a)}¨↕≠x}
flux ← adj Lap field
! (0=+´flux)
diff ← ¯3‿¯1‿2
! ((+´field×flux)=+´diff×diff)
! ((adj Lap 2‿2‿2)≡0‿0‿0)
•Out "PASS CollectiveField"
