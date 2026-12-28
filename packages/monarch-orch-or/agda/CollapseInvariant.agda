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
module CollapseInvariant where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)

-- Finite quadratic energy, with G/2 absorbed into each kernel weight.
-- The assumptions are algebraic; this does not formalize the continuum kernel.
record Scalar (A : Set) : Set where
  field
    O : A
    add mul sub : A → A → A
    neg : A → A
    self-sub : (a : A) → sub a a ≡ O
    reverse-sub : (a b : A) → sub b a ≡ neg (sub a b)
    both-neg : (a b : A) → mul (neg a) (neg b) ≡ mul a b
    zero-times : (a : A) → mul O a ≡ O
    times-zero : (a : A) → mul a O ≡ O
    zero-add : add O O ≡ O

module Finite {A : Set} (laws : Scalar A) where
  open Scalar laws

  record SitePair : Set where
    constructor sample
    field weight ai bi aj bj : A

  term : SitePair → A
  term (sample k a b c d) = mul k (mul (sub a b) (sub c d))

  swap : SitePair → SitePair
  swap (sample k a b c d) = sample k b a d c

  identical : A → A → A → SitePair
  identical k a c = sample k a a c c

  swap-term : (p : SitePair) → term (swap p) ≡ term p
  swap-term (sample k a b c d)
    rewrite reverse-sub a b | reverse-sub c d
          | both-neg (sub a b) (sub c d) = refl

  identical-term : (k a c : A) → term (identical k a c) ≡ O
  identical-term k a c
    rewrite self-sub a | self-sub c | zero-times O | times-zero k = refl

  energy : List SitePair → A
  energy [] = O
  energy (p ∷ ps) = add (term p) (energy ps)

  swap-all : List SitePair → List SitePair
  swap-all [] = []
  swap-all (p ∷ ps) = swap p ∷ swap-all ps

  same-all : List SitePair → List SitePair
  same-all [] = []
  same-all (sample k a b c d ∷ ps) = identical k a c ∷ same-all ps

  branch-swap-invariant : (ps : List SitePair) → energy (swap-all ps) ≡ energy ps
  branch-swap-invariant [] = refl
  branch-swap-invariant (p ∷ ps)
    rewrite swap-term p | branch-swap-invariant ps = refl

  identical-branches-zero : (ps : List SitePair) → energy (same-all ps) ≡ O
  identical-branches-zero [] = refl
  identical-branches-zero (sample k a b c d ∷ ps)
    rewrite identical-term k a c | identical-branches-zero ps = zero-add

-- If observations depend only on the sum, its two summands are not identified.
plus-zero : (r : Nat) → r + 0 ≡ r
plus-zero zero = refl
plus-zero (suc r) rewrite plus-zero r = refl

rate-split-ambiguity : (r : Nat) → r + 0 ≡ 0 + r
rate-split-ambiguity r = plus-zero r
