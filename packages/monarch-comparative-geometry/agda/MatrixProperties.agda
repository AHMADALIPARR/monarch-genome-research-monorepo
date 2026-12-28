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
module MatrixProperties where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat)

data Empty : Set where
infix 4 _≢_
_≢_ : {A : Set} → A → A → Set
a ≢ b = a ≡ b → Empty

-- The ordered-field laws used here, supplied as evidence by the caller.
-- No real-number model is instantiated in this module.
record OrderedFieldFragment : Set₁ where
  infix 7 _*_
  infix 4 _<_
  field
    F : Set
    𝟘 𝟙 : F
    neg : F → F
    _*_ : F → F → F
    _<_ : F → F → Set
    one-left : (a : F) → 𝟙 * a ≡ a
    one-right : (a : F) → a * 𝟙 ≡ a
    minus-one-mul : (a : F) → neg 𝟙 * a ≡ neg a
    zero-left : (a : F) → 𝟘 * a ≡ 𝟘
    neg-zero : neg 𝟘 ≡ 𝟘
    negative-one : neg 𝟙 < 𝟘
    square-positive : {a : F} → a ≢ 𝟘 → 𝟘 < (a * a)
    positive-product : {a b : F} → 𝟘 < a → 𝟘 < b → 𝟘 < (a * b)
    negate-positive : {a : F} → 𝟘 < a → neg a < 𝟘
    negative-nonzero : {a : F} → a < 𝟘 → a ≢ 𝟘
    left-cancel-zero : {a v : F} → a ≢ 𝟘 → a * v ≡ 𝟘 → v ≡ 𝟘

data Axis : Set where
  t x y z : Axis

