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

s ← •Import "Scout.bqn"
oracle ← ⊑•args
w ← s.FibWord 10
! (w≡oracle)
! 144=≠w
! 89=+´w='A'
! 55=+´w='B'
! "ABAABABAABAAB"≡13↑w
j ← 2‿5 s.Couplings w
! 453=+´j
! 2‿5‿2‿2‿5≡5↑j

product ← 1‿1‿1‿1
bell ← 1‿0‿0‿1
! 0‿16≡s.Concurrence2 product
! 4‿4≡s.Concurrence2 bell
! bell≡s.Cnot 1‿0‿1‿0
! product≡s.Cnot product
! 2‿2‿4≡s.MarginalRecord product
! 1‿1‿2≡s.MarginalRecord bell
! (s.MarginalRecord product)≡2×s.MarginalRecord bell
! 4499203191210000‿4499203191210000≡s.Concurrence2 4095‿4095‿4095‿¯4095

Probe ← {
  x ← 𝕩
  n‿d ← s.Concurrence2 x
  p‿q‿norm ← s.MarginalRecord x
  ! d=norm×norm
  ! (0≤n)∧n≤d
  ! ∧´(0≤p‿q)∧p‿q≤norm
  ! x≡s.Cnot s.Cnot x
  ! (s.Concurrence2 x)≡s.Concurrence2 -x
  1
}
# Omit the central all-zero row in the lexicographic grid.
grid ← (>⥊↕7‿7‿7‿7)-3
cases ← (1200↑grid)∾1201↓grid
! 2400=+´Probe˘cases
•Out "PASS CBQN scouts: 144 bond weights; 2400 exact states and boundary controls"

! "A"≡s.FibWord 0
! "AB"≡s.FibWord 1
! "ABA"≡s.FibWord 2
! "ABAAB"≡s.FibWord 3
! 17711=≠s.FibWord 20
! 1‿1‿1‿1‿4≡s.JointRecord product
! 1‿0‿0‿1‿2≡s.JointRecord bell
! 0‿4≡s.CorrelationZZ product
! 2‿2≡s.CorrelationZZ bell
! ¯6‿16‿¯10≡2‿5 s.ChainFlux 1‿4‿2
x ← ↕1+≠j
lx ← j s.ChainFlux x
! 0=+´lx
! (+´j)=+´x×lx
! (0×x)≡j s.ChainFlux 7+0×x
•Out "PASS native Fibonacci word, joint correlation and weighted-chain flux"
