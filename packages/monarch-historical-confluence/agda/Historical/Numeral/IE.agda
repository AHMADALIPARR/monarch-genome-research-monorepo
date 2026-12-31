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
module Historical.Numeral.IE where

open import Historical.Numeral.Grammar
open import Historical.Numeral.LexicalLabel

-- 1. PIE decimal model. The source labels are hypotheses, not phoneme lists.
pieUnits : Vec LexicalLabel 9
pieUnits =
  reconstructed "*h₁oynos" ∷ reconstructed "*dwōh₁" ∷
  reconstructed "*treyes" ∷ reconstructed "*kʷetwōr" ∷
  reconstructed "*penkʷe" ∷ reconstructed "*sweḱs" ∷
  reconstructed "*septḿ̥" ∷ reconstructed "*oḱtō" ∷
  reconstructed "*h₁newn̥" ∷ []

pieTeens : Fin 9 → Maybe LexicalLabel
pieTeens fzero = just (reconstructed "*h₁oynos-dekm̥")
pieTeens (fsuc fzero) = just (reconstructed "*dwōh₁-dekm̥")
pieTeens _ = nothing

pieTens : Fin 9 → Maybe LexicalLabel
pieTens fzero = just (reconstructed "*dekm̥")
pieTens (fsuc fzero) = just (reconstructed "*dwidekm̥")
pieTens (fsuc (fsuc fzero)) = just (reconstructed "*tridekm̥")
pieTens (fsuc (fsuc (fsuc fzero))) = just (reconstructed "*kʷetwr̥-dekm̥")
pieTens (fsuc (fsuc (fsuc (fsuc fzero)))) = just (reconstructed "*penkʷe-dekm̥")
pieTens _ = nothing

pieExtraMultiply : ℕ → ℕ → Maybe LexicalLabel
pieExtraMultiply 10 10 = just (reconstructed "*ḱm̥tóm")
pieExtraMultiply _ _ = nothing

pieDecimalGrammar : Grammar LexicalLabel indoEuropean ten proto
pieDecimalGrammar = record
  { AllowsAdd = allowArithmetic
  ; AllowsMultiply = allowArithmetic
  ; AllowsSubtract = allowArithmetic
  ; BaseName = just (reconstructed "*dekm̥")
  ; UnitNames = λ i → just (lookup pieUnits i)
  ; ExtraAtom = noForm
  ; TeenPattern = pieTeens
  ; TensPattern = pieTens
  ; ExtraAdd = noCompound
  ; ExtraMultiply = pieExtraMultiply
  ; ExtraSubtract = noCompound
  ; ExtraPower = noCompound
  }

PIE : ℕ → Set
PIE = Numeral indoEuropean ten proto pieDecimalGrammar

pieOne : PIE 1
pieOne = atom (reconstructed "*h₁oynos") 1 refl
pieTwo : PIE 2
pieTwo = atom (reconstructed "*dwōh₁") 2 refl
pieThree : PIE 3
pieThree = atom (reconstructed "*treyes") 3 refl
pieFour : PIE 4
pieFour = atom (reconstructed "*kʷetwōr") 4 refl
pieFive : PIE 5
pieFive = atom (reconstructed "*penkʷe") 5 refl
pieSix : PIE 6
pieSix = atom (reconstructed "*sweḱs") 6 refl
pieSeven : PIE 7
pieSeven = atom (reconstructed "*septḿ̥") 7 refl
pieEight : PIE 8
pieEight = atom (reconstructed "*oḱtō") 8 refl
pieNine : PIE 9
pieNine = atom (reconstructed "*h₁newn̥") 9 refl
pieTen : PIE 10
pieTen = atom (reconstructed "*dekm̥") 10 refl
pieEleven : PIE 11
pieEleven = add pieOne pieTen tt
pieTwelve : PIE 12
pieTwelve = add pieTwo pieTen tt
pieTwenty : PIE 20
pieTwenty = multiply pieTwo pieTen tt
pieThirty : PIE 30
pieThirty = multiply pieThree pieTen tt
pieForty : PIE 40
pieForty = multiply pieFour pieTen tt
pieFifty : PIE 50
pieFifty = multiply pieFive pieTen tt
pieHundred : PIE 100
pieHundred = multiply pieTen pieTen tt

-- 2. Latin. Only the named compound spellings in the specification render.
latinUnits : Vec LexicalLabel 9
latinUnits = spelled "ūnus" ∷ spelled "duo" ∷ spelled "trēs" ∷
  spelled "quattuor" ∷ spelled "quīnque" ∷ spelled "sex" ∷
  spelled "septem" ∷ spelled "octō" ∷ spelled "novem" ∷ []

latinTeens : Fin 9 → Maybe LexicalLabel
latinTeens fzero = just (spelled "ūndecim")
latinTeens (fsuc fzero) = just (spelled "duodecim")
latinTeens _ = nothing

latinTens : Fin 9 → Maybe LexicalLabel
latinTens fzero = just (spelled "decem")
latinTens (fsuc fzero) = just (spelled "vīgintī")
latinTens (fsuc (fsuc fzero)) = just (spelled "trīgintā")
latinTens _ = nothing

