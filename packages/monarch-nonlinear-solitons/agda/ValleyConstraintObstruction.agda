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
module ValleyConstraintObstruction where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (negsuc)
open import Agda.Builtin.List using ([])
open import VacuumIdentifiability using
  (Expr; const; lit; phi; y; ell; mu; alpha; v; gap; sq; norm; D;
   disordered; coherent; at-endpoint; replace; _+E_; _-E_; _*E_)

data Empty : Set where

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

record ScalarLaws (A : Set) : Set where
  infixl 6 _⊕_
  infixl 7 _·_
  field
    zero : A
    _⊕_ _·_ : A → A → A
    assoc* : (a b c : A) → (a · b) · c ≡ a · (b · c)
    distR : (a b c : A) → (a ⊕ b) · c ≡ a · c ⊕ b · c
    cancelAdd : (a b g : A) → a ⊕ g ≡ b ⊕ g → a ≡ b
    noZeroFactor : (a b : A) → (b ≡ zero → Empty) → a · b ≡ zero → a ≡ zero
    cancelScale : (a x y : A) → (a ≡ zero → Empty) → a · x ≡ a · y → x ≡ y

module Obstruction {A : Set} (laws : ScalarLaws A) where
  open ScalarLaws laws

  -- Input from the constant-coefficient B equation on the proposed valley:
  -- K_B (B - 1) + gamma*phi = 0 after applying the asymptotic conditions.
  -- Along B - 1 = alpha*phi^2, c = K_B*alpha, with c nonzero.
  residual : A → A → A → A
  residual c gamma x = c · (x · x) ⊕ gamma · x

  factor : (c gamma x : A) → residual c gamma x ≡ (c · x ⊕ gamma) · x
  factor c gamma x rewrite distR (c · x) gamma x | assoc* c x x = refl

  cancel-amplitude : (c gamma x : A) → (x ≡ zero → Empty) →
    residual c gamma x ≡ zero → c · x ⊕ gamma ≡ zero
  cancel-amplitude c gamma x nx rx =
    noZeroFactor (c · x ⊕ gamma) x nx (trans (sym (factor c gamma x)) rx)

  at-most-one-nonzero-root : (c gamma x y : A) →
    (c ≡ zero → Empty) → (x ≡ zero → Empty) → (y ≡ zero → Empty) →
    residual c gamma x ≡ zero → residual c gamma y ≡ zero → x ≡ y
  at-most-one-nonzero-root c gamma x y nc nx ny rx ry =
    cancelScale c x y nc
      (cancelAdd (c · x) (c · y) gamma
        (trans (cancel-amplitude c gamma x nx rx)
               (sym (cancel-amplitude c gamma y ny ry))))

  valley-obstruction : (c gamma x y : A) →
    (c ≡ zero → Empty) → (x ≡ zero → Empty) → (y ≡ zero → Empty) →
    (x ≡ y → Empty) →
    residual c gamma x ≡ zero → residual c gamma y ≡ zero → Empty
  valley-obstruction c gamma x y nc nx ny distinct rx ry =
    distinct (at-most-one-nonzero-root c gamma x y nc nx ny rx ry)

-- Positive control, kept separate from the original potential4.
-- Multiplication by 4 clears denominators; determinant checks are for
-- the Hessian of 4V, so its determinant is 16 times det Hess(V).
positive4 : Expr
positive4 = ell *E sq phi *E sq (sq phi -E sq v) +E const 2 *E mu *E sq gap

minus-coherent : Expr → Expr
minus-coherent = replace (at-endpoint (lit (negsuc 0) *E v) (alpha *E sq v))

vacuum-zero : norm (disordered positive4) ≡ []
vacuum-zero = refl
vacuum-plus : norm (coherent positive4) ≡ []
vacuum-plus = refl
vacuum-minus : norm (minus-coherent positive4) ≡ []
vacuum-minus = refl

record BothZero (endpt : Expr → Expr) : Set where
  constructor stationary
  field
    phi-zero : norm (endpt (D 0 positive4)) ≡ []
    B-zero : norm (endpt (D 1 positive4)) ≡ []

stationary-zero : BothZero disordered
stationary-zero = stationary refl refl
stationary-plus : BothZero coherent
stationary-plus = stationary refl refl
stationary-minus : BothZero minus-coherent
stationary-minus = stationary refl refl

leading : Expr
leading = D 0 (D 0 positive4)

hessian-det : Expr
hessian-det = leading *E D 1 (D 1 positive4) -E D 1 (D 0 positive4) *E D 0 (D 1 positive4)

mixed-derivatives : norm (D 1 (D 0 positive4)) ≡ norm (D 0 (D 1 positive4))
mixed-derivatives = refl

leading-zero : norm (disordered leading) ≡ norm (const 2 *E ell *E sq (sq v))
leading-zero = refl
leading-plus :
  norm (coherent leading) ≡
  norm (const 8 *E ell *E sq (sq v) +E const 16 *E mu *E sq alpha *E sq v)
leading-plus = refl
leading-minus : norm (minus-coherent leading) ≡ norm (coherent leading)
leading-minus = refl

det-zero : norm (disordered hessian-det) ≡ norm (const 8 *E ell *E mu *E sq (sq v))
det-zero = refl
det-plus : norm (coherent hessian-det) ≡ norm (const 32 *E ell *E mu *E sq (sq v))
det-plus = refl
det-minus : norm (minus-coherent hessian-det) ≡ norm (coherent hessian-det)
det-minus = refl
