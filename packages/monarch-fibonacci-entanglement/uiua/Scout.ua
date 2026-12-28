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
# The fork computes (join u v, u); the second word is discarded at the end.
FibStep ← ⊃⊂∘
Word ← ◌:⍥FibStep 10 "A" "B"
Cnot ← ⊏[0 1 3 2]
Det ← /- ≡(/×) ↯2_2 ⊏[0 3 1 2]
ConcurrenceTwo ← [⊃(×4 ⁿ2 Det)(ⁿ2 /+ ⁿ2)]
Joint ← ⊂⊃∘(/+) ⁿ2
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
