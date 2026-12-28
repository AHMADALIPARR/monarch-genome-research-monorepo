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
module VacuumIdentifiability where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import Agda.Builtin.List using (List; []; _∷_)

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

data Order : Set where lt eq gt : Order

natCmp : Nat → Nat → Order
natCmp zero zero = eq
natCmp zero (suc n) = lt
natCmp (suc n) zero = gt
natCmp (suc n) (suc m) = natCmp n m

monCmp : List Nat → List Nat → Order
monCmp [] [] = eq
monCmp [] (_ ∷ _) = lt
monCmp (_ ∷ _) [] = gt
monCmp (x ∷ xs) (y ∷ ys) with natCmp x y
... | lt = lt
... | gt = gt
... | eq = monCmp xs ys

putAtom : Nat → List Nat → List Nat
putAtom x [] = x ∷ []
putAtom x (y ∷ ys) with natCmp x y
... | lt = x ∷ y ∷ ys
... | eq = x ∷ y ∷ ys
... | gt = y ∷ putAtom x ys

monMul : List Nat → List Nat → List Nat
monMul [] ys = ys
monMul (x ∷ xs) ys = putAtom x (monMul xs ys)

record Term : Set where
  constructor term
  field atom : List Nat
        coefficient : Int

Poly : Set
Poly = List Term

consNonzero : List Nat → Int → Poly → Poly
consNonzero m (pos zero) p = p
consNonzero m (pos (suc n)) p = term m (pos (suc n)) ∷ p
consNonzero m (negsuc n) p = term m (negsuc n) ∷ p

insert : List Nat → Int → Poly → Poly
insert m c [] = consNonzero m c []
insert m c (term n d ∷ p) with monCmp m n
... | lt = consNonzero m c (term n d ∷ p)
... | eq = consNonzero m (c ⊕ d) p
... | gt = term n d ∷ insert m c p

plusP : Poly → Poly → Poly
plusP [] y = y
plusP (term m a ∷ x) y = insert m a (plusP x y)

mulT : List Nat → Int → Poly → Poly
mulT m a [] = []
mulT m a (term n b ∷ x) = insert (monMul m n) (a · b) (mulT m a x)

mulP : Poly → Poly → Poly
mulP [] y = []
mulP (term m a ∷ x) y = plusP (mulT m a y) (mulP x y)

infixl 6 _+E_ _-E_
infixl 7 _*E_
data Expr : Set where
  lit : Int → Expr
  var : Nat → Expr
  _+E_ _*E_ : Expr → Expr → Expr

_-E_ : Expr → Expr → Expr
a -E b = a +E lit (negsuc 0) *E b

const : Nat → Expr
const n = lit (pos n)

sq : Expr → Expr
sq a = a *E a

norm : Expr → Poly
norm (lit n) = consNonzero [] n []
norm (var x) = term (x ∷ []) (pos 1) ∷ []
norm (a +E b) = plusP (norm a) (norm b)
norm (a *E b) = mulP (norm a) (norm b)

-- Structural differentiation of polynomial expressions:
-- constants, variable selection, linearity, and the product rule.
D : Nat → Expr → Expr
D i (lit _) = const 0
D i (var j) with natCmp i j
... | eq = const 1
... | lt = const 0
... | gt = const 0
D i (a +E b) = D i a +E D i b
D i (a *E b) = D i a *E b +E a *E D i b

replace : (Nat → Expr) → Expr → Expr
replace env (lit n) = lit n
replace env (var n) = env n
replace env (a +E b) = replace env a +E replace env b
replace env (a *E b) = replace env a *E replace env b

-- y = B - 1. Multiplying the potential by 4 clears denominators.
phi y ell mu alpha kappa v : Expr
phi = var 0
y = var 1
ell = var 2
mu = var 3
alpha = var 4
kappa = var 5
v = var 6

gap : Expr
gap = y -E alpha *E sq phi

potential4 : Expr
potential4 =
  ell *E sq (sq phi -E sq v)
  +E const 2 *E mu *E sq gap
  +E const 2 *E kappa *E sq y *E sq phi

dphi dB : Expr
dphi = D 0 potential4
dB = D 1 potential4

phi-derivative :
  norm dphi ≡ norm (const 4 *E ell *E phi *E (sq phi -E sq v)
                  -E const 8 *E mu *E alpha *E phi *E gap
                  +E const 4 *E kappa *E sq y *E phi)
phi-derivative = refl

B-derivative :
  norm dB ≡ norm (const 4 *E mu *E gap +E const 4 *E kappa *E y *E sq phi)
B-derivative = refl

stationary-conformal-relation :
  norm dB ≡ norm (const 4 *E ((mu +E kappa *E sq phi) *E y -E mu *E alpha *E sq phi))
stationary-conformal-relation = refl

at-endpoint : Expr → Expr → Nat → Expr
at-endpoint p b zero = p
at-endpoint p b (suc zero) = b
at-endpoint p b (suc (suc n)) = var (suc (suc n))

disordered coherent : Expr → Expr
disordered = replace (at-endpoint (const 0) (const 0))
coherent = replace (at-endpoint v (alpha *E sq v))

disordered-phi-stationary : norm (disordered dphi) ≡ []
disordered-phi-stationary = refl

disordered-B-stationary : norm (disordered dB) ≡ []
disordered-B-stationary = refl

disordered-hessian-phi :
  norm (disordered (D 0 dphi)) ≡ norm (lit (negsuc 3) *E ell *E sq v)
disordered-hessian-phi = refl

disordered-hessian-mixed : norm (disordered (D 1 dphi)) ≡ []
disordered-hessian-mixed = refl

disordered-hessian-B :
  norm (disordered (D 1 dB)) ≡ norm (const 4 *E mu)
disordered-hessian-B = refl

coherent-phi-not-zero :
  norm (coherent dphi) ≡ norm (const 4 *E kappa *E sq alpha *E sq (sq v) *E v)
coherent-phi-not-zero = refl

coherent-B-not-zero :
  norm (coherent dB) ≡ norm (const 4 *E kappa *E alpha *E sq (sq v))
coherent-B-not-zero = refl

-- Conditional algebraic part of the d=2 scaling argument.
-- The continuum change of variables E(s)=G+s^2*U and admissibility of
-- the dilation are explicitly assumed, not proved in this module.
scale s-grad s-pot : Expr
scale = var 0
s-grad = var 1
s-pot = var 2

energy-scale : Expr
energy-scale = s-grad +E sq scale *E s-pot

at-one : Nat → Expr
at-one zero = const 1
at-one (suc n) = var (suc n)

derrick-first-variation : norm (replace at-one (D 0 energy-scale)) ≡ norm (const 2 *E s-pot)
derrick-first-variation = refl
