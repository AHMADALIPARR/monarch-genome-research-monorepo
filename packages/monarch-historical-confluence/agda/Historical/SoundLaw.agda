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
module Historical.SoundLaw where

open import Agda.Builtin.List public using (List; []; _∷_)
open import Agda.Builtin.String public using (String)
open import Agda.Builtin.Equality public using (_≡_; refl)
open import Agda.Builtin.Nat public renaming (Nat to ℕ) using (zero; suc)
open import Agda.Builtin.Sigma using (Σ; _,_)
import Historical.Meta.Confluence as Meta

infixr 5 _++_
_++_ : {A : Set} → List A → List A → List A
[] ++ ys = ys
(x ∷ xs) ++ ys = x ∷ (xs ++ ys)

length : {A : Set} → List A → ℕ
length [] = zero
length (_ ∷ xs) = suc (length xs)

cong : {A B : Set} {x y : A} (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

data Stage : Set where
  PIE PreGermanic ProtoGermanic WestGermanic OldEnglish OldHighGerman MiddleEnglish : Stage

data RuleId : Set where
  GrimmP GrimmT GrimmK VernerF VernerT VernerX WGGem HGCS_P HGCS_T HGCS_K Analogy : RuleId

-- The missing Historical.Feature and Historical.Segment modules are not
-- replaced. A client supplies its segment type, named segments and stress
-- predicate. The concrete tests instantiate a distinct symbolic alphabet.
record Alphabet : Set₁ where
  field
    Segment : Set
    p f t θ k x β ð ɣ a i e r longT pf ts kx : Segment
    UnstressedVowel : Segment → Set

data GrimmPhase : Stage → Stage → Set where
  enterGrimm : GrimmPhase PIE PreGermanic
  continueGrimm : GrimmPhase PreGermanic PreGermanic

data VernerPhase : Stage → Stage → Set where
  enterVerner : VernerPhase PreGermanic ProtoGermanic
  continueVerner : VernerPhase ProtoGermanic ProtoGermanic

module Calculus (A : Alphabet) where
  open Alphabet A public

  Word : Set
  Word = List Segment

  -- A form is nonempty by construction. This is a structural property,
  -- not a claim of full phonotactic well-formedness.
  record Form (s : Stage) : Set where
    constructor mkForm
    field
      first : Segment
      rest : Word
      gloss : String

  open Form public

  segments : {s : Stage} → Form s → Word
  segments q = first q ∷ rest q

  -- The occurrence is explicit: outer context and immediate context are
  -- retained on both sides. Empty immediate contexts impose no boundary.
  data ReplaceInContext (left : Word) (old new : Segment) (right : Word)
    : Word → Word → Set where
    replaceAt : (prefix suffix : Word) →
      ReplaceInContext left old new right
        (prefix ++ left ++ (old ∷ right ++ suffix))
        (prefix ++ left ++ (new ∷ right ++ suffix))

  record RewriteForms {s t : Stage} (left : Word) (old new : Segment)
    (right : Word) (before : Form s) (after : Form t) : Set where
    constructor rewriteAt
    field
      sameGloss : gloss before ≡ gloss after
      replacement : ReplaceInContext left old new right (segments before) (segments after)

  open RewriteForms public

  -- Local candidate rewrites, with explicit stage direction. A phase can
  -- contain several local changes; no exhaustive historical sound-law pass
  -- or actual attestation is asserted by the relation.
  data SoundStep : {s t : Stage} → Form s → Form t → Set where
    grimm-p→f : {s t₁ : Stage} {u : Form s} {v : Form t₁} →
      GrimmPhase s t₁ → RewriteForms [] p f [] u v → SoundStep u v
    grimm-t→θ : {s t₁ : Stage} {u : Form s} {v : Form t₁} →
      GrimmPhase s t₁ → RewriteForms [] t θ [] u v → SoundStep u v
    grimm-k→x : {s t₁ : Stage} {u : Form s} {v : Form t₁} →
      GrimmPhase s t₁ → RewriteForms [] k x [] u v → SoundStep u v

    -- The model requires the immediately preceding token to carry explicit
    -- unstressed-vowel evidence. It does not permit /t/ to be voiced directly.
    verner-f→β : {s t₁ : Stage} {u : Form s} {v : Form t₁} {vowel : Segment} →
      VernerPhase s t₁ → UnstressedVowel vowel →
      RewriteForms (vowel ∷ []) f β [] u v → SoundStep u v
    verner-θ→ð : {s t₁ : Stage} {u : Form s} {v : Form t₁} {vowel : Segment} →
      VernerPhase s t₁ → UnstressedVowel vowel →
      RewriteForms (vowel ∷ []) θ ð [] u v → SoundStep u v
    verner-x→ɣ : {s t₁ : Stage} {u : Form s} {v : Form t₁} {vowel : Segment} →
      VernerPhase s t₁ → UnstressedVowel vowel →
      RewriteForms (vowel ∷ []) x ɣ [] u v → SoundStep u v

    -- The specified i_t_a context is retained as a synthetic rule.
    wg-gemination : {u : Form ProtoGermanic} {v : Form WestGermanic} →
      RewriteForms (i ∷ []) t longT (a ∷ []) u v → SoundStep u v
    hgcs-p→pf : {u : Form WestGermanic} {v : Form OldHighGerman} →
      RewriteForms [] p pf [] u v → SoundStep u v
    hgcs-t→ts : {u : Form WestGermanic} {v : Form OldHighGerman} →
      RewriteForms [] t ts [] u v → SoundStep u v
    hgcs-k→kx : {u : Form WestGermanic} {v : Form OldHighGerman} →
      RewriteForms [] k kx [] u v → SoundStep u v

    -- Equality supports an identity-labelled step only. Morphological
    -- leveling would require a separate evidence-bearing relation.
    analogy : {s : Stage} {u v : Form s} →
      segments u ≡ segments v → gloss u ≡ gloss v → SoundStep u v

  ruleId : {s t : Stage} {u : Form s} {v : Form t} → SoundStep u v → RuleId
  ruleId (grimm-p→f _ _) = GrimmP
  ruleId (grimm-t→θ _ _) = GrimmT
  ruleId (grimm-k→x _ _) = GrimmK
  ruleId (verner-f→β _ _ _) = VernerF
  ruleId (verner-θ→ð _ _ _) = VernerT
  ruleId (verner-x→ɣ _ _ _) = VernerX
  ruleId (wg-gemination _) = WGGem
  ruleId (hgcs-p→pf _) = HGCS_P
  ruleId (hgcs-t→ts _) = HGCS_T
  ruleId (hgcs-k→kx _) = HGCS_K
  ruleId (analogy _ _) = Analogy

  -- Heterogeneous closure: each edge's source is the preceding edge's
  -- target, even when stage indices differ.
  infix 4 _↝⋆_
  data _↝⋆_ : {s t : Stage} → Form s → Form t → Set where
    done : {s : Stage} {u : Form s} → u ↝⋆ u
    step : {s t z : Stage} {u : Form s} {v : Form t} {w : Form z} →
      SoundStep u v → v ↝⋆ w → u ↝⋆ w

  SoundStep⋆ : {s t : Stage} → Form s → Form t → Set
  SoundStep⋆ = _↝⋆_

  traceRules : {s t : Stage} {u : Form s} {v : Form t} →
    SoundStep⋆ u v → List RuleId
  traceRules done = []
  traceRules (step edge tail) = ruleId edge ∷ traceRules tail

  appendTrace : {s t z : Stage} {u : Form s} {v : Form t} {w : Form z} →
    SoundStep⋆ u v → SoundStep⋆ v w → SoundStep⋆ u w
  appendTrace done ys = ys
  appendTrace (step edge xs) ys = step edge (appendTrace xs ys)

  trace-rules-append : {s t z : Stage} {u : Form s} {v : Form t} {w : Form z}
    (a : SoundStep⋆ u v) (b : SoundStep⋆ v w) →
    traceRules (appendTrace a b) ≡ traceRules a ++ traceRules b
  trace-rules-append done b = refl
  trace-rules-append (step edge tail) b rewrite trace-rules-append tail b = refl

  sound-gloss-preserved : {s t : Stage} {u : Form s} {v : Form t} →
    SoundStep u v → gloss u ≡ gloss v
  sound-gloss-preserved (grimm-p→f _ e) = sameGloss e
  sound-gloss-preserved (grimm-t→θ _ e) = sameGloss e
  sound-gloss-preserved (grimm-k→x _ e) = sameGloss e
  sound-gloss-preserved (verner-f→β _ _ e) = sameGloss e
  sound-gloss-preserved (verner-θ→ð _ _ e) = sameGloss e
  sound-gloss-preserved (verner-x→ɣ _ _ e) = sameGloss e
  sound-gloss-preserved (wg-gemination e) = sameGloss e
  sound-gloss-preserved (hgcs-p→pf e) = sameGloss e
  sound-gloss-preserved (hgcs-t→ts e) = sameGloss e
  sound-gloss-preserved (hgcs-k→kx e) = sameGloss e
  sound-gloss-preserved (analogy _ proof) = proof

  trace-gloss-preserved : {s t : Stage} {u : Form s} {v : Form t} →
    SoundStep⋆ u v → gloss u ≡ gloss v
  trace-gloss-preserved done = refl
  trace-gloss-preserved (step edge tail) =
    trans (sound-gloss-preserved edge) (trace-gloss-preserved tail)

  -- One-token replacement preserves the token count (affricate and long
  -- consonant representations are single tokens in the supplied alphabet).
  prefix-length-cong : (pre xs ys : Word) →
    length xs ≡ length ys → length (pre ++ xs) ≡ length (pre ++ ys)
  prefix-length-cong [] xs ys q = q
  prefix-length-cong (_ ∷ pre) xs ys q = cong suc (prefix-length-cong pre xs ys q)

  replacement-length : {left right : Word} {old new : Segment} {u v : Word} →
    ReplaceInContext left old new right u v → length u ≡ length v
  replacement-length {left} {right} {old} {new} (replaceAt pre post) =
    prefix-length-cong pre _ _ (prefix-length-cong left _ _ refl)

  rewrite-length : {s t : Stage} {left right : Word} {old new : Segment}
    {u : Form s} {v : Form t} → RewriteForms left old new right u v →
    length (segments u) ≡ length (segments v)
  rewrite-length e = replacement-length (replacement e)

  sound-length-preserved : {s t : Stage} {u : Form s} {v : Form t} →
    SoundStep u v → length (segments u) ≡ length (segments v)
  sound-length-preserved (grimm-p→f _ e) = rewrite-length e
  sound-length-preserved (grimm-t→θ _ e) = rewrite-length e
  sound-length-preserved (grimm-k→x _ e) = rewrite-length e
  sound-length-preserved (verner-f→β _ _ e) = rewrite-length e
  sound-length-preserved (verner-θ→ð _ _ e) = rewrite-length e
  sound-length-preserved (verner-x→ɣ _ _ e) = rewrite-length e
  sound-length-preserved (wg-gemination e) = rewrite-length e
  sound-length-preserved (hgcs-p→pf e) = rewrite-length e
  sound-length-preserved (hgcs-t→ts e) = rewrite-length e
  sound-length-preserved (hgcs-k→kx e) = rewrite-length e
  sound-length-preserved (analogy q _) = cong length q

  trace-length-preserved : {s t : Stage} {u : Form s} {v : Form t} →
    SoundStep⋆ u v → length (segments u) ≡ length (segments v)
  trace-length-preserved done = refl
  trace-length-preserved (step edge tail) =
    trans (sound-length-preserved edge) (trace-length-preserved tail)

  -- The stage is packed with its form to instantiate the existing
  -- homogeneous confluence calculus, without forgetting stage indices.
  PackedForm : Set
  PackedForm = Σ Stage Form

  packedStep : Meta.Rel PackedForm
  packedStep (_ , u) (_ , v) = SoundStep u v

  toStar : {s t : Stage} {u : Form s} {v : Form t} →
    SoundStep⋆ u v → Meta.Star packedStep (s , u) (t , v)
  toStar done = Meta.done
  toStar (step edge tail) = Meta.step edge (toStar tail)

  fromStar : {s t : Stage} {u : Form s} {v : Form t} →
    Meta.Star packedStep (s , u) (t , v) → SoundStep⋆ u v
  fromStar Meta.done = done
  fromStar (Meta.step edge tail) = step edge (fromStar tail)

  star-roundtrip : {s t : Stage} {u : Form s} {v : Form t}
    (q : SoundStep⋆ u v) → fromStar (toStar q) ≡ q
  star-roundtrip done = refl
  star-roundtrip (step edge tail) rewrite star-roundtrip tail = refl

  -- An identity analogy edge is a self-loop. Newman cannot be applied to
  -- the unrestricted relation until identity edges are excluded or handled
  -- in a different semantics.
  self-loop-not-accessible : {X : Set} {R : Meta.Rel X} {x : X} →
    R x x → Meta.Acc (Meta.flip R) x → Meta.⊥
  self-loop-not-accessible edge (Meta.acc next) =
    self-loop-not-accessible edge (next edge)

  analogy-obstructs-termination : {s : Stage} (u : Form s) →
    Meta.Terminates packedStep → Meta.⊥
  analogy-obstructs-termination {s} u term =
    self-loop-not-accessible {R = packedStep} (analogy refl refl) (term (s , u))
