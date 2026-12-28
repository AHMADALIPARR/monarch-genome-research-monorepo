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
module BinaryInvariant where
open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Equality using (_≡_; refl)

data Bit : Set where
  O I : Bit

xor : Bit → Bit → Bit
xor O b = b
xor I O = I
xor I I = O

cancel : (x k : Bit) → xor (xor x k) k ≡ x
cancel O O = refl
cancel O I = refl
cancel I O = refl
cancel I I = refl

data Bits : Nat → Set where
  [] : Bits zero
  _∷_ : {n : Nat} → Bit → Bits n → Bits (suc n)

xorBits : {n : Nat} → Bits n → Bits n → Bits n
xorBits [] [] = []
xorBits (x ∷ xs) (k ∷ ks) = xor x k ∷ xorBits xs ks

cancelBits : {n : Nat} → (xs ks : Bits n) → xorBits (xorBits xs ks) ks ≡ xs
cancelBits [] [] = refl
cancelBits (x ∷ xs) (k ∷ ks) rewrite cancel x k | cancelBits xs ks = refl
