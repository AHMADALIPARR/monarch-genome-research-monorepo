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
module ConformalElimination where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.Int using (Int; pos; negsuc)

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

record ScalarAdditive (A : Set) : Set where
  infixl 6 _⊕_
  field
    O : A
    _⊕_ : A → A → A
    neg : A → A
    assoc : (a b c : A) → (a ⊕ b) ⊕ c ≡ a ⊕ (b ⊕ c)
    comm : (a b : A) → a ⊕ b ≡ b ⊕ a
    zero-left : (a : A) → O ⊕ a ≡ a
    zero-right : (a : A) → a ⊕ O ≡ a
    cancel : (a : A) → a ⊕ neg a ≡ O
    neg-add : (a b : A) → neg (a ⊕ b) ≡ neg a ⊕ neg b

module Eliminate {A V : Set} (ops : ScalarAdditive A)
  (zeroV : V) (_+V_ : V → V → V) (pair : V → V → A) (D : V → V) where
  open ScalarAdditive ops

  record Laws : Set where
    field
      vector-right-zero : (x : V) → x +V zeroV ≡ x
      D-add : (x y : V) → D (x +V y) ≡ D x +V D y
      D-zero : D zeroV ≡ zeroV
      pair-left-add : (x y z : V) → pair (x +V y) z ≡ pair x z ⊕ pair y z
      pair-right-add : (x y z : V) → pair x (y +V z) ≡ pair x y ⊕ pair x z
      pair-zero : (x : V) → pair x zeroV ≡ O
      D-symmetric : (x y : V) → pair (D x) y ≡ pair (D y) x

  module Proof (laws : Laws) where
    open Laws laws

    -- Q is twice the energy. h is the source (mu*g for static elimination).
    Q : A → V → V → A
    Q offset h b =
      offset ⊕ (pair (D b) b ⊕ neg (pair h b ⊕ pair h b))

    relaxed : A → V → V → A
    relaxed offset h x = offset ⊕ neg (pair h x)

    shuffle : (a b c d : A) → (a ⊕ b) ⊕ (c ⊕ d) ≡ (a ⊕ c) ⊕ (b ⊕ d)
    shuffle a b c d =
      trans (assoc a b (c ⊕ d))
        (trans (cong (a ⊕_)
          (trans (sym (assoc b c d))
            (trans (cong (_⊕ d) (comm b c)) (assoc c b d))))
          (sym (assoc a c (b ⊕ d))))

    quadratic-expand : (x v : V) →
      pair (D (x +V v)) (x +V v) ≡
        (pair (D x) x ⊕ (pair (D x) v ⊕ pair (D x) v)) ⊕ pair (D v) v
    quadratic-expand x v
      rewrite D-add x v | pair-left-add (D x) (D v) (x +V v)
            | pair-right-add (D x) x v | pair-right-add (D v) x v
            | D-symmetric v x =
      trans (sym (assoc (pair (D x) x ⊕ pair (D x) v) (pair (D x) v) (pair (D v) v)))
            (cong (_⊕ pair (D v) v) (assoc (pair (D x) x) (pair (D x) v) (pair (D x) v)))

    double-pair : (h x v : V) →
      pair h (x +V v) ⊕ pair h (x +V v) ≡
      pair h x ⊕ (pair h x ⊕ (pair h v ⊕ pair h v))
    double-pair h x v rewrite pair-right-add h x v =
      trans (shuffle (pair h x) (pair h v) (pair h x) (pair h v))
        (assoc (pair h x) (pair h x) (pair h v ⊕ pair h v))

    cancel-cross : (d w f : A) →
      (w ⊕ f) ⊕ neg (d ⊕ w) ≡ neg d ⊕ f
    cancel-cross d w f
      rewrite neg-add d w | comm (neg d) (neg w)
            | shuffle w f (neg w) (neg d) | cancel w
            | zero-left (f ⊕ neg d) = comm f (neg d)

    quadratic-energy-completion : (offset : A) (h x v : V) →
      D x ≡ h → Q offset h (x +V v) ≡ relaxed offset h x ⊕ pair (D v) v
    quadratic-energy-completion offset h x v stationary
      rewrite quadratic-expand x v | double-pair h x v | stationary
            | cancel-cross (pair h x) (pair h x ⊕ (pair h v ⊕ pair h v)) (pair (D v) v) =
      sym (assoc offset (neg (pair h x)) (pair (D v) v))

    relaxed-energy-identity : (offset : A) (h x : V) →
      D x ≡ h → Q offset h x ≡ relaxed offset h x
    relaxed-energy-identity offset h x stationary =
      trans (sym (cong (Q offset h) (vector-right-zero x)))
        (trans (quadratic-energy-completion offset h x zeroV stationary)
          (trans (cong (relaxed offset h x ⊕_) (pair-zero (D zeroV)))
                 (zero-right (relaxed offset h x))))

    neg-is-zero : neg O ≡ O
    neg-is-zero = trans (sym (zero-left (neg O))) (cancel O)

    frozen-energy : (offset : A) (h : V) → Q offset h zeroV ≡ offset
    frozen-energy offset h
      rewrite pair-zero (D zeroV) | pair-zero h | zero-left O
            | neg-is-zero | zero-left O | zero-right offset = refl
    module Ordered (_≤_ : A → A → Set)
      (D-nonnegative : (v : V) → O ≤ pair (D v) v)
      (adding-nonnegative : (a d : A) → O ≤ d → a ≤ (a ⊕ d))
      (subtracting-nonnegative : (a d : A) → O ≤ d → (a ⊕ neg d) ≤ a) where

      relaxed-minimal : (offset : A) (h x v : V) → D x ≡ h →
        relaxed offset h x ≤ Q offset h (x +V v)
      relaxed-minimal offset h x v stationary =
        let d = pair (D v) v
            a = relaxed offset h x
        in rewrite-right a (a ⊕ d) (Q offset h (x +V v))
             (sym (quadratic-energy-completion offset h x v stationary))
             (adding-nonnegative a d (D-nonnegative v))
        where
          rewrite-right : (a b c : A) → b ≡ c → a ≤ b → a ≤ c
          rewrite-right a b c refl proof = proof

      -- The affine-difference witness makes the perturbation form apply
      -- to every admissible b, not just to a list of trial increments.
      relaxed-minimizes : (offset : A) (h x b v : V) → D x ≡ h →
        x +V v ≡ b → relaxed offset h x ≤ Q offset h b
      relaxed-minimizes offset h x b v stationary refl =
        relaxed-minimal offset h x v stationary

      frozen-relaxed-ordering : (offset : A) (h x : V) → D x ≡ h →
        relaxed offset h x ≤ offset
      frozen-relaxed-ordering offset h x stationary =
        subtracting-nonnegative offset (pair h x) (transport (D-nonnegative x))
        where
          transport : O ≤ pair (D x) x → O ≤ pair h x
          transport proof rewrite stationary = proof

    -- Holding the background fixed, take offset = <u,A u> and source u
    -- = -C†u. solve is the assumed Dirichlet inverse on the chosen space.
    module Schur {U : Set} (frozen : U → A) (source : U → V)
      (solve : V → V) (right-inverse : (h : V) → D (solve h) ≡ h) where

      schur-complement-identity : (u : U) →
        Q (frozen u) (source u) (solve (source u)) ≡
        frozen u ⊕ neg (pair (source u) (solve (source u)))
      schur-complement-identity u =
        relaxed-energy-identity (frozen u) (source u) (solve (source u)) (right-inverse (source u))

