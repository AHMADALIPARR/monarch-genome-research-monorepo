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
c ← •Import "clean.bqn"
Fmt ← {𝕩<0 ? "-"∾•Fmt -𝕩 ; •Fmt 𝕩}
{
  "startup"≡⊑𝕩 ? •Out "ready";
  file‿reps ← 𝕩
  reps ↩ •ParseFloat reps
  ! (reps=⌊reps)∧(1≤reps)∧reps≤1000
  data ← •ParseFloat¨ •FLines file
  n‿steps ← 2↑data
  ! (n=⌊n)∧(4≤n)∧(n≤64)∧0=2|n
  ! (steps=⌊steps)∧(0≤steps)∧steps≤256
  pixels ← 2↓data
  ! (n×n)=≠pixels
  ! ∧´(pixels=⌊pixels)∧(0≤pixels)∧pixels≤128
  truth ← n‿n⥊pixels
  checker ← n‿n⥊(1-2×2| (↕n×n)+(⌊(↕n×n)÷n)) # for even dimensions
  ! ∧´0=⥊c.Beam checker
  Loop ← { 𝕩 ⋄ steps c.Run truth }
  m‿r‿t ← Loop⍟reps @
  (•Out∘Fmt)¨ (⥊c.Beam truth)∾(⥊m)∾(⥊r)∾t
} •args
