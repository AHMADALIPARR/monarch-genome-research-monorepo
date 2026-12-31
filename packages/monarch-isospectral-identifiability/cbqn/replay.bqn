# ========================================================================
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

# Matrices are row-major flattened 2×2 arrays. A and B encode 2H.
i ← 1‿0‿0‿1
a ← 0‿0‿0‿2
b ← 1‿1‿1‿1
p ← 1‿0‿0‿0
s ← 1‿1‿¯1‿1
t ← 1‿¯1‿1‿1

Mul ← {
  first ← (0‿0‿2‿2⊏𝕨) × 0‿1‿0‿1⊏𝕩
  first + (1‿1‿3‿3⊏𝕨) × 2‿3‿2‿3⊏𝕩
}
Tr ← {+´ 0‿3⊏𝕩}
Det ← {((0⊑𝕩)×3⊑𝕩) - (1⊑𝕩)×2⊑𝕩}
Power ← {𝕨=0 ? i ; 𝕩 Mul (𝕨-1) 𝕊 𝕩}
Fmt ← {𝕩<0 ? "-"∾•Fmt -𝕩 ; •Fmt 𝕩}
Emit ← { (•Out∘Fmt)¨𝕩 }

! ((a Mul a)≡2×a)
! ((b Mul b)≡2×b)
! ((s Mul t)≡2×i)
! ((t Mul s)≡2×i)
! (((s Mul a) Mul t)≡2×b)
! (0‿0‿2‿2‿0‿1≡ (Det a)‿(Det b)‿(Tr a)‿(Tr b)‿(Tr a Mul p)‿(Tr b Mul p))
Emit (Det a)‿(Det b)‿(Tr a)‿(Tr b)‿(Tr a Mul p)‿(Tr b Mul p)
{
  x ← Tr 𝕩 Power a
  y ← Tr 𝕩 Power b
  expected ← {𝕩=0 ? 2 ; 2⋆𝕩} 𝕩
  ! (x=y)∧x=expected
  Emit 𝕩‿x‿y
}¨↕21
{
  w0 ← 𝕩
  {
    d ← 𝕩-w0
    m ← (2×w0×i)+d×a
    n ← (2×w0×i)+d×b
    x ← Tr m
    y ← Tr n
    ! (x=y)∧x=2×w0+𝕩
    ! 0‿d ≡ (1⊑m)‿(1⊑n)
    Emit w0‿𝕩‿x‿y‿(1⊑m)‿(1⊑n)
  }¨¯16+↕33
}¨¯16+↕33
