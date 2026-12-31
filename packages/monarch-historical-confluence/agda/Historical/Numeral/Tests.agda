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
module Historical.Numeral.Tests where

open import Historical.Numeral.Grammar
open import Historical.Numeral.LexicalLabel
open import Historical.Numeral.IE
open import Historical.Numeral.Sumerian

data ⊥ : Set where

pie-eleven-value : eval pieEleven ≡ 11
pie-eleven-value = refl
pie-twelve-value : eval pieTwelve ≡ 12
pie-twelve-value = refl
pie-twenty-value : eval pieTwenty ≡ 20
pie-twenty-value = refl
pie-thirty-value : eval pieThirty ≡ 30
pie-thirty-value = refl
pie-forty-value : eval pieForty ≡ 40
pie-forty-value = refl
pie-fifty-value : eval pieFifty ≡ 50
pie-fifty-value = refl
pie-hundred-value : eval pieHundred ≡ 100
pie-hundred-value = refl

pie-one-surface : surface pieOne ≡ just (reconstructed "*h₁oynos")
pie-one-surface = refl
pie-eleven-surface : surface pieEleven ≡ just (reconstructed "*h₁oynos-dekm̥")
pie-eleven-surface = refl
pie-twelve-surface : surface pieTwelve ≡ just (reconstructed "*dwōh₁-dekm̥")
pie-twelve-surface = refl
pie-twenty-surface : surface pieTwenty ≡ just (reconstructed "*dwidekm̥")
pie-twenty-surface = refl
pie-thirty-surface : surface pieThirty ≡ just (reconstructed "*tridekm̥")
pie-thirty-surface = refl
pie-forty-surface : surface pieForty ≡ just (reconstructed "*kʷetwr̥-dekm̥")
pie-forty-surface = refl
pie-fifty-surface : surface pieFifty ≡ just (reconstructed "*penkʷe-dekm̥")
pie-fifty-surface = refl
pie-hundred-surface : surface pieHundred ≡ just (reconstructed "*ḱm̥tóm")
pie-hundred-surface = refl

pieSubtract : PIE 1
pieSubtract = subtract (s≤s z≤n) pieTwo pieOne tt
piePower : PIE 8
piePower = power pieTwo pieThree
pie-subtract-value : eval pieSubtract ≡ 1
pie-subtract-value = refl
pie-power-value : eval piePower ≡ 8
pie-power-value = refl
pie-subtract-unknown-form : surface pieSubtract ≡ nothing
pie-subtract-unknown-form = refl
pie-power-unknown-form : surface piePower ≡ nothing
pie-power-unknown-form = refl

latin-twelve-value : eval latinTwelve ≡ 12
latin-twelve-value = refl
latin-twelve-surface : surface latinTwelve ≡ just (spelled "duodecim")
latin-twelve-surface = refl
latin-twenty-surface : surface (multiply latinTwo latinTen tt) ≡ just (spelled "vīgintī")
latin-twenty-surface = refl
latin-unknown-compound : surface (add latinOne (add latinOne latinTen tt) tt) ≡ nothing
latin-unknown-compound = refl

pgmc-eleven-value : eval pgmcEleven ≡ 11
pgmc-eleven-value = refl
pgmc-twelve-value : eval pgmcTwelve ≡ 12
pgmc-twelve-value = refl
pgmc-eleven-surface : surface pgmcEleven ≡ just (reconstructed "*ainlif")
pgmc-eleven-surface = refl
pgmc-twelve-surface : surface pgmcTwelve ≡ just (reconstructed "*twalif")
pgmc-twelve-surface = refl
pgmc-atomic-11-both-models : surface pgmcEleven ≡ surface pgmcEleven12
pgmc-atomic-11-both-models = refl
pgmc-atomic-12-both-models : surface pgmcTwelve ≡ surface pgmcTwelve12
pgmc-atomic-12-both-models = refl
oe-twelve-value : eval oeTwelve ≡ 12
oe-twelve-value = refl
oe-twelve-gloss : surface oeTwelve ≡ just (gloss "twelve")
oe-twelve-gloss = refl

sumerian-one-value : eval sumerianOne ≡ 1
sumerian-one-value = refl
sumerian-two-surface : surface sumerianTwo ≡ just (transliterated "min")
sumerian-two-surface = refl
sumerian-three-surface : surface sumerianThree ≡ just (transliterated "eš")
sumerian-three-surface = refl
sumerian-sixty-value : eval sumerianSixty ≡ 60
sumerian-sixty-value = refl
sumerian-sixty-surface : surface sumerianSixty ≡ just (transliterated "geš")
sumerian-sixty-surface = refl
sumerian-unknown-4 : atomName sumerianSexagesimalGrammar 4 ≡ nothing
sumerian-unknown-4 = refl
sumerian-unknown-59 : atomName sumerianSexagesimalGrammar 59 ≡ nothing
sumerian-unknown-59 = refl
sumerian-unknown-compound : surface (multiply sumerianTwo sumerianSixty tt) ≡ nothing
sumerian-unknown-compound = refl

base-is-not-unit : unitIndex ten 10 ≡ nothing
base-is-not-unit = refl
zero-is-not-unit : unitIndex ten 0 ≡ nothing
zero-is-not-unit = refl
last-decimal-unit : unitIndex ten 9 ≡ just (fsuc (fsuc (fsuc (fsuc (fsuc (fsuc (fsuc (fsuc fzero))))))))
last-decimal-unit = refl
reject-unattested-atom : {w : LexicalLabel} →
  atomName sumerianSexagesimalGrammar 4 ≡ just w → ⊥
reject-unattested-atom ()
reject-wrong-pie-label : atomName pieDecimalGrammar 2 ≡ just (reconstructed "*h₁oynos") → ⊥
reject-wrong-pie-label ()
reject-underflow : 2 ≤ 1 → ⊥
reject-underflow (s≤s ())
