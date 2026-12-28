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
module Invariants where
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.Equality using (_≡_; refl)

cong : {A B : Set} (f : A → B) {x y : A} → x ≡ y → f x ≡ f y
cong f refl = refl
sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl
trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

plus-zero : (n : Nat) → n + zero ≡ n
plus-zero zero = refl
plus-zero (suc n) = cong suc (plus-zero n)
plus-suc : (m n : Nat) → m + suc n ≡ suc (m + n)
plus-suc zero n = refl
plus-suc (suc m) n = cong suc (plus-suc m n)

swap-total : (m n : Nat) → m + n ≡ n + m
swap-total zero n = sym (plus-zero n)
swap-total (suc m) n = trans (cong suc (swap-total m n)) (sym (plus-suc n m))

assoc-total : (m n k : Nat) → (m + n) + k ≡ m + (n + k)
assoc-total zero n k = refl
assoc-total (suc m) n k = cong suc (assoc-total m n k)

-- A signed exponent is represented by a pair of natural numbers.
record Exp : Set where
  constructor exp
  field up down : Nat
open Exp

addE : Exp → Exp → Exp
addE a b = exp (up a + up b) (down a + down b)

SameE : Exp → Exp → Set
SameE a b = up a + down b ≡ up b + down a

record Dim : Set where
  constructor dim
  field mass len time : Exp
open Dim

mulD : Dim → Dim → Dim
mulD a b = dim (addE (mass a) (mass b)) (addE (len a) (len b)) (addE (time a) (time b))

record SameD (a b : Dim) : Set where
  constructor sameD
  field
    mass-eq : SameE (mass a) (mass b)
    len-eq : SameE (len a) (len b)
    time-eq : SameE (time a) (time b)

energy pressure volume : Dim
energy = dim (exp 1 0) (exp 2 0) (exp 0 2)
pressure = dim (exp 1 0) (exp 0 1) (exp 0 2)
volume = dim (exp 0 0) (exp 3 0) (exp 0 0)

pressure-volume : SameD (mulD pressure volume) energy
pressure-volume = sameD refl refl refl

-- This is an evidence workflow invariant, not a proof that a real observation is true.
data Status : Set where
  catalog candidate empirical : Status

record Observation : Set where
  constructor observation
  field source-id page : Nat

record Review (o : Observation) : Set where
  constructor review
  field review-id : Nat

data Claim : Status → Set where
  catalog-entry : Nat → Claim catalog
  proposed-law : Nat → Claim candidate
  observed : (o : Observation) → Review o → Claim empirical

record Evidence : Set where
  constructor evidence
  field obs : Observation
        assessment : Review obs

empirical-evidence : Claim empirical → Evidence
empirical-evidence (observed o r) = evidence o r
