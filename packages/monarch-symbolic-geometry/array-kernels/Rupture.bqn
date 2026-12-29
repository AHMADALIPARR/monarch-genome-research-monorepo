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
# Argument: nonempty Boolean matrix, axes (row, column).
rows ← •Import "Rows.bqn"
Step30X ⇐ {>rows.Step30¨<˘𝕩}
Step90X ⇐ {>rows.Step90¨<˘𝕩}
Step30Y ⇐ {⍉Step30X⍉𝕩}
Step90Y ⇐ {⍉Step90X⍉𝕩}
# Dyadic before/after masks, each with the original shape.
Changed ⇐ {2|𝕨+𝕩}
Entry ⇐ {(1-𝕨)×𝕩}
Exit ⇐ {𝕨×1-𝕩}
Rupture ⇐ {⟨𝕨 Changed 𝕩, 𝕨 Entry 𝕩, 𝕨 Exit 𝕩⟩}
