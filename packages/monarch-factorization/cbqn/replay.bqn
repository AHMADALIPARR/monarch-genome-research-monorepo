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
f←•Import "factorization.bqn"
Fmt←{𝕩<0 ? "-"∾•Fmt -𝕩 ; •Fmt 𝕩}
Emit←{(•Out∘Fmt)¨⥊𝕩}
{
  "startup"≡⊑𝕩 ? •Out "ready";
  "family"≡⊑𝕩 ? Emit f.Family •ParseFloat¨1↓𝕩;
  "alpha"≡⊑𝕩 ? Emit f.Alpha •ParseFloat¨1↓𝕩;
  "all"≡⊑𝕩 ?
      {d←𝕩 ⋄ Emit¨ f.Family¨{𝕩‿d}¨(-d)+↕1+2×d}¨1+↕16
      {d←𝕩 ⋄ Emit¨ f.Alpha¨{𝕩‿d}¨↕d+1}¨1+↕16
  Emit f.Control @;
  "invalid mode" ! 0
} •args
