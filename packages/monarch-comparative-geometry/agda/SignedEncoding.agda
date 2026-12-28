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
module SignedEncoding where

open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_; _-_; _<_; mod-helper)

data Empty : Set where
absurd : {A : Set} → Empty → A
absurd ()

infix 4 _≤_
data _≤_ : Nat → Nat → Set where
  z≤ : {n : Nat} → zero ≤ n
  s≤ : {m n : Nat} → m ≤ n → suc m ≤ suc n

trans : {a b c : Nat} → a ≤ b → b ≤ c → a ≤ c
trans z≤ _ = z≤
trans (s≤ a) (s≤ b) = s≤ (trans a b)

refl≤ : (n : Nat) → n ≤ n
refl≤ zero = z≤
refl≤ (suc n) = s≤ (refl≤ n)

weaken : {m n : Nat} → m ≤ n → m ≤ suc n
weaken z≤ = z≤
weaken (s≤ p) = s≤ (weaken p)

left-pad : (a b : Nat) → b ≤ a + b
left-pad zero b = refl≤ b
left-pad (suc a) b = weaken (left-pad a b)

plus-mono : {a b c d : Nat} → a ≤ b → c ≤ d → (a + c) ≤ (b + d)
plus-mono {b = b} {d = d} z≤ q = trans q (left-pad b d)
plus-mono (s≤ p) q = s≤ (plus-mono p q)

times-mono : {a b c d : Nat} → a ≤ b → c ≤ d → (a * c) ≤ (b * d)
times-mono z≤ _ = z≤
times-mono (s≤ p) q = plus-mono q (times-mono p q)

bool→≤ : (m n : Nat) → (m < suc n) ≡ true → m ≤ n
bool→≤ zero n _ = z≤
bool→≤ (suc m) zero ()
bool→≤ (suc m) (suc n) p = s≤ (bool→≤ m n p)

≤→bool : {m n : Nat} → m ≤ n → (m < suc n) ≡ true
≤→bool z≤ = refl
≤→bool (s≤ p) = ≤→bool p

sixth : Nat → Nat
sixth m = let s = m * m in s * (s * s)

sixth-mono : {a b : Nat} → a ≤ b → sixth a ≤ sixth b
sixth-mono p =
  let q = times-mono p p in times-mono q (times-mono q q)

mag : Int → Nat
mag (pos n) = n
mag (negsuc n) = suc n

negative : Nat → Int
negative zero = pos zero
negative (suc n) = negsuc n

det : Int → Int
det b = negative (sixth (mag b))

-- A mathematical nonpositive integer -n fits signed 16 bits iff n ≤ 32768.
admissible→fits : (b : Int) → mag b ≤ 5 → sixth (mag b) ≤ 32768
admissible→fits b p = trans (sixth-mono p) (bool→≤ (sixth 5) 32768 refl)

outside-overflows : {n : Nat} → 6 ≤ n → sixth n ≤ 32768 → Empty
outside-overflows low fits with ≤→bool (trans (sixth-mono low) fits)
... | ()

cap-or-more : (n : Nat) → sixth n ≤ 32768 → n ≤ 5
cap-or-more 0 _ = z≤
cap-or-more 1 _ = s≤ z≤
cap-or-more 2 _ = s≤ (s≤ z≤)
cap-or-more 3 _ = s≤ (s≤ (s≤ z≤))
cap-or-more 4 _ = s≤ (s≤ (s≤ (s≤ z≤)))
cap-or-more 5 _ = refl≤ 5
cap-or-more (suc (suc (suc (suc (suc (suc n)))))) p =
  absurd (outside-overflows (s≤ (s≤ (s≤ (s≤ (s≤ (s≤ z≤)))))) p)

fits→admissible : (b : Int) → sixth (mag b) ≤ 32768 → mag b ≤ 5
fits→admissible b = cap-or-more (mag b)

mod65536 : Nat → Nat
mod65536 n = mod-helper 0 65535 n 65535

-- These are the low 16 bits of the negated integer, in unsigned word order.
word : Nat → Nat
word n = mod65536 (65536 - mod65536 (sixth n))

decode16 : Nat → Int
decode16 w with w < 32768
... | true = pos w
... | false = negative (65536 - w)

record ExactWord (n : Nat) : Set where
  constructor evidence
  field
    width : (word n < 65536) ≡ true
    decode-encode : decode16 (word n) ≡ negative (sixth n)

exact-word : (n : Nat) → n ≤ 5 → ExactWord n
exact-word 0 p = evidence refl refl
exact-word 1 p = evidence refl refl
exact-word 2 p = evidence refl refl
exact-word 3 p = evidence refl refl
exact-word 4 p = evidence refl refl
exact-word 5 p = evidence refl refl
exact-word (suc (suc (suc (suc (suc (suc _)))))) (s≤ (s≤ (s≤ (s≤ (s≤ ())))))

encode-decode-identity : (b : Int) → mag b ≤ 5 → decode16 (word (mag b)) ≡ det b
encode-decode-identity b p = ExactWord.decode-encode (exact-word (mag b) p)

data IsNegative : Int → Set where
  isNegative : {n : Nat} → IsNegative (negsuc n)
data IsPositive : Int → Set where
  isPositive : {n : Nat} → IsPositive (pos (suc n))

sign-preservation : (n : Nat) → suc n ≤ 5 → IsNegative (decode16 (word (suc n)))
sign-preservation 0 p = isNegative
sign-preservation 1 p = isNegative
sign-preservation 2 p = isNegative
sign-preservation 3 p = isNegative
sign-preservation 4 p = isNegative
sign-preservation (suc (suc (suc (suc (suc _))))) (s≤ (s≤ (s≤ (s≤ (s≤ ())))))

scale6-exact : det (pos 6) ≡ negsuc 46655
scale6-exact = refl

scale6-word : word 6 ≡ 0x49C0
scale6-word = refl

scale6-decoded : decode16 (word 6) ≡ pos 18880
scale6-decoded = refl

scale6-exactness-fails : decode16 (word 6) ≡ det (pos 6) → Empty
scale6-exactness-fails ()

scale6-sign-flips : IsPositive (decode16 (word 6))
scale6-sign-flips = isPositive

-- The exact integer determinant changes even without a zero-scale input.
nonzero-determinant-counterexample : det (pos 2) ≡ det (pos 1) → Empty
nonzero-determinant-counterexample ()
