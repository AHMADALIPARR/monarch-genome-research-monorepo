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
module SymmetryObservability where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (negsuc)
open import Agda.Builtin.List using ([])
open import VacuumIdentifiability using
  (Expr; Poly; norm; const; lit; var; sq; _+E_; _-E_; _*E_)

data Empty : Set where

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl
sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl
trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

data Triple (A : Set) : Set where
  triple : A → A → A → Triple A

Vec : Set
Vec = Triple Expr

VectorNormal : Set
VectorNormal = Triple Poly

normal-row : Vec → VectorNormal
normal-row (triple x y z) = triple (norm x) (norm y) (norm z)

record Matrix : Set where
  constructor mat
  field row1 row2 row3 : Vec

dot : Vec → Vec → Expr
dot (triple a b c) (triple x y z) = a *E x +E b *E y +E c *E z

scale : Expr → Vec → Vec
scale k (triple x y z) = triple (k *E x) (k *E y) (k *E z)

action : Matrix → Vec → Vec
action (mat a b c) u = triple (dot a u) (dot b u) (dot c u)

row-action : Vec → Matrix → Vec
row-action (triple x y z) (mat (triple a b c) (triple d e f) (triple g h i)) =
  triple (dot (triple x y z) (triple a d g))
         (dot (triple x y z) (triple b e h))
         (dot (triple x y z) (triple c f i))

det : Matrix → Expr
det (mat (triple a b c) (triple d e f) (triple g h i)) =
  a *E (e *E i -E f *E h) -E b *E (d *E i -E f *E g) +E c *E (d *E h -E e *E g)

readout : Matrix → Matrix
readout H =
  let e1 = triple (const 1) (const 0) (const 0)
      first = row-action e1 H
  in mat e1 first (row-action first H)

matrix : Expr → Expr → Expr → Matrix
matrix a b s =
  mat (triple (const 6 -E s) (const 1) (const 1))
      (triple (const 1) (a -E s) b)
      (triple (const 1) b (a -E s))

HA HB : Matrix
HA = matrix (const 4) (const 3) (const 0)
HB = matrix (const 5) (const 2) (const 0)

off-diagonal : Matrix → Vec
off-diagonal (mat (triple _ b c) (triple _ _ f) _) = triple b c f

-- These three nonzero entries certify all three undirected edges.
connected-A : normal-row (off-diagonal HA) ≡ normal-row (triple (const 1) (const 1) (const 3))
connected-A = refl
connected-B : normal-row (off-diagonal HB) ≡ normal-row (triple (const 1) (const 1) (const 2))
connected-B = refl

anti low high : Vec
anti = triple (const 0) (const 1) (lit (negsuc 0))
low = triple (lit (negsuc 1)) (const 1) (const 1)
high = triple (const 1) (const 1) (const 1)

anti-A : normal-row (action HA anti) ≡ normal-row (scale (const 1) anti)
anti-A = refl
anti-B : normal-row (action HB anti) ≡ normal-row (scale (const 3) anti)
anti-B = refl

low-A : normal-row (action HA low) ≡ normal-row (scale (const 5) low)
low-A = refl
low-B : normal-row (action HB low) ≡ normal-row (scale (const 5) low)
low-B = refl
high-A : normal-row (action HA high) ≡ normal-row (scale (const 8) high)
high-A = refl
high-B : normal-row (action HB high) ≡ normal-row (scale (const 8) high)
high-B = refl

basis-nonzero-determinant : norm (det (mat low high anti)) ≡ norm (const 6)
basis-nonzero-determinant = refl

q : Matrix → Vec → Expr
q H x = dot x (action H x)

u : Vec
u = triple (var 0) (var 1) (var 2)

square-certificate : Expr → Expr
square-certificate hidden =
  const 5 *E sq (dot low u) +E const 16 *E sq (dot high u) +E hidden *E sq (dot anti u)

-- A positive weighted sum of three squared components in a full-rank basis.
positive-definite-certificate-A : norm (const 6 *E q HA u) ≡ norm (square-certificate (const 3))
positive-definite-certificate-A = refl
positive-definite-certificate-B : norm (const 6 *E q HB u) ≡ norm (square-certificate (const 9))
positive-definite-certificate-B = refl

normal-matrix : Matrix → Triple VectorNormal
normal-matrix (mat a b c) = triple (normal-row a) (normal-row b) (normal-row c)

krylov : Matrix
krylov = mat (triple (const 1) (const 0) (const 0))
             (triple (const 6) (const 1) (const 1))
             (triple (const 38) (const 13) (const 13))

krylov-A : normal-matrix (readout HA) ≡ normal-matrix krylov
krylov-A = refl
krylov-B : normal-matrix (readout HB) ≡ normal-matrix krylov
krylov-B = refl

krylov-determinant-zero : norm (det krylov) ≡ []
krylov-determinant-zero = refl

first-minor : Matrix → Expr
first-minor (mat (triple a b _) (triple d e _) _) = a *E e -E b *E d

krylov-nonzero-minor : norm (first-minor krylov) ≡ norm (const 1)
krylov-nonzero-minor = refl

dark-zero-record : normal-row (action krylov anti) ≡ triple [] [] []
dark-zero-record = refl

differential-probe : norm (dot anti anti) ≡ norm (const 2)
differential-probe = refl

with-differential : Matrix → Matrix
with-differential (mat a b _) = mat a b anti

differential-full-rank-certificate : norm (det (with-differential krylov)) ≡ norm (lit (negsuc 1))
differential-full-rank-certificate = refl

s : Expr
s = var 4

PA PB : Matrix
PA = matrix (const 4) (const 3) s
PB = matrix (const 5) (const 2) s

visible : Expr
visible = sq s -E const 13 *E s +E const 40

hiddenA hiddenB : Expr
hiddenA = const 1 -E s
hiddenB = const 3 -E s

factor-A : norm (det PA) ≡ norm (visible *E hiddenA)
factor-A = refl
factor-B : norm (det PB) ≡ norm (visible *E hiddenB)
factor-B = refl

cofactor11 : Matrix → Expr
cofactor11 (mat _ (triple _ e f) (triple _ h i)) = e *E i -E f *E h

num : Expr
num = const 7 -E s

projected-A : norm (cofactor11 PA *E visible) ≡ norm (num *E det PA)
projected-A = refl
projected-B : norm (cofactor11 PB *E visible) ≡ norm (num *E det PB)
projected-B = refl

projected-response-equivalence :
  norm (cofactor11 PA *E det PB) ≡ norm (cofactor11 PB *E det PA)
projected-response-equivalence = refl

-- The augmented record gives x, 6x+y+z, and y-z. Reconstruction is
-- written with a common factor two, so no division enters the check.
decode-doubled : Vec → Vec
decode-doubled (triple f g h) =
  triple (const 2 *E f) (g -E const 6 *E f +E h) (g -E const 6 *E f -E h)

differential-probe-reconstruction :
  normal-row (decode-doubled (action (with-differential krylov) u)) ≡
  normal-row (scale (const 2) u)
differential-probe-reconstruction = refl

A-at-one : norm (det (matrix (const 4) (const 3) (const 1))) ≡ []
A-at-one = refl
B-at-one : norm (det (matrix (const 5) (const 2) (const 1))) ≡ norm (const 56)
B-at-one = refl
hidden-spectrum-distinct :
  norm (det (matrix (const 4) (const 3) (const 1))) ≡
  norm (det (matrix (const 5) (const 2) (const 1))) → Empty
hidden-spectrum-distinct ()
