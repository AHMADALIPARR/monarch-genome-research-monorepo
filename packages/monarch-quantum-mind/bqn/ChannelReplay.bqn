# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Sovereign Leviathan node; see repository LICENSES covenant.
# All density numerators have common denominator 2.
initial ← 1‿1‿1‿1
Dephase ← {𝕩×1‿0‿0‿1}
Diag ← {(0⊑𝕩)‿(3⊑𝕩)}
mixed ← Dephase initial
! ((Diag initial)≡Diag mixed)
! ((Dephase mixed)≡mixed)
! (¬ (initial≡mixed))
•Out "PASS GeometryChannel"
contextQuiet ← 1‿2‿3‿0
contextNoisy ← 1‿2‿3‿1
recordQuiet ← (3↑contextQuiet)∾Diag initial
recordNoisy ← (3↑contextNoisy)∾Diag mixed
! (recordQuiet≡recordNoisy)
! ((1⊑initial)=1)
! ((1⊑mixed)=0)
•Out "PASS CoherenceIdentifiability"
Read ← {𝕩 ⋄ recordQuiet}
labels ← ↕3
! ((Read 0)≡Read 1)
! ((Read 1)≡Read 2)
Tag ← {𝕩∾Read 𝕩}
! ((⊑¨ (Tag¨labels))≡labels)
•Out "PASS SubstrateEquivalence"