module Geometry (fieldLaws : OrderedFieldFragment) where
  open OrderedFieldFragment fieldLaws

  square : F → F
  square b = b * b

  sixth : F → F
  sixth b = square b * (square b * square b)

  record Diagonal : Set where
    constructor diag
    field dt dx dy dz : F
  open Diagonal

  G : F → Diagonal
  G b = diag (neg 𝟙) (square b) (square b) (square b)

  -- Diagonal specialization of Dᵀ g D.
  congruence : Diagonal → Diagonal → Diagonal
  congruence d g = diag (dt d * (dt g * dt d)) (dx d * (dx g * dx d))
                        (dy d * (dy g * dy d)) (dz d * (dz g * dz d))

  baseline : Diagonal
  baseline = diag (neg 𝟙) 𝟙 𝟙 𝟙

  congruence-identity : (b : F) → congruence (diag 𝟙 b b b) baseline ≡ G b
  congruence-identity b rewrite one-right (neg 𝟙) | one-left (neg 𝟙) | one-left b = refl

  entry : Diagonal → Axis → Axis → F
  entry d t t = dt d
  entry d x x = dx d
  entry d y y = dy d
  entry d z z = dz d
  entry _ _ _ = 𝟘

  metric-symmetry : (b : F) (i j : Axis) → entry (G b) i j ≡ entry (G b) j i
  metric-symmetry b t t = refl
  metric-symmetry b t x = refl
  metric-symmetry b t y = refl
  metric-symmetry b t z = refl
  metric-symmetry b x t = refl
  metric-symmetry b x x = refl
  metric-symmetry b x y = refl
  metric-symmetry b x z = refl
  metric-symmetry b y t = refl
  metric-symmetry b y x = refl
  metric-symmetry b y y = refl
  metric-symmetry b y z = refl
  metric-symmetry b z t = refl
  metric-symmetry b z x = refl
  metric-symmetry b z y = refl
  metric-symmetry b z z = refl

  -- The determinant for a diagonal matrix is the product of its entries.
  determinant : Diagonal → F
  determinant d = dt d * (dx d * (dy d * dz d))

  diagonal-determinant : (b : F) → determinant (G b) ≡ neg (sixth b)
  diagonal-determinant b = minus-one-mul (sixth b)

  zero-square : square 𝟘 ≡ 𝟘
  zero-square = zero-left 𝟘

  zero-scale-determinant : determinant (G 𝟘) ≡ 𝟘
  zero-scale-determinant rewrite diagonal-determinant 𝟘 | zero-square | zero-left (𝟘 * 𝟘)
    = neg-zero

  negative-determinant : (b : F) → b ≢ 𝟘 → determinant (G b) < 𝟘
  negative-determinant b bnz rewrite diagonal-determinant b =
    let p = square-positive bnz in negate-positive (positive-product p (positive-product p p))

  nonzero-determinant : (b : F) → b ≢ 𝟘 → determinant (G b) ≢ 𝟘
  nonzero-determinant b bnz = negative-nonzero (negative-determinant b bnz)

  -- The spectrum of a diagonal matrix is its coordinate-axis eigenvalues.
  -- Classify each eigenvalue by its own sign; the determinant is not used.
  data Sign : Set where positive negative nil : Sign
  data HasSign : F → Sign → Set where
    pos : {v : F} → 𝟘 < v → HasSign v positive
    negs : {v : F} → v < 𝟘 → HasSign v negative
    zs : {v : F} → v ≡ 𝟘 → HasSign v nil

  record Spectrum (d : Diagonal) (a b c e : Sign) : Set where
    constructor signs
    field
      st : HasSign (dt d) a
      sx : HasSign (dx d) b
      sy : HasSign (dy d) c
      sz : HasSign (dz d) e

  signature-preservation : (b : F) → b ≢ 𝟘 → Spectrum (G b) negative positive positive positive
  signature-preservation b bnz =
    let p = pos (square-positive bnz) in signs (negs negative-one) p p p

  zero-scale-spectrum : Spectrum (G 𝟘) negative nil nil nil
  zero-scale-spectrum = signs (negs negative-one) (zs zero-square) (zs zero-square) (zs zero-square)

  infixr 5 _∙_
  data SignList : Set where
    end : SignList
    _∙_ : Sign → SignList → SignList

  label : {d : Diagonal} {a b c e : Sign} → Spectrum d a b c e → SignList
  label {a = a} {b} {c} {e} _ = a ∙ b ∙ c ∙ e ∙ end

  record Inertia : Set where
    constructor inertia
    field positive-count negative-count zero-count : Nat
  open Inertia
  open import Agda.Builtin.Nat using (suc; _+_)

  count : SignList → Inertia
  count end = inertia 0 0 0
  count (positive ∙ ss) with count ss
  ... | inertia p n u = inertia (suc p) n u
  count (negative ∙ ss) with count ss
  ... | inertia p n u = inertia p (suc n) u
  count (nil ∙ ss) with count ss
  ... | inertia p n u = inertia p n (suc u)

  nonzero-inertia : (b : F) (bnz : b ≢ 𝟘) →
    count (label (signature-preservation b bnz)) ≡ inertia 3 1 0
  nonzero-inertia b bnz = refl

  diagonal-rank : Inertia → Nat
  diagonal-rank i = positive-count i + negative-count i

  zero-scale-rank : diagonal-rank (count (label zero-scale-spectrum)) ≡ 1
  zero-scale-rank = refl

  record Vec : Set where
    constructor vec
    field vt vx vy vz : F

  apply : Diagonal → Vec → Vec
  apply d (vec a b c e) = vec (dt d * a) (dx d * b) (dy d * c) (dz d * e)

  zero-vec : Vec
  zero-vec = vec 𝟘 𝟘 𝟘 𝟘

  cong : {A B : Set} (f : A → B) {a b : A} → a ≡ b → f a ≡ f b
  cong f refl = refl

  spatial-nonzero : (b : F) → b ≢ 𝟘 → square b ≢ 𝟘
  spatial-nonzero b bnz h with square-positive bnz
  ... | p rewrite h = negative-nonzero p refl

  nondegeneracy-conditional : (b : F) → b ≢ 𝟘 →
    (v : Vec) → apply (G b) v ≡ zero-vec → v ≡ zero-vec
  nondegeneracy-conditional b bnz (vec a c d e) h
    rewrite left-cancel-zero (negative-nonzero negative-one) (cong Vec.vt h)
          | left-cancel-zero (spatial-nonzero b bnz) (cong Vec.vx h)
          | left-cancel-zero (spatial-nonzero b bnz) (cong Vec.vy h)
          | left-cancel-zero (spatial-nonzero b bnz) (cong Vec.vz h) = refl

  -- A nonzero kernel vector at B = 0; the spatial eigenvalue vanishes.
  zero-scale-witness : apply (G 𝟘) (vec 𝟘 (neg 𝟙) 𝟘 𝟘) ≡ zero-vec
  zero-scale-witness rewrite minus-one-mul 𝟘 | neg-zero | zero-square
    | zero-left (neg 𝟙) | zero-left 𝟘 = refl

  witness-nonzero : vec 𝟘 (neg 𝟙) 𝟘 𝟘 ≢ zero-vec
  witness-nonzero h = negative-nonzero negative-one (cong Vec.vx h)
