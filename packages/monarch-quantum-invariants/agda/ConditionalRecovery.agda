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

{-# OPTIONS --safe --without-K #-}
module ConditionalRecovery where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (suc)
open import Agda.Builtin.Int using (Int; pos; negsuc)
import ChannelWitness as W
open W using
  (AdditiveEntries; Empty; Matrix; mat;
   negI; integers; plus; minus; trace)

data Outcome : Set where
  first second : Outcome

module RandomUnitary {A : Set} (laws : AdditiveEntries A)
    (neg-involutive : (x : A) →
      AdditiveEntries.neg laws (AdditiveEntries.neg laws x) ≡ x) where
  open W.Dephase laws using (zConjugate)

  -- Normalized branch state; the fair-coin outcome tells us which map ran.
  branch : Outcome → Matrix A → Matrix A
  branch first ρ = ρ
  branch second ρ = zConjugate ρ

  correct : Outcome → Matrix A → Matrix A
  correct = branch

  recover : (i : Outcome) (ρ : Matrix A) → correct i (branch i ρ) ≡ ρ
  recover first ρ = refl
  recover second (mat a b c d)
    rewrite neg-involutive b | neg-involutive c = refl

negI-involutive : (x : Int) → negI (negI x) ≡ x
negI-involutive (pos 0) = refl
negI-involutive (pos (suc n)) = refl
negI-involutive (negsuc n) = refl

module IntegerRecovery = RandomUnitary integers negI-involutive

open W.Dephase integers using (project0; project1)

-- These are the labeled *subnormalized* branch matrices at a common
-- denominator. Their traces give the probabilities, and for nonzero
-- trace their normalization gives the conditional states.
record ProjectiveRecord : Set where
  constructor recorded
  field substate0 substate1 : Matrix Int

record-projective : Matrix Int → ProjectiveRecord
record-projective ρ = recorded (project0 ρ) (project1 ρ)

same-full-record : record-projective plus ≡ record-projective minus
same-full-record = refl

select : Outcome → Matrix Int
select first = project0 plus
select second = project1 plus

both-outcomes-possible : (i : Outcome) → trace (select i) ≡ pos 1
both-outcomes-possible first = refl
both-outcomes-possible second = refl

inputs-distinct : plus ≡ minus → Empty
inputs-distinct ()

cong : {A B : Set} (f : A → B) {x y : A} → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl h = h

-- No decoder can be correct for both inputs, even given more information
-- than a single run supplies: the full labeled record of both branches.
no-universal-recovery :
  (decode : ProjectiveRecord → Matrix Int) →
  decode (record-projective plus) ≡ plus →
  decode (record-projective minus) ≡ minus → Empty
no-universal-recovery decode plusOK minusOK =
  inputs-distinct (trans (sym plusOK) (trans (cong decode same-full-record) minusOK))
