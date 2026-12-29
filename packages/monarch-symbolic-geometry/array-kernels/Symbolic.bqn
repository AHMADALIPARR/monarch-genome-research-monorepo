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
# Radius-one automata on a periodic binary row.
Step30 ← {2| (¯1⌽𝕩) + 𝕩∨1⌽𝕩}
Step90 ← {2| (1⌽𝕩) + ¯1⌽𝕩}
# Exact numerator (coactive times), denominator = aligned sample count.
Coactivity ← {(+´𝕨×𝕩)‿(≠𝕩)}
Score ← {
  out ← 𝕩
  +´(1+↕≠out)×out
}
Emit ← { (•Out∘•Fmt)¨𝕩 }
Emit {
  𝕩≡"startup" ? ⟨0⟩ ;
  𝕩≡"fixture" ?
  x ← 0‿1‿0‿0‿1‿1‿0‿0‿0
  ∾ (Step30 x)‿(Step90 x)‿(x Coactivity Step30 x) ;
  "expected fixture, startup or bench" ! 𝕩≡"bench"
  i ← ↕4093
  x ← 3>11|i
  (Score Step30⍟2048 x)‿(Score Step90⍟2048 x)‿(⊑x Coactivity 1⌽x)
} ⊑•args
