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
module DynamicResonanceRecord where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (pos; negsuc)
open import VacuumIdentifiability using
  (Expr; Poly; norm; const; lit; var; sq; _+E_; _-E_; _*E_)

-- s = omega^2, K = [[a,c],[c,d]], M = diag(m1,m2).
a c d m1 m2 s : Expr
a = var 0
c = var 1
d = var 2
m1 = var 3
m2 = var 4
s = var 5

characteristic : Expr → Expr → Expr → Expr → Expr → Expr → Expr
characteristic a c d p q s = (a -E p *E s) *E (d -E q *E s) -E sq c

characteristic-coefficients :
  norm (characteristic a c d m1 m2 s) ≡
  norm ((a *E d -E sq c) -E (a *E m2 +E d *E m1) *E s +E m1 *E m2 *E sq s)
characteristic-coefficients = refl

-- Numerator of the dynamic Schur complement, valid as a quotient only
-- when d - m2*s is nonzero. At s=0 the static response has no masses.
static-response-numerator :
  norm (characteristic a c d m1 m2 (const 0)) ≡ norm (a *E d -E sq c)
static-response-numerator = refl

data HiddenMass : Set where
  unit double : HiddenMass

mass : HiddenMass → Expr
mass unit = const 1
mass double = const 2

-- The frozen stiffness is 1 and the static relaxed stiffness is -1
-- (readout stored as the exact fraction -2/2) for both pencils.
data StaticRecord : Set where
  static-fraction : Poly → Poly → Poly → StaticRecord

static-record : HiddenMass → StaticRecord
static-record m =
  static-fraction (norm (const 1))
    (norm (characteristic (const 1) (const 2) (const 2) (const 1) (mass m) (const 0)))
    (norm (const 2))

same-static-record : static-record unit ≡ static-record double
same-static-record = refl

example : HiddenMass → Expr → Expr
example m = characteristic (const 1) (const 2) (const 2) (const 1) (mass m)

unit-pencil : norm (example unit s) ≡ norm (sq s -E const 3 *E s -E const 2)
unit-pencil = refl

double-pencil : norm (example double s) ≡ norm (const 2 *E sq s -E const 4 *E s -E const 2)
double-pencil = refl

-- A Bezout certificate: a nonzero constant is an exact combination
-- of the two polynomials. Over the reals they cannot share a root.
common-root-obstruction-certificate :
  norm (const 2 *E example unit s
        +E (const 4 -E s) *E (example double s -E const 2 *E example unit s))
  ≡ norm (const 4)
common-root-obstruction-certificate = refl

-- Integer numerator after multiplying p(n/d) by d^2. These are signs
-- at rational endpoints; the real intermediate-value step is separate.
cleared : HiddenMass → Expr → Expr → Expr
cleared m n d =
  (d -E n) *E (const 2 *E d -E mass m *E n) -E const 4 *E sq d

minusOne : Expr
minusOne = lit (negsuc 0)

unit-at-minus-one : norm (example unit minusOne) ≡ norm (const 2)
unit-at-minus-one = refl

unit-at-minus-half-scaled :
  norm (cleared unit minusOne (const 2)) ≡ norm minusOne
unit-at-minus-half-scaled = refl

double-at-minus-half-scaled :
  norm (cleared double minusOne (const 2)) ≡ norm (const 2)
double-at-minus-half-scaled = refl

double-at-zero : norm (example double (const 0)) ≡ norm (lit (negsuc 1))
double-at-zero = refl

-- The apparent eliminated-block pole in the double-mass system is
-- not an eigenvalue of the full coupled pencil.
double-elimination-pole : norm (const 2 -E mass double *E const 1) ≡ norm (const 0)
double-elimination-pole = refl

full-determinant-at-pole : norm (example double (const 1)) ≡ norm (lit (negsuc 3))
full-determinant-at-pole = refl
