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

# (u, v) -> (u concatenated with v, u), starting from (A, B).
FibStep ← ⊃⊂∘
FibWord ← ⊙◌⍥FibStep ⊙("A" "B")
Cnot ← ⊏[0 1 3 2]
Det ← /- ≡(/×) ↯2_2 ⊏[0 3 1 2]
ConcurrenceTwo ← [⊃(×4 ⁿ2 Det)(ⁿ2 /+ ⁿ2)]
Joint ← ⊂⟜(/+) ⁿ2
