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
r ← •Import "Rupture.bqn"
seed ← 5‿5⥊(↕25)∊5‿16
ab ← r.Step90Y r.Step30X seed
ba ← r.Step30X r.Step90Y seed
Emit ← { (•Out∘•Fmt)¨⥊𝕩 }
Emit¨ ⟨r.Step30X seed, r.Step30Y seed, r.Step90X seed, r.Step90Y seed,
        ab⟩ ∾ (seed r.Rupture ab) ∾ ⟨
        ba⟩ ∾ seed r.Rupture ba
