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
# Exact integer cross-stencil on a periodic square image. It represents
# four times a peak-normalized dirty beam, not an EHT sampling mask.
Beam ⇐ { (4×𝕩)+(1⌽𝕩)+(¯1⌽𝕩)+(⍉1⌽⍉𝕩)+⍉¯1⌽⍉𝕩 }
Run ⇐ { # steps 𝕊 truth -> model, residual, trace
  n ← ⊑≢𝕩
  dirty ← Beam 𝕩
  Step ← {
    m‿r‿t ← 𝕩
    flat ← ⥊r
    i ← ⊑(|flat)⊐⌈´|flat
    v ← i⊑flat
    a ← (×v)×⌊(|v)÷8
    d ← a×n‿n⥊i=↕n×n
    mm ← m+d
    rr ← r-Beam d
    ! dirty≡(Beam mm)+rr
    ! ∧´(2⋆40)≥|⥊mm
    ! ∧´(2⋆40)≥|⥊rr
    ⟨mm,rr,t∾i‿a⟩
  }
  Step⍟𝕨 ⟨0×𝕩,dirty,⟨⟩⟩
}
