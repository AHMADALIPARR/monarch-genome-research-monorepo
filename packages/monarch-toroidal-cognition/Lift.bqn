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

# Wrap increments measured in turns into the half-open interval [-1/2, 1/2).
Wrap ← {𝕩-⌊𝕩+0.5}
! (0.25‿¯0.25‿¯0.5‿¯0.5 ≡ Wrap ¯0.75‿0.75‿0.5‿¯0.5)
•Show¨ Wrap •ParseFloat¨ •FLines ⊑•args
