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
StepThirty ← ◿2 + ⊃(↻¯1)(>0 + ⊃∘(↻1))
StepNinety ← ◿2 + ⊃(↻1)(↻¯1)
CoactiveCount ← /+ ×
Score ← /+ × +1 ⇡⧻ .
Seed ← <3 ◿11 ⇡4093
Bench ← [⊃(Score ⍥StepThirty 2048)(⊃(Score ⍥StepNinety 2048)(CoactiveCount ⊃∘(↻1))) Seed]
FixtureRow ← [0 1 0 0 1 1 0 0 0]
