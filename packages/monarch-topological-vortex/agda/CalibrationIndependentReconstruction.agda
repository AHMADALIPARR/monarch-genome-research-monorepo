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
module CalibrationIndependentReconstruction where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (negsuc)
open import VacuumIdentifiability using (Expr; const; lit; var; _+E_; _-E_; _*E_)
open import NoiseBoundedReconstruction using
  (Triple; triple; V; normal; twice; _+V_; _-V_; measure; decode2; Bounds; module ErrorBound)

data Empty : Set where

truth guess : Expr
truth = var 0
guess = var 7

state noise : V
state = triple (var 1) (var 2) (var 3)
noise = triple (var 4) (var 5) (var 6)

differential : V → Expr
differential (triple x y z) = y -E z

calibration-shift : Expr → Expr → V → V
calibration-shift e ehat s =
  let shift = (e -E ehat) *E differential s in
  triple (const 0) shift shift

calibration-error-identity :
  normal (decode2 guess (measure truth state +V noise) -V twice state) ≡
  normal (decode2 guess noise +V calibration-shift truth guess state)
calibration-error-identity = refl

-- With unknown epsilon, a shift in the sum can compensate for any change
-- in epsilon while leaving the difference fixed.
A : V
A = triple (const 0) (const 1) (lit (negsuc 0))

B : Expr → V
B e = triple (const 0) (const 1 -E e) (lit (negsuc 0) -E e)

calibration-record-collision :
  normal (measure (const 0) A) ≡ normal (measure truth (B truth))
calibration-record-collision = refl

concrete-states-distinct : normal A ≡ normal (B (const 1)) → Empty
concrete-states-distinct ()

direct : V → V
direct (triple x y z) = triple x (y +E z) (y -E z)

direct-decode2 : V → V
direct-decode2 (triple x sigma delta) =
  triple (const 2 *E x) (sigma +E delta) (sigma -E delta)

sum-difference-left-inverse : normal (direct-decode2 (direct state)) ≡ normal (twice state)
sum-difference-left-inverse = refl

sum-difference-right-inverse : normal (direct (direct-decode2 state)) ≡ normal (twice state)
sum-difference-right-inverse = refl

direct-noise-linearity :
  normal (direct-decode2 (direct state +V noise) -V twice state) ≡ normal (direct-decode2 noise)
direct-noise-linearity = refl

sharp-unit-gain-witness1 :
  normal (direct-decode2 (triple (const 1) (const 0) (const 0))) ≡
  normal (triple (const 2) (const 0) (const 0))
sharp-unit-gain-witness1 = refl

sharp-unit-gain-witness2 :
  normal (direct-decode2 (triple (const 0) (const 1) (const 1))) ≡
  normal (triple (const 0) (const 2) (const 0))
sharp-unit-gain-witness2 = refl

module CalibrationBounds {A : Set} (laws : Bounds A) where
  open Bounds laws
  open ErrorBound laws using (replace-right; limit; second-coordinate-bound; third-coordinate-bound)

  -- gap = e - ehat, diff = x2 - x3, and noise2 is either doubled row error.
  combined-error-bound : (ehat delta eta diff gap noise2 : A) →
    abs gap ≤ eta → abs noise2 ≤ limit ehat · delta →
    abs (noise2 ⊕ gap · diff) ≤ (limit ehat · delta) ⊕ (eta · abs diff)
  combined-error-bound ehat delta eta diff gap noise2 gap-small noise-small =
    le-trans (abs-add noise2 (gap · diff))
      (add-mono noise-small (product-term gap diff eta gap-small))
    where
      product-term : (a b h : A) → abs a ≤ h → abs (a · b) ≤ h · abs b
      product-term a b h bound rewrite abs-mul a b =
        mul-right-mono (abs b) (abs-NN b) bound

  -- Unnormalized sum/difference coordinates: the decoder output is
  -- doubled, and each doubled coordinate has error no larger than 2*delta.
  sum-noise-bound : (a b delta : A) →
    abs a ≤ delta → abs b ≤ delta → abs (a ⊕ b) ≤ delta ⊕ delta
  sum-noise-bound a b delta ba bb = le-trans (abs-add a b) (add-mono ba bb)

  difference-noise-bound : (a b delta : A) →
    abs a ≤ delta → abs b ≤ delta → abs (a ⊕ neg b) ≤ delta ⊕ delta
  difference-noise-bound a b delta ba bb =
    sum-noise-bound a (neg b) delta ba (neg-b bb)
    where
      neg-b : abs b ≤ delta → abs (neg b) ≤ delta
      neg-b pb rewrite abs-opp b = pb
