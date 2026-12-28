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

s ← •Import "Scout.bqn"
WordScore ← { w ← s.FibWord 𝕩 ⋄ (≠w)+3×+´w='B' }
Input ← { ¯1‿¯1‿¯1‿1+4|⌊𝕩÷1‿4‿16‿64 }
StateScore ← {
  x ← s.Cnot Input 𝕩
  (+´s.Concurrence2 x)+ +´1‿2‿3‿4‿5×s.JointRecord x
}
Run ← {
  𝕩≡"words" ? +´WordScore¨5+6|↕12000 ;
  "expected words or states" ! 𝕩≡"states"
  +´StateScore¨↕65536
}
•Out •Fmt Run ⊑•args
