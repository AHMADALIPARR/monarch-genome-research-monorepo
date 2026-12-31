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
module Historical.Numeral.Sumerian where

open import Historical.Numeral.Grammar
open import Historical.Numeral.LexicalLabel

-- This records exactly the four labels supplied by the base-60 specification.
-- No empty word or fabricated numeral represents an unknown form.
sumerianUnits : Fin 59 → Maybe LexicalLabel
sumerianUnits fzero = just (transliterated "aš")
sumerianUnits (fsuc fzero) = just (transliterated "min")
sumerianUnits (fsuc (fsuc fzero)) = just (transliterated "eš")
sumerianUnits _ = nothing

sumerianSexagesimalGrammar : Grammar LexicalLabel sumerian sixty proto
sumerianSexagesimalGrammar = record
  { AllowsAdd = allowArithmetic
  ; AllowsMultiply = allowArithmetic
  ; AllowsSubtract = allowArithmetic
  ; BaseName = just (transliterated "geš")
  ; UnitNames = sumerianUnits
  ; ExtraAtom = noForm
  ; TeenPattern = λ _ → nothing
  ; TensPattern = λ _ → nothing
  ; ExtraAdd = noCompound
  ; ExtraMultiply = noCompound
  ; ExtraSubtract = noCompound
  ; ExtraPower = noCompound
  }

Sumerian : ℕ → Set
Sumerian = Numeral sumerian sixty proto sumerianSexagesimalGrammar

sumerianOne : Sumerian 1
sumerianOne = atom (transliterated "aš") 1 refl
sumerianTwo : Sumerian 2
sumerianTwo = atom (transliterated "min") 2 refl
sumerianThree : Sumerian 3
sumerianThree = atom (transliterated "eš") 3 refl
sumerianSixty : Sumerian 60
sumerianSixty = atom (transliterated "geš") 60 refl
