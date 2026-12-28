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
module SpinTensor where

open import Agda.Builtin.Nat using (Nat; zero; suc; _*_)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import Agda.Builtin.Equality using (_≡_; refl)

-- Finite computational-basis labels, not a six-spin molecular Hamiltonian.
data Spin : Set where
  up down : Spin

data SpinWord : Nat → Set where
  nil : SpinWord zero
  cons : {n : Nat} → Spin → SpinWord n → SpinWord (suc n)

flip : Spin → Spin
flip up = down
flip down = up

flip-involutive : (s : Spin) → flip (flip s) ≡ s
flip-involutive up = refl
flip-involutive down = refl

flipAll : {n : Nat} → SpinWord n → SpinWord n
flipAll nil = nil
flipAll (cons s ss) = cons (flip s) (flipAll ss)

spin-flip-involutive : {n : Nat} (ss : SpinWord n) → flipAll (flipAll ss) ≡ ss
spin-flip-involutive nil = refl
spin-flip-involutive (cons s ss)
  rewrite flip-involutive s | spin-flip-involutive ss = refl

basisSize : Nat → Nat
basisSize zero = 1
basisSize (suc n) = 2 * basisSize n

six-spin-dimension : basisSize 6 ≡ 64
six-spin-dimension = refl

correlation : Spin → Spin → Int
correlation up up = pos 1
correlation down down = pos 1
correlation up down = negsuc 0
correlation down up = negsuc 0

correlation-flip-invariant : (a b : Spin) →
  correlation (flip a) (flip b) ≡ correlation a b
correlation-flip-invariant up up = refl
correlation-flip-invariant up down = refl
correlation-flip-invariant down up = refl
correlation-flip-invariant down down = refl

-- A two-site label readout misses the second spin if only the first is read.
first : SpinWord 2 → Spin
first (cons s ss) = s

aligned anti : SpinWord 2
aligned = cons up (cons up nil)
anti = cons up (cons down nil)

single-spin-record-collision : first aligned ≡ first anti
single-spin-record-collision = refl
