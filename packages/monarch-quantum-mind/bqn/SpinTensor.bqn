# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Sovereign Leviathan node; see repository LICENSES covenant.
# Computational basis for six abstract two-level spins.
weights ← 2⋆↕6
Bits ← {2|⌊𝕩÷weights}
Flip ← {1-𝕩}
Index ← {+´weights×𝕩}
states ← Bits¨↕64
! (64=≠states)
! ((Index¨states)≡↕64)
! ((Flip¨ (Flip¨states))≡states)
Corr ← {1-2×𝕨≠𝕩}
! ((0 Corr 0)=1)
! ((0 Corr 1)=¯1)
! ((1 Corr 0)=(0 Corr 1))
•Out "PASS SpinTensor"