-- Exact witness A=1, C=2, D=2, fixed perturbation u=1.
neg : Int → Int
neg (pos zero) = pos zero
neg (pos (suc n)) = negsuc n
neg (negsuc n) = pos (suc n)

diff : Nat → Nat → Int
diff m zero = pos m
diff zero (suc n) = negsuc n
diff (suc m) (suc n) = diff m n

infixl 6 _⊕_ _⊖_
infixl 7 _·_

_⊕_ : Int → Int → Int
pos m ⊕ pos n = pos (m + n)
pos m ⊕ negsuc n = diff m (suc n)
negsuc m ⊕ pos n = diff n (suc m)
negsuc m ⊕ negsuc n = negsuc (suc (m + n))

_⊖_ : Int → Int → Int
a ⊖ b = a ⊕ neg b

_·_ : Int → Int → Int
pos m · pos n = pos (n * m)
pos m · negsuc n = neg (pos (suc n * m))
negsuc m · pos n = neg (pos (n * suc m))
negsuc m · negsuc n = pos (suc n * suc m)

example : Int → Int → Int
example u v = (u · u) ⊕ ((pos 4 · (u · v)) ⊕ (pos 2 · (v · v)))

frozen-witness : example (pos 1) (pos 0) ≡ pos 1
frozen-witness = refl

hidden-instability-witness : example (pos 1) (negsuc 0) ≡ negsuc 0
hidden-instability-witness = refl
