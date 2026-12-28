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

# Native Uiua, independent of Ruby and CBQN. Exact finite fixtures.
~ "Kernels.ua" ~ Cnot ConcurrenceTwo FibWord Joint
Word ← FibWord 10
# Run checks in a called function, not only in a test block.
Check ← (
  ⍤"Fibonacci length" =144 ⧻ Word
  ⍤"Fibonacci A count" =89 /+ =@A Word
  ⍤"Fibonacci B count" =55 /+ =@B Word
  ⍤"Fibonacci prefix" ≍"ABAABABAABAAB" ↙13 Word
  ⍤"product concurrence" ≍[0 16] ConcurrenceTwo [1 1 1 1]
  ⍤"Bell concurrence" ≍[4 4] ConcurrenceTwo [1 0 0 1]
  ⍤"CNOT positive control" ≍[1 0 0 1] Cnot [1 0 1 0]
  ⍤"product joint" ≍[1 1 1 1 4] Joint [1 1 1 1]
  ⍤"Bell joint" ≍[1 0 0 1 2] Joint [1 0 0 1]
)
Check
&p Word
