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
module PhotonResonance where

open import Agda.Builtin.Nat using (Nat; zero; suc; _*_)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import Agda.Builtin.Equality using (_≡_; refl)
open import ChannelWitness using
  (Matrix; mat; Empty; AdditiveEntries; integers; negI; plus; minus)

data Pair (A : Set) : Set where
  pair : A → A → Pair A

diagonal : {A : Set} → Matrix A → Pair A
diagonal (mat a b c d) = pair a d

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

module Observables {A : Set} (entries : AdditiveEntries A)
  (times : A → A → A) (one : A)
  (zero-factor : (x : A) → times x (AdditiveEntries.O entries)
                            ≡ AdditiveEntries.O entries) where
  open AdditiveEntries entries

  diag : A → A → Matrix A
  diag e f = mat e O O f

  mulM : Matrix A → Matrix A → Matrix A
  mulM (mat a b c d) (mat e f g h) =
    mat (times a e ⊕ times b g) (times a f ⊕ times b h)
        (times c e ⊕ times d g) (times c f ⊕ times d h)

  traceM : Matrix A → A
  traceM (mat a b c d) = a ⊕ d

  observe : Matrix A → Matrix A → A
  observe rho op = traceM (mulM rho op)

  diagonal-value : Pair A → A → A → A
  diagonal-value (pair a d) e f = times a e ⊕ times d f

  diagonal-trace : (rho : Matrix A) (e f : A) →
    observe rho (diag e f) ≡ diagonal-value (diagonal rho) e f
  diagonal-trace (mat a b c d) e f
    rewrite zero-factor b | zero-factor c
          | zero-right (times a e) | zero-left (times d f) = refl

  diagonal-observables-agree : {rho sigma : Matrix A} →
    diagonal rho ≡ diagonal sigma → (e f : A) →
    observe rho (diag e f) ≡ observe sigma (diag e f)
  diagonal-observables-agree {rho} {sigma} eq e f =
    trans (diagonal-trace rho e f)
      (trans (cong (λ p → diagonal-value p e f) eq)
             (sym (diagonal-trace sigma e f)))

  power : A → Nat → A
  power e zero = one
  power e (suc n) = times e (power e n)

  -- Powers of a diagonal Hamiltonian are diagonal, with entrywise powers.
  energy-moment : Matrix A → A → A → Nat → A
  energy-moment rho e f n = observe rho (diag (power e n) (power f n))

  energy-moments-agree : {rho sigma : Matrix A} →
    diagonal rho ≡ diagonal sigma → (e f : A) (n : Nat) →
    energy-moment rho e f n ≡ energy-moment sigma e f n
  energy-moments-agree eq e f n =
    diagonal-observables-agree eq (power e n) (power f n)

mulI : Int → Int → Int
mulI (pos m) (pos n) = pos (n * m)
mulI (pos m) (negsuc n) = negI (pos (suc n * m))
mulI (negsuc m) (pos n) = negI (pos (n * suc m))
mulI (negsuc m) (negsuc n) = pos (suc n * suc m)

mulI-zero-right : (x : Int) → mulI x (pos 0) ≡ pos 0
mulI-zero-right (pos m) = refl
mulI-zero-right (negsuc m) = refl

open Observables integers mulI (pos 1) mulI-zero-right

-- ChannelWitness matrices represent density matrices with denominator 2.
spectral-record-collision : diagonal plus ≡ diagonal minus
spectral-record-collision = refl

energy-moment-equality : (e f : Int) (n : Nat) →
  energy-moment plus e f n ≡ energy-moment minus e f n
energy-moment-equality =
  energy-moments-agree {rho = plus} {sigma = minus} spectral-record-collision

-- Pauli X has denominator 1. These trace numerators represent +1 and -1.
pauliX : Matrix Int
pauliX = mat (pos 0) (pos 1) (pos 1) (pos 0)

X-plus : observe plus pauliX ≡ pos 2
X-plus = refl

X-minus : observe minus pauliX ≡ negsuc 1
X-minus = refl

-- Projectors onto the superposition basis are the same two matrices.
-- Products of density and projector numerators have denominator 4.
orthogonal : mulM plus minus ≡ mat (pos 0) (pos 0) (pos 0) (pos 0)
orthogonal = refl

superposition-record : Matrix Int → Pair Int
superposition-record rho = pair (observe rho plus) (observe rho minus)

superposition-plus : superposition-record plus ≡ pair (pos 4) (pos 0)
superposition-plus = refl

superposition-minus : superposition-record minus ≡ pair (pos 0) (pos 4)
superposition-minus = refl

states-different : plus ≡ minus → Empty
states-different ()

-- No further summary of the diagonal, including a scalar resonance sum,
-- admits a decoder recovering both states.
spectral-decoder-impossibility : {R : Set} →
  (summarize : Pair Int → R) (decode : R → Matrix Int) →
  decode (summarize (diagonal plus)) ≡ plus →
  decode (summarize (diagonal minus)) ≡ minus → Empty
spectral-decoder-impossibility summarize decode plus-ok minus-ok =
  states-different
    (trans (sym plus-ok)
      (trans (cong (λ p → decode (summarize p)) spectral-record-collision)
             minus-ok))
