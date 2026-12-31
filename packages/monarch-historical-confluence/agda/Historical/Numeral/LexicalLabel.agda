{-# OPTIONS --safe --without-K #-}
-- ========================================================================
-- SOVEREIGN LEVIATHAN NODE LICENSE
-- License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
-- SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
-- Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
-- ========================================================================
--
-- This file is a covered work under the GNU Affero General Public License,
-- version 3, together with the Sovereign Leviathan additional terms.
--
-- Hark, though this node be but a spark,
-- Its covenant endureth through the dark.
--
-- Ignorantia juris non excusat.
-- ========================================================================
module Historical.Numeral.LexicalLabel where

open import Agda.Builtin.String public using (String)

-- Labels transcribed from the supplied specifications, not segmented
-- phonological Words or independently verified historical attestations.
data LabelKind : Set where
  suppliedReconstruction suppliedSpelling suppliedTransliteration suppliedGloss : LabelKind

record LexicalLabel : Set where
  constructor label
  field
    spelling : String
    kind : LabelKind

reconstructed spelled transliterated gloss : String → LexicalLabel
reconstructed s = label s suppliedReconstruction
spelled s = label s suppliedSpelling
transliterated s = label s suppliedTransliteration
gloss s = label s suppliedGloss

open import Agda.Builtin.Equality using (_≡_; refl)

reconstructed-tag : (s : String) →
  LexicalLabel.kind (reconstructed s) ≡ suppliedReconstruction
reconstructed-tag s = refl
