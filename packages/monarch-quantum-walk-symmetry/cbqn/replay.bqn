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
w←•Import "walk.bqn"
Fmt←{𝕩<0 ? "-"∾•Fmt -𝕩 ; •Fmt 𝕩}
Emit←{(•Out∘Fmt)¨⥊𝕩}
{
  "startup"≡⊑𝕩 ? •Out "ready";
  "orbit"≡⊑𝕩 ? Emit w.Orbit •ParseFloat 1⊑𝕩;
  "graph"≡⊑𝕩 ? Emit≠¨w.Graph •ParseFloat 1⊑𝕩;
  "all"≡⊑𝕩 ?
  Emit¨ w.Orbit¨2‿4‿6‿8‿10‿12
  {
    a‿j‿vp‿vm‿kp‿km←w.Graph 𝕩
    Emit 𝕩‿(≠a)‿(≠kp)‿(+´⥊a)‿(+´⥊kp)‿(+´⥊km)
    Emit a ⋄ Emit j ⋄ Emit kp ⋄ Emit km
  }¨4‿6‿8
  Emit¨ w.Cayley4 @;
  "invalid mode" ! 0
} •args