latinDecimalGrammar : Grammar LexicalLabel indoEuropean ten classical
latinDecimalGrammar = record
  { AllowsAdd = allowArithmetic
  ; AllowsMultiply = allowArithmetic
  ; AllowsSubtract = allowArithmetic
  ; BaseName = just (spelled "decem")
  ; UnitNames = λ i → just (lookup latinUnits i)
  ; ExtraAtom = noForm
  ; TeenPattern = latinTeens
  ; TensPattern = latinTens
  ; ExtraAdd = noCompound
  ; ExtraMultiply = noCompound
  ; ExtraSubtract = noCompound
  ; ExtraPower = noCompound
  }

Latin : ℕ → Set
Latin = Numeral indoEuropean ten classical latinDecimalGrammar

latinOne : Latin 1
latinOne = atom (spelled "ūnus") 1 refl
latinTwo : Latin 2
latinTwo = atom (spelled "duo") 2 refl
latinTen : Latin 10
latinTen = atom (spelled "decem") 10 refl
latinTwelve : Latin 12
latinTwelve = add latinTwo latinTen tt

-- 3. Proto-Germanic: a decimal model with the specified atomic 11/12.
-- Merely possessing atomic forms for 11 and 12 does not establish radix 12.
pgmcUnits : Vec LexicalLabel 9
pgmcUnits = reconstructed "*ainaz" ∷ reconstructed "*twai" ∷
  reconstructed "*þrīz" ∷ reconstructed "*fedwōr" ∷
  reconstructed "*fimf" ∷ reconstructed "*sehs" ∷
  reconstructed "*sebun" ∷ reconstructed "*ahtō" ∷
  reconstructed "*newun" ∷ []

pgmcExtra : ℕ → Maybe LexicalLabel
pgmcExtra 11 = just (reconstructed "*ainlif")
pgmcExtra 12 = just (reconstructed "*twalif")
pgmcExtra _ = nothing

pgmcDecimalGrammar : Grammar LexicalLabel indoEuropean ten early
pgmcDecimalGrammar = record
  { AllowsAdd = allowArithmetic
  ; AllowsMultiply = allowArithmetic
  ; AllowsSubtract = allowArithmetic
  ; BaseName = just (reconstructed "*tehun")
  ; UnitNames = λ i → just (lookup pgmcUnits i)
  ; ExtraAtom = pgmcExtra
  ; TeenPattern = λ _ → nothing
  ; TensPattern = λ _ → nothing
  ; ExtraAdd = noCompound
  ; ExtraMultiply = noCompound
  ; ExtraSubtract = noCompound
  ; ExtraPower = noCompound
  }

PGmc : ℕ → Set
PGmc = Numeral indoEuropean ten early pgmcDecimalGrammar

pgmcEleven : PGmc 11
pgmcEleven = atom (reconstructed "*ainlif") 11 refl
pgmcTwelve : PGmc 12
pgmcTwelve = atom (reconstructed "*twalif") 12 refl

-- Alternative base-12 model as requested by the original specification,
-- retained separately from the decimal model; not asserted historical fact.
pgmcDuodecimalUnits : Vec LexicalLabel 11
pgmcDuodecimalUnits =
  reconstructed "*ainaz" ∷ reconstructed "*twai" ∷
  reconstructed "*þrīz" ∷ reconstructed "*fedwōr" ∷
  reconstructed "*fimf" ∷ reconstructed "*sehs" ∷
  reconstructed "*sebun" ∷ reconstructed "*ahtō" ∷
  reconstructed "*newun" ∷ reconstructed "*tehun" ∷
  reconstructed "*ainlif" ∷ []

pgmcDuodecimalGrammar : Grammar LexicalLabel indoEuropean twelve early
pgmcDuodecimalGrammar = record
  { AllowsAdd = allowArithmetic
  ; AllowsMultiply = allowArithmetic
  ; AllowsSubtract = allowArithmetic
  ; BaseName = just (reconstructed "*twalif")
  ; UnitNames = λ i → just (lookup pgmcDuodecimalUnits i)
  ; ExtraAtom = noForm
  ; TeenPattern = λ _ → nothing
  ; TensPattern = λ _ → nothing
  ; ExtraAdd = noCompound
  ; ExtraMultiply = noCompound
  ; ExtraSubtract = noCompound
  ; ExtraPower = noCompound
  }

PGmc12 : ℕ → Set
PGmc12 = Numeral indoEuropean twelve early pgmcDuodecimalGrammar
pgmcEleven12 : PGmc12 11
pgmcEleven12 = atom (reconstructed "*ainlif") 11 refl
pgmcTwelve12 : PGmc12 12
pgmcTwelve12 = atom (reconstructed "*twalif") 12 refl

-- The specification gave the gloss "twelve", not a feature-encoded OE
-- lexeme. Keep it explicitly a gloss; no other OE words are supplied.
oeExtra : ℕ → Maybe LexicalLabel
oeExtra 12 = just (gloss "twelve")
oeExtra _ = nothing

oeDecimalGrammar : Grammar LexicalLabel indoEuropean ten early
oeDecimalGrammar = record
  { AllowsAdd = allowArithmetic
  ; AllowsMultiply = allowArithmetic
  ; AllowsSubtract = allowArithmetic
  ; BaseName = nothing
  ; UnitNames = λ _ → nothing
  ; ExtraAtom = oeExtra
  ; TeenPattern = λ _ → nothing
  ; TensPattern = λ _ → nothing
  ; ExtraAdd = noCompound
  ; ExtraMultiply = noCompound
  ; ExtraSubtract = noCompound
  ; ExtraPower = noCompound
  }

oeTwelve : Numeral indoEuropean ten early oeDecimalGrammar 12
oeTwelve = atom (gloss "twelve") 12 refl
