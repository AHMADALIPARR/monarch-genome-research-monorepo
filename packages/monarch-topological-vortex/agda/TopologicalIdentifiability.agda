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
module TopologicalIdentifiability where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.Int using (Int; pos; negsuc)

data Empty : Set where

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

module Modes {V S : Set} (zeroV : V) (scale : S → V → V) where
  record Pencil : Set where
    constructor pencil
    field stiffness mass : V → V

  record Eigenpair (P : Pencil) (omega2 : S) : Set where
    constructor eigen
    field
      vector : V
      nonzero : vector ≡ zeroV → Empty
      equation : Pencil.stiffness P vector ≡ scale omega2 (Pencil.mass P vector)

  -- For continuum use, V must be the common admissible operator domain.
  -- Both operators and the boundary conditions must respect reflection.
  module Reflection (R : V → V) (twice : (u : V) → R (R u) ≡ u)
    (zero-fixed : R zeroV ≡ zeroV)
    (scale-covariant : (k : S) (u : V) → R (scale k u) ≡ scale k (R u)) where

    reflected-nonzero : (u : V) → (u ≡ zeroV → Empty) → R u ≡ zeroV → Empty
    reflected-nonzero u nz q =
      nz (trans (sym (twice u)) (trans (cong R q) zero-fixed))

    reverse-intertwiner : (F G : V → V) →
      ((u : V) → G (R u) ≡ R (F u)) →
      (u : V) → F (R u) ≡ R (G u)
    reverse-intertwiner F G equiv u =
      trans (sym (twice (F (R u))))
        (trans (cong R (sym (equiv (R u))))
               (cong (λ x → R (G x)) (twice u)))

    transport : (P Q : Pencil) (k : S) →
      ((u : V) → Pencil.stiffness Q (R u) ≡ R (Pencil.stiffness P u)) →
      ((u : V) → Pencil.mass Q (R u) ≡ R (Pencil.mass P u)) →
      Eigenpair P k → Eigenpair Q k
    transport P Q k h m (eigen u nz same) =
      eigen (R u) (reflected-nonzero u nz)
        (trans (h u)
          (trans (cong R same)
            (trans (scale-covariant k (Pencil.mass P u))
                   (cong (scale k) (sym (m u))))))

    record PairedModes (P Q : Pencil) (k : S) : Set where
      field
        to : Eigenpair P k → Eigenpair Q k
        from : Eigenpair Q k → Eigenpair P k
        return-vector : (e : Eigenpair P k) →
          Eigenpair.vector (from (to e)) ≡ Eigenpair.vector e
        round-vector : (e : Eigenpair Q k) →
          Eigenpair.vector (to (from e)) ≡ Eigenpair.vector e

    opposite-winding-eigenpair-equivalence : (P Q : Pencil) (k : S) →
      ((u : V) → Pencil.stiffness Q (R u) ≡ R (Pencil.stiffness P u)) →
      ((u : V) → Pencil.mass Q (R u) ≡ R (Pencil.mass P u)) →
      PairedModes P Q k
    opposite-winding-eigenpair-equivalence P Q k h m = record
      { to = transport P Q k h m
      ; from = transport Q P k
          (reverse-intertwiner (Pencil.stiffness P) (Pencil.stiffness Q) h)
          (reverse-intertwiner (Pencil.mass P) (Pencil.mass Q) m)
      ; return-vector = λ { (eigen u _ _) → twice u }
      ; round-vector = λ { (eigen u _ _) → twice u }
      }

-- Winding sign is carried independently of the energy/spectral record.
winding-distinct : pos 1 ≡ negsuc 0 → Empty
winding-distinct ()

no-opposite-winding-decoder :
  {Record : Set} (readPlus readMinus : Record) →
  readPlus ≡ readMinus → (decode : Record → Int) →
  decode readPlus ≡ pos 1 → decode readMinus ≡ negsuc 0 → Empty
no-opposite-winding-decoder readPlus readMinus same decode plus-ok minus-ok =
  winding-distinct (trans (sym plus-ok) (trans (cong decode same) minus-ok))

-- Two-mode arithmetic witness, not a discretized vortex Hessian.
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

data Vec2 : Set where
  vec : Int → Int → Vec2

z : Vec2
z = vec (pos 0) (pos 0)

scaleI : Int → Vec2 → Vec2
scaleI a (vec x y) = vec (a · x) (a · y)

reflectI : Vec2 → Vec2
reflectI (vec x y) = vec x (neg y)

reflection-I-squared : (u : Vec2) → reflectI (reflectI u) ≡ u
reflection-I-squared (vec x (pos zero)) = refl
reflection-I-squared (vec x (pos (suc n))) = refl
reflection-I-squared (vec x (negsuc n)) = refl

matrix : Int → Vec2 → Vec2
matrix n (vec x y) = vec ((pos 2 · x) ⊕ (n · y)) ((n · x) ⊕ (pos 2 · y))

idV : Vec2 → Vec2
idV u = u

open Modes z scaleI

Pplus Pminus : Pencil
Pplus = pencil (matrix (pos 1)) idV
Pminus = pencil (matrix (negsuc 0)) idV

same-components opposite-components : Vec2
same-components = vec (pos 1) (pos 1)
opposite-components = vec (pos 1) (negsuc 0)

same-not-zero : same-components ≡ z → Empty
same-not-zero ()

opposite-not-zero : opposite-components ≡ z → Empty
opposite-not-zero ()

plus-low : Eigenpair Pplus (pos 1)
plus-low = eigen opposite-components opposite-not-zero refl

plus-high : Eigenpair Pplus (pos 3)
plus-high = eigen same-components same-not-zero refl

minus-low : Eigenpair Pminus (pos 1)
minus-low = eigen same-components same-not-zero refl

minus-high : Eigenpair Pminus (pos 3)
minus-high = eigen opposite-components opposite-not-zero refl

data Reading : Set where
  reading : Int → Int → Int → Reading

-- n^2 is an example of an even energy proxy, not a physical vortex energy.
proxy-energy : Int → Int
proxy-energy n = n · n

read-pair : {P : Pencil} {lo hi : Int} → Int → Eigenpair P lo → Eigenpair P hi → Reading
read-pair {lo = lo} {hi = hi} n low high = reading (proxy-energy n) lo hi

reading-collision :
  read-pair (pos 1) plus-low plus-high ≡ read-pair (negsuc 0) minus-low minus-high
reading-collision = refl

concrete-no-decoder : (f : Reading → Int) →
  f (read-pair (pos 1) plus-low plus-high) ≡ pos 1 →
  f (read-pair (negsuc 0) minus-low minus-high) ≡ negsuc 0 → Empty
concrete-no-decoder f = no-opposite-winding-decoder _ _ reading-collision f
