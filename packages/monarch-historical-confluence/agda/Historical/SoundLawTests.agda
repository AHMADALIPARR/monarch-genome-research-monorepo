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
module Historical.SoundLawTests where

open import Historical.SoundLaw

-- Deliberately abstract, distinct tokens, not a new Historical.Feature
-- implementation or a transcription of historical phonology.
data Token : Set where
  P F T Theta K X Beta Eth Gamma AU AS I E R LongT PF TS KX : Token

data Unstressed : Token → Set where
  unstressed-a : Unstressed AU

testAlphabet : Alphabet
testAlphabet = record
  { Segment = Token
  ; p = P ; f = F ; t = T ; θ = Theta ; k = K ; x = X
  ; β = Beta ; ð = Eth ; ɣ = Gamma
  ; a = AU ; i = I ; e = E ; r = R
  ; longT = LongT ; pf = PF ; ts = TS ; kx = KX
  ; UnstressedVowel = Unstressed
  }

open Calculus testAlphabet public

pieFather : Form PIE
pieFather = mkForm P (AU ∷ T ∷ E ∷ R ∷ []) "father"
preGmcFatherP : Form PreGermanic
preGmcFatherP = mkForm F (AU ∷ T ∷ E ∷ R ∷ []) "father"
preGmcFather : Form PreGermanic
preGmcFather = mkForm F (AU ∷ Theta ∷ E ∷ R ∷ []) "father"
pgmcFather : Form ProtoGermanic
pgmcFather = mkForm F (AU ∷ Eth ∷ E ∷ R ∷ []) "father"

grimmFatherP : SoundStep pieFather preGmcFatherP
grimmFatherP = grimm-p→f enterGrimm
  (rewriteAt refl (replaceAt [] (AU ∷ T ∷ E ∷ R ∷ [])))
grimmFatherT : SoundStep preGmcFatherP preGmcFather
grimmFatherT = grimm-t→θ continueGrimm
  (rewriteAt refl (replaceAt (F ∷ AU ∷ []) (E ∷ R ∷ [])))
vernerFather : SoundStep preGmcFather pgmcFather
vernerFather = verner-θ→ð enterVerner unstressed-a
  (rewriteAt refl (replaceAt (F ∷ []) (E ∷ R ∷ [])))

grimmFather : SoundStep⋆ pieFather preGmcFather
grimmFather = step grimmFatherP (step grimmFatherT done)
pieToPgmcFather : SoundStep⋆ pieFather pgmcFather
pieToPgmcFather = appendTrace grimmFather (step vernerFather done)

fatherTrace : List RuleId
fatherTrace = traceRules pieToPgmcFather
father-trace-exact : fatherTrace ≡ GrimmP ∷ GrimmT ∷ VernerT ∷ []
father-trace-exact = refl
father-final-tokens : segments pgmcFather ≡ F ∷ AU ∷ Eth ∷ E ∷ R ∷ []
father-final-tokens = refl
father-gloss : gloss pieFather ≡ gloss pgmcFather
father-gloss = trace-gloss-preserved pieToPgmcFather
father-length : length (segments pieFather) ≡ length (segments pgmcFather)
father-length = trace-length-preserved pieToPgmcFather
father-append : fatherTrace ≡ traceRules grimmFather ++ traceRules (step vernerFather done)
father-append = trace-rules-append grimmFather (step vernerFather done)

grimmKTest : SoundStep (mkForm K [] "k") (mkForm X [] "k")
grimmKTest = grimm-k→x enterGrimm (rewriteAt refl (replaceAt [] []))
vernerFTest : SoundStep (mkForm AU (F ∷ []) "f") (mkForm AU (Beta ∷ []) "f")
vernerFTest = verner-f→β enterVerner unstressed-a (rewriteAt refl (replaceAt [] []))
vernerXTest : SoundStep (mkForm AU (X ∷ []) "x") (mkForm AU (Gamma ∷ []) "x")
vernerXTest = verner-x→ɣ continueVerner unstressed-a (rewriteAt refl (replaceAt [] []))

wgTest : SoundStep (mkForm I (T ∷ AU ∷ []) "gem") (mkForm I (LongT ∷ AU ∷ []) "gem")
wgTest = wg-gemination (rewriteAt refl (replaceAt [] []))
hgPTest : SoundStep (mkForm P [] "p") (mkForm PF [] "p")
hgPTest = hgcs-p→pf (rewriteAt refl (replaceAt [] []))
hgTTest : SoundStep (mkForm T [] "t") (mkForm TS [] "t")
hgTTest = hgcs-t→ts (rewriteAt refl (replaceAt [] []))
hgKTest : SoundStep (mkForm K [] "k") (mkForm KX [] "k")
hgKTest = hgcs-k→kx (rewriteAt refl (replaceAt [] []))
analogyTest : SoundStep {OldEnglish} {OldEnglish} (mkForm R [] "r") (mkForm R [] "r")
analogyTest = analogy refl refl

all-other-rules : ruleId grimmKTest ∷ ruleId vernerFTest ∷ ruleId vernerXTest ∷
  ruleId wgTest ∷ ruleId hgPTest ∷ ruleId hgTTest ∷ ruleId hgKTest ∷
  ruleId analogyTest ∷ [] ≡
  GrimmK ∷ VernerF ∷ VernerX ∷ WGGem ∷ HGCS_P ∷ HGCS_T ∷ HGCS_K ∷ Analogy ∷ []
all-other-rules = refl

data ⊥ : Set where
stressed-not-unstressed : Unstressed AS → ⊥
stressed-not-unstressed ()
grimm-wrong-stage : GrimmPhase ProtoGermanic PIE → ⊥
grimm-wrong-stage ()
verner-wrong-stage : VernerPhase PIE ProtoGermanic → ⊥
verner-wrong-stage ()
affricate-not-unchanged : PF ≡ P → ⊥
affricate-not-unchanged ()
gemination-not-unchanged : LongT ≡ T → ⊥
gemination-not-unchanged ()


import Historical.Meta.Confluence as Meta

father-identity-obstructs-termination : Meta.Terminates packedStep → Meta.⊥
father-identity-obstructs-termination = analogy-obstructs-termination pieFather
