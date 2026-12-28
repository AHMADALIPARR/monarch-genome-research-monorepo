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
module NoiseBoundedReconstruction where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (negsuc)
open import VacuumIdentifiability using (Expr; Poly; norm; var; const; lit; _+E_; _-E_; _*E_)

data Triple (A : Set) : Set where
  triple : A → A → A → Triple A

V : Set
V = Triple Expr

normal : V → Triple Poly
normal (triple x y z) = triple (norm x) (norm y) (norm z)

twice : V → V
twice (triple x y z) = triple (const 2 *E x) (const 2 *E y) (const 2 *E z)

infixl 5 _+V_ _-V_
_+V_ _-V_ : V → V → V
triple a b c +V triple x y z = triple (a +E x) (b +E y) (c +E z)
triple a b c -V triple x y z = triple (a -E x) (b -E y) (c -E z)

measure : Expr → V → V
measure e (triple x y z) =
  triple x (const 6 *E x +E (const 1 +E e) *E y +E (const 1 -E e) *E z) (y -E z)

decode2 : Expr → V → V
decode2 e (triple p q d) =
  triple (const 2 *E p)
         (q -E const 6 *E p +E (const 1 -E e) *E d)
         (q -E const 6 *E p -E (const 1 +E e) *E d)

determinant : Expr → Expr
determinant e = (const 1 +E e) *E lit (negsuc 0) -E (const 1 -E e) *E const 1

eps : Expr
eps = var 0

x err : V
x = triple (var 1) (var 2) (var 3)
err = triple (var 4) (var 5) (var 6)

augmented-determinant-invariance :
  norm (determinant eps) ≡ norm (lit (negsuc 1))
augmented-determinant-invariance = refl

decoder-left-inverse : normal (decode2 eps (measure eps x)) ≡ normal (twice x)
decoder-left-inverse = refl

decoder-right-inverse : normal (measure eps (decode2 eps x)) ≡ normal (twice x)
decoder-right-inverse = refl

noise-linearity :
  normal (decode2 eps (measure eps x +V err) -V twice x) ≡ normal (decode2 eps err)
noise-linearity = refl

-- Saturating signed input errors of unit size. The applicable row
-- depends on the sign of epsilon; these two identities use no ordering.
row2 row3 : V → Expr
row2 (triple _ y _) = y
row3 (triple _ _ z) = z

negative-eps-extremizer :
  norm (row2 (decode2 eps (triple (lit (negsuc 0)) (const 1) (const 1)))) ≡ norm (const 8 -E eps)
negative-eps-extremizer = refl

positive-eps-extremizer :
  norm (row3 (decode2 eps (triple (lit (negsuc 0)) (const 1) (lit (negsuc 0))))) ≡ norm (const 8 +E eps)
positive-eps-extremizer = refl

-- The upper bound is a separate ordered-scalar proof. The hypotheses
-- below expose the absolute-value and monotonicity laws it needs.
record Bounds (A : Set) : Set₁ where
  infix 4 _≤_
  infixl 6 _⊕_
  infixl 7 _·_
  field
    O one two six eight : A
    _≤_ : A → A → Set
    _⊕_ _·_ : A → A → A
    neg abs : A → A
    le-trans : {a b c : A} → a ≤ b → b ≤ c → a ≤ c
    le-refl : (a : A) → a ≤ a
    add-mono : {a b c d : A} → a ≤ b → c ≤ d → a ⊕ c ≤ b ⊕ d
    mul-left-mono : (a : A) {b c : A} → O ≤ a → b ≤ c → a · b ≤ a · c
    mul-right-mono : (c : A) {a b : A} → O ≤ c → a ≤ b → a · c ≤ b · c
    abs-NN : (a : A) → O ≤ abs a
    abs-opp : (a : A) → abs (neg a) ≡ abs a
    abs-one : abs one ≡ one
    abs-two : abs two ≡ two
    abs-six : abs six ≡ six
    abs-add : (a b : A) → abs (a ⊕ b) ≤ abs a ⊕ abs b
    abs-mul : (a b : A) → abs (a · b) ≡ abs a · abs b
    dist : (a b c : A) → (a ⊕ b) · c ≡ a · c ⊕ b · c
    one-more : (e : A) → (six ⊕ one) ⊕ (one ⊕ e) ≡ eight ⊕ e
    two≤eight : two ≤ eight
    right-enlarge : (a b : A) → O ≤ b → a ≤ a ⊕ b

