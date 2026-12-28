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
module ChannelWitness where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import Agda.Builtin.Equality using (_≡_; refl)

data Empty : Set where

record Matrix (A : Set) : Set where
  constructor mat
  field a b c d : A

-- The matrix-entry laws used by dephasing. Multiplication by real diagonal
-- projectors and by Z has already been reduced entrywise in these definitions.
record AdditiveEntries (A : Set) : Set where
  infixl 6 _⊕_
  field
    O : A
    _⊕_ : A → A → A
    neg : A → A
    zero-left : (x : A) → O ⊕ x ≡ x
    zero-right : (x : A) → x ⊕ O ≡ x
    cancel : (x : A) → x ⊕ neg x ≡ O

module Dephase {A : Set} (laws : AdditiveEntries A) where
  open AdditiveEntries laws

  addM : Matrix A → Matrix A → Matrix A
  addM (mat a b c d) (mat e f g h) =
    mat (a ⊕ e) (b ⊕ f) (c ⊕ g) (d ⊕ h)

  zConjugate : Matrix A → Matrix A
  zConjugate (mat a b c d) = mat a (neg b) (neg c) d

  project0 : Matrix A → Matrix A
  project0 (mat a b c d) = mat a O O O

  project1 : Matrix A → Matrix A
  project1 (mat a b c d) = mat O O O d

  twice : Matrix A → Matrix A
  twice m = addM m m

  -- For inputs with common denominator D, both averaged outputs use 2D.
  randomSum : Matrix A → Matrix A
  randomSum m = addM m (zConjugate m)

  projectiveSum : Matrix A → Matrix A
  projectiveSum m = addM (twice (project0 m)) (twice (project1 m))

  random-dephases : (a b c d : A) →
    randomSum (mat a b c d) ≡ mat (a ⊕ a) O O (d ⊕ d)
  random-dephases a b c d rewrite cancel b | cancel c = refl

  projective-dephases : (a b c d : A) →
    projectiveSum (mat a b c d) ≡ mat (a ⊕ a) O O (d ⊕ d)
  projective-dephases a b c d rewrite zero-left O | zero-left O
    | zero-right (a ⊕ a) | zero-left (d ⊕ d) = refl

  same-averaged-channel : (m : Matrix A) → randomSum m ≡ projectiveSum m
  same-averaged-channel (mat a b c d)
    rewrite random-dephases a b c d | projective-dephases a b c d = refl

diff : Nat → Nat → Int
diff m zero = pos m
diff zero (suc n) = negsuc n
diff (suc m) (suc n) = diff m n

addI : Int → Int → Int
addI (pos m) (pos n) = pos (m + n)
addI (pos m) (negsuc n) = diff m (suc n)
addI (negsuc m) (pos n) = diff n (suc m)
addI (negsuc m) (negsuc n) = negsuc (suc (m + n))

negI : Int → Int
negI (pos zero) = pos zero
negI (pos (suc n)) = negsuc n
negI (negsuc n) = pos (suc n)

self-diff : (n : Nat) → diff n n ≡ pos 0
self-diff zero = refl
self-diff (suc n) = self-diff n

plus-zero : (n : Nat) → n + 0 ≡ n
plus-zero zero = refl
plus-zero (suc n) rewrite plus-zero n = refl

zeroL : (x : Int) → addI (pos 0) x ≡ x
zeroL (pos n) = refl
zeroL (negsuc n) = refl

zeroR : (x : Int) → addI x (pos 0) ≡ x
zeroR (pos n) rewrite plus-zero n = refl
zeroR (negsuc n) = refl

cancelI : (x : Int) → addI x (negI x) ≡ pos 0
cancelI (pos zero) = refl
cancelI (pos (suc n)) = self-diff n
cancelI (negsuc n) = self-diff n

integers : AdditiveEntries Int
integers = record { O = pos 0 ; _⊕_ = addI ; neg = negI
                  ; zero-left = zeroL ; zero-right = zeroR ; cancel = cancelI }

open Dephase integers

-- Common denominator 2. The branch weights on the plus input are both 1/2.
plus minus ket0 ket1 : Matrix Int
plus  = mat (pos 1) (pos 1)    (pos 1)    (pos 1)
minus = mat (pos 1) (negsuc 0) (negsuc 0) (pos 1)
ket0  = mat (pos 2) (pos 0)    (pos 0)    (pos 0)
ket1  = mat (pos 0) (pos 0)    (pos 0)    (pos 2)

-- On this input the two projective outcome weights are 1/2, since the
-- unnormalized branch trace numerator is 1 at common denominator 2.
trace : Matrix Int → Int
trace m = addI (Matrix.a m) (Matrix.d m)

project0-weight : trace (project0 plus) ≡ pos 1
project0-weight = refl

project1-weight : trace (project1 plus) ≡ pos 1
project1-weight = refl

random-Z-conditional : zConjugate plus ≡ minus
random-Z-conditional = refl

projective0-conditional : twice (project0 plus) ≡ ket0
projective0-conditional = refl

projective1-conditional : twice (project1 plus) ≡ ket1
projective1-conditional = refl

-- Both sums now use denominator 4.
same-average : addM plus minus ≡ addM ket0 ket1
same-average = refl

different-conditional : plus ≡ ket0 → Empty
different-conditional ()

different-after-relabel : plus ≡ ket1 → Empty
different-after-relabel ()

-- The averaged matrix is I/2, but the plus branch has nonzero off-diagonal.
averaged-offdiagonal-zero : Matrix.b (addM plus minus) ≡ pos 0
averaged-offdiagonal-zero = refl

conditional-coherence-retained : Matrix.b plus ≡ pos 0 → Empty
conditional-coherence-retained ()
