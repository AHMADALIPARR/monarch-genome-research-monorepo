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
module CylindricalGeometry where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; _*_)

data Empty : Set where

cong : {A B : Set} {a b : A} → (f : A → B) → a ≡ b → f a ≡ f b
cong f refl = refl

sym : {A : Set} {a b : A} → a ≡ b → b ≡ a
sym refl = refl

trans : {A : Set} {a b c : A} → a ≡ b → b ≡ c → a ≡ c
trans refl q = q

record ScalarLaws (A : Set) : Set where
  infixl 7 _·_
  field
    O one : A
    _·_ : A → A → A
    neg : A → A
    assoc : (a b c : A) → (a · b) · c ≡ a · (b · c)
    comm : (a b : A) → a · b ≡ b · a
    left-one : (a : A) → one · a ≡ a
    right-one : (a : A) → a · one ≡ a
    right-zero : (a : A) → a · O ≡ O
    neg-left : (a b : A) → neg a · b ≡ neg (a · b)
    neg-neg : (a : A) → neg (neg a) ≡ a
    neg-zero : neg O ≡ O
    product-nonzero : (a b : A) →
      (a ≡ O → Empty) → (b ≡ O → Empty) → a · b ≡ O → Empty

record Diagonal (A : Set) : Set where
  constructor diag
  field tt rr zz pp : A

module Geometry {A : Set} (ops : ScalarLaws A) where
  open ScalarLaws ops

  sq cube : A → A
  sq x = x · x
  cube x = sq x · x

  shuffle : (a b c d : A) → (a · b) · (c · d) ≡ (a · c) · (b · d)
  shuffle a b c d =
    trans (assoc a b (c · d))
      (trans (cong (a ·_)
        (trans (sym (assoc b c d))
          (trans (cong (_· d) (comm b c)) (assoc c b d))))
        (sym (assoc a c (b · d))))

  square-product : (x y : A) → sq (x · y) ≡ sq x · sq y
  square-product x y = shuffle x y x y

  -- L=e^Phi, A_r=e^Lambda, B=axial scale, C=circumferential scale.
  metric : A → A → A → A → Diagonal A
  metric L Ar B C = diag (neg (sq L)) (sq Ar) (sq B) (sq C)

  determinant : Diagonal A → A
  determinant (diag t r z p) = ((t · r) · z) · p

  -- Densities on a constant-t slice, in the positive-scale chart.
  spatial-volume : A → A → A → A
  spatial-volume Ar B C = (Ar · B) · C

  lateral-area : A → A → A
  lateral-area B C = B · C

  circumference : A → A → A
  circumference full-angle C = full-angle · C

  lateral-area-per-z : A → A → A → A
  lateral-area-per-z full-angle B C = full-angle · lateral-area B C

  determinant-identity : (L Ar B C : A) →
    determinant (metric L Ar B C) ≡ neg (sq (L · spatial-volume Ar B C))
  determinant-identity L Ar B C
    rewrite neg-left (sq L) (sq Ar)
          | neg-left (sq L · sq Ar) (sq B)
          | neg-left ((sq L · sq Ar) · sq B) (sq C)
          | square-product L (spatial-volume Ar B C)
          | square-product (Ar · B) C | square-product Ar B
          | sym (assoc (sq L) ((sq Ar · sq B)) (sq C))
          | sym (assoc (sq L) (sq Ar) (sq B)) = refl

  nonzero-neg : (a : A) → (a ≡ O → Empty) → neg a ≡ O → Empty
  nonzero-neg a nz eq =
    nz (trans (sym (neg-neg a)) (trans (cong neg eq) neg-zero))

  determinant-nonzero : (L Ar B C : A) →
    (L ≡ O → Empty) → (Ar ≡ O → Empty) →
    (B ≡ O → Empty) → (C ≡ O → Empty) →
    determinant (metric L Ar B C) ≡ O → Empty
  determinant-nonzero L Ar B C nL nA nB nC eq
    rewrite determinant-identity L Ar B C =
    let v = spatial-volume Ar B C
        nv = product-nonzero (Ar · B) C (product-nonzero Ar B nA nB) nC
        n = product-nonzero L v nL nv
    in nonzero-neg (sq (L · v)) (product-nonzero (L · v) (L · v) n n) eq

  conformal : A → A → A → Diagonal A
  conformal L B rho = metric L B B (B · rho)

  spatial-volume-cubic : (B rho : A) →
    spatial-volume B B (B · rho) ≡ cube B · rho
  spatial-volume-cubic B rho = sym (assoc (sq B) B rho)

  lateral-area-quadratic : (angle B rho : A) →
    lateral-area-per-z angle B (B · rho) ≡ angle · (sq B · rho)
  lateral-area-quadratic angle B rho =
    cong (angle ·_) (sym (assoc B B rho))

  off-axis-nondegeneracy : (L B rho : A) →
    (L ≡ O → Empty) → (B ≡ O → Empty) → (rho ≡ O → Empty) →
    determinant (conformal L B rho) ≡ O → Empty
  off-axis-nondegeneracy L B rho nL nB nR =
    determinant-nonzero L B B (B · rho) nL nB nB (product-nonzero B rho nB nR)

  axis-chart-determinant : (L B : A) → determinant (conformal L B O) ≡ O
  axis-chart-determinant L B rewrite right-zero B | right-zero O
    | right-zero (((neg (sq L)) · sq B) · sq B) = refl

  -- J is the derivative of t'=L t, rho'=B rho, z'=B z, phi'=phi.
  -- Constancy matters; the formula for J changes if L or B varies.
  pullback : Diagonal A → Diagonal A → Diagonal A
  pullback (diag dt dr dz dp) (diag t r z p) =
    diag (t · sq dt) (r · sq dr) (z · sq dz) (p · sq dp)

  flat-cylindrical : A → Diagonal A
  flat-cylindrical rho = diag (neg one) one one (sq rho)

  constant-coordinate-pullback : (L B rho : A) →
    pullback (diag L B B one) (flat-cylindrical (B · rho)) ≡ conformal L B rho
  constant-coordinate-pullback L B rho
    rewrite neg-left one (sq L) | left-one (sq L) | left-one (sq B)
          | right-one one | right-one (sq (B · rho)) = refl

  inverse-scaling : (B inverse x : A) → B · inverse ≡ one →
    inverse · (B · x) ≡ x
  inverse-scaling B inverse x inv
    rewrite sym (assoc inverse B x) | comm inverse B | inv | left-one x = refl

-- Concrete scale check, not a curvature computation.
b4-area : 4 * 4 ≡ 16
b4-area = refl

b4-volume : (4 * 4) * 4 ≡ 64
b4-volume = refl