module ErrorBound {A : Set} (laws : Bounds A) where
  open Bounds laws

  replace-right : {a b c : A} → b ≡ c → a ≤ b → a ≤ c
  replace-right refl q = q

  product-bound : (w e delta : A) → abs e ≤ delta → abs (w · e) ≤ abs w · delta
  product-bound w e delta bound rewrite abs-mul w e = mul-left-mono (abs w) (abs-NN w) bound

  row : A → A → A → A → A → A → A
  row a b c x y z = (a · x ⊕ b · y) ⊕ c · z

  row-bound : (a b c x y z delta : A) →
    abs x ≤ delta → abs y ≤ delta → abs z ≤ delta →
    abs (row a b c x y z) ≤ ((abs a ⊕ abs b) ⊕ abs c) · delta
  row-bound a b c x y z delta bx by bz
    rewrite dist (abs a ⊕ abs b) (abs c) delta | dist (abs a) (abs b) delta =
    le-trans (abs-add (a · x ⊕ b · y) (c · z))
      (add-mono
        (le-trans (abs-add (a · x) (b · y))
          (add-mono (product-bound a x delta bx) (product-bound b y delta by)))
        (product-bound c z delta bz))

  limit : A → A
  limit e = eight ⊕ abs e

  plus-weight : (e : A) → abs (neg (one ⊕ e)) ≤ one ⊕ abs e
  plus-weight e rewrite abs-opp (one ⊕ e) =
    replace-right (one-abs-sum e) (abs-add one e)
    where
      one-abs-sum : (e : A) → abs one ⊕ abs e ≡ one ⊕ abs e
      one-abs-sum e rewrite abs-one = refl

  minus-weight : (e : A) → abs (one ⊕ neg e) ≤ one ⊕ abs e
  minus-weight e = replace-right (cong-pair e) (abs-add one (neg e))
    where
      cong-pair : (e : A) → abs one ⊕ abs (neg e) ≡ one ⊕ abs e
      cong-pair e rewrite abs-one | abs-opp e = refl

  weights : (w e : A) → abs w ≤ one ⊕ abs e → (abs (neg six) ⊕ abs one) ⊕ abs w ≤ limit e
  weights w e cap rewrite abs-opp six | abs-six | abs-one =
    replace-right (one-more (abs e)) (add-mono (le-refl (six ⊕ one)) cap)

  decoded-row-bound : (w e x y z delta : A) →
    O ≤ delta → abs w ≤ one ⊕ abs e → abs x ≤ delta → abs y ≤ delta → abs z ≤ delta →
    abs (row (neg six) one w x y z) ≤ limit e · delta
  decoded-row-bound w e x y z delta nonnegative wc bx by bz =
    le-trans (row-bound (neg six) one w x y z delta bx by bz)
      (mul-right-mono delta nonnegative (weights w e wc))

  second-coordinate-bound : (e x y z delta : A) →
    O ≤ delta → abs x ≤ delta → abs y ≤ delta → abs z ≤ delta →
    abs (row (neg six) one (one ⊕ neg e) x y z) ≤ limit e · delta
  second-coordinate-bound e x y z delta nn bx by bz =
    decoded-row-bound (one ⊕ neg e) e x y z delta nn (minus-weight e) bx by bz

  third-coordinate-bound : (e x y z delta : A) →
    O ≤ delta → abs x ≤ delta → abs y ≤ delta → abs z ≤ delta →
    abs (row (neg six) one (neg (one ⊕ e)) x y z) ≤ limit e · delta
  third-coordinate-bound e x y z delta nn bx by bz =
    decoded-row-bound (neg (one ⊕ e)) e x y z delta nn (plus-weight e) bx by bz

  first-coordinate-bound : (e x delta : A) →
    O ≤ delta → abs x ≤ delta → abs (two · x) ≤ limit e · delta
  first-coordinate-bound e x delta nn bx =
    le-trans (product-bound two x delta bx)
      (mul-right-mono delta nn
        (le-trans two-abs (right-enlarge eight (abs e) (abs-NN e))))
    where
      two-abs : abs two ≤ eight
      two-abs rewrite abs-two = two≤eight

  uniform-bound : (e radius delta value : A) → O ≤ delta → abs e ≤ radius →
    value ≤ limit e · delta → value ≤ (eight ⊕ radius) · delta
  uniform-bound e radius delta value nn small bound =
    le-trans bound (mul-right-mono delta nn (add-mono (le-refl eight) small))
