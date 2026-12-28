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
module VariationalIdentifiability where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.Int using (Int; pos; negsuc)

data Empty : Set where

cong : {A B : Set} {a b : A} → (f : A → B) → a ≡ b → f a ≡ f b
cong f refl = refl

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

O one two : Int
O = pos 0
one = pos 1
two = pos 2

record Quad : Set where
  constructor quad
  field constant linear quadratic : Int

-- A one-variable polynomial phi(x)=a*x+b, squared exactly.
square-affine : Int → Int → Quad
square-affine a b = quad (b · b) (two · (a · b)) (a · a)

second : Quad → Int
second q = two · Quad.quadratic q

record Diag4 : Set where
  constructor diag
  field tt xx yy zz : Int

infixl 6 _-D_
_-D_ : Diag4 → Diag4 → Diag4
diag t x y z -D diag T X Y Z = diag (t ⊖ T) (x ⊖ X) (y ⊖ Y) (z ⊖ Z)

scale : Int → Diag4 → Diag4
scale k (diag t x y z) = diag (k · t) (k · x) (k · y) (k · z)

zeroD minkowski : Diag4
zeroD = diag O O O O
minkowski = diag (negsuc 0) one one one

contract : Diag4 → Diag4 → Int
contract (diag t x y z) (diag T X Y Z) =
  (t · T) ⊕ (x · X) ⊕ (y · Y) ⊕ (z · Z)

-- Exact model for an x-dependent scalar on constant Cartesian Minkowski.
minkowski-hessian-x : Quad → Diag4
minkowski-hessian-x q = diag O (second q) O O

phi-squared : Quad
phi-squared = square-affine one O

flat-hessian : minkowski-hessian-x phi-squared ≡ diag O two O O
flat-hessian = refl

flat-box : contract minkowski (minkowski-hessian-x phi-squared) ≡ two
flat-box = refl

-- This module EVALUATES the nonminimal metric-variation identity; it does
-- not derive the variational identity or solve the Einstein equations.
-- In flat space G=0, so the xi*phi²*G term drops.
improvement : Diag4 → Diag4 → Diag4
improvement g hessian = scale (contract g hessian) g -D hessian

varied-then-flat : Int → Diag4
varied-then-flat xi = scale xi (improvement minkowski (minkowski-hessian-x phi-squared))

unit-coupling-response :
  varied-then-flat one ≡ diag (negsuc 1) O two two
unit-coupling-response = refl

flat-R : Int
flat-R = O

-- Numerator after clearing the common denominator 2 in L_nm.
density-numerator : Int → Int → Int → Int
density-numerator xi s R = neg ((xi · s) · R)

metric-invisible-density : (xi s : Int) → density-numerator xi s flat-R ≡ O
metric-invisible-density xi s with xi · s
... | pos n = refl
... | negsuc n = refl

record Jet : Set where
  constructor jet
  field value slope : Int

-- phi and xi are fixed in the metric variation. Applying the linear
-- curvature factor to value and slope checks the flat-only calculation.
density-jet : Int → Int → Jet → Jet
density-jet xi s (jet r dr) =
  jet (density-numerator xi s r) (density-numerator xi s dr)

flat-curvature-jet : Jet
flat-curvature-jet = jet flat-R O

flat-restricted-density-jet : (xi s : Int) →
  density-jet xi s flat-curvature-jet ≡ jet O O
flat-restricted-density-jet xi s rewrite metric-invisible-density xi s = refl

-- The functional derivative of the identically zero restricted action
-- is zero. This zero tensor is only the restricted bookkeeping result.
flat-first-variation : Diag4
flat-first-variation = zeroD

nonzero-twice : (xi : Int) → (xi ≡ O → Empty) → xi · two ≡ O → Empty
nonzero-twice (pos zero) nonzero eq = nonzero refl
nonzero-twice (pos (suc n)) nonzero ()
nonzero-twice (negsuc n) nonzero ()

restriction-variation-noncommutativity : (xi : Int) → (xi ≡ O → Empty) →
  varied-then-flat xi ≡ flat-first-variation → Empty
restriction-variation-noncommutativity xi nonzero eq =
  nonzero-twice xi nonzero (cong Diag4.yy eq)

-- Flipping the disputed derivative order reverses this nonzero witness.
reversed-order : Diag4
reversed-order =
  minkowski-hessian-x phi-squared -D scale two minkowski

reversed-order-response : reversed-order ≡ diag two O (negsuc 1) (negsuc 1)
reversed-order-response = refl

derivative-sign-distinguishable : varied-then-flat one ≡ reversed-order → Empty
derivative-sign-distinguishable ()

