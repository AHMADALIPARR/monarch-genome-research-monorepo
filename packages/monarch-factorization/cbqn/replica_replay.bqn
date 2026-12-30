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
r←•Import "replica.bqn"
Fmt←{𝕩<0 ? "-"∾•Fmt -𝕩 ; •Fmt 𝕩}
Emit←{(•Out∘Fmt)¨⥊𝕩}
{
  "startup"≡⊑𝕩 ? •Out "ready";
  "ensemble"≡⊑𝕩 ? Emit r.Ensemble •ParseFloat¨1↓𝕩;
  "order"≡⊑𝕩 ? Emit r.Orders •ParseFloat 1⊑𝕩;
  "all"≡⊑𝕩 ?
  {d←𝕩 ⋄ {p←𝕩 ⋄ {Emit r.Ensemble d‿p‿𝕩}¨↕1+d-p}¨↕d+1}¨1+↕8
  Emit¨r.Orders¨1+↕6;
  "invalid mode" ! 0
} •args
