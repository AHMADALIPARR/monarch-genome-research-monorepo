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
module TopologicalReconstruction where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import TopologicalIdentifiability using
  (Empty; cong; sym; trans; Reading; read-pair; reading-collision; winding-distinct;
   plus-low; plus-high; minus-low; minus-high; _·_)

data Direction : Set where
  forward reverse : Direction

data TwoLabels : Set where
  positive negative : TwoLabels

even-record : TwoLabels → Reading
even-record positive = read-pair (pos 1) plus-low plus-high
even-record negative = read-pair (negsuc 0) minus-low minus-high

orientation-record-collision : even-record positive ≡ even-record negative
orientation-record-collision = reading-collision

-- Fixed positive integer weight, reflecting the common boundary amplitude.
-- This is a rotational two-label proxy, not a boundary integral.
current : TwoLabels → Int
current positive = pos 2 · pos 1
current negative = pos 2 · negsuc 0

signed-direction : Int → Direction
signed-direction (pos _) = forward
signed-direction (negsuc _) = reverse

record Augmented : Set where
  constructor with-orientation
  field spectrum : Reading
        orientation : Direction

augment : TwoLabels → Augmented
augment l = with-orientation (even-record l) (signed-direction (current l))

decode : Augmented → TwoLabels
decode (with-orientation _ forward) = positive
decode (with-orientation _ reverse) = negative

orientation-decoder-correctness : (l : TwoLabels) → decode (augment l) ≡ l
orientation-decoder-correctness positive = refl
orientation-decoder-correctness negative = refl

augmented-record-injective : (a b : TwoLabels) → augment a ≡ augment b → a ≡ b
augmented-record-injective a b eq =
  trans (sym (orientation-decoder-correctness a))
    (trans (cong decode eq) (orientation-decoder-correctness b))

-- The signed magnitude codec is distinct from the two-label spectral
-- record. It does not assume frequencies supply |n| in every model.
data ChargeRecord : Set where
  zero-charge : ChargeRecord
  nonzero-charge : Nat → Direction → ChargeRecord

encode-charge : Int → ChargeRecord
encode-charge (pos zero) = zero-charge
encode-charge (pos (suc n)) = nonzero-charge n forward
encode-charge (negsuc n) = nonzero-charge n reverse

signed-winding : ChargeRecord → Int
signed-winding zero-charge = pos 0
signed-winding (nonzero-charge n forward) = pos (suc n)
signed-winding (nonzero-charge n reverse) = negsuc n

signed-winding-reconstruction : (n : Int) → signed-winding (encode-charge n) ≡ n
signed-winding-reconstruction (pos zero) = refl
signed-winding-reconstruction (pos (suc n)) = refl
signed-winding-reconstruction (negsuc n) = refl

record CurrentLaws (A : Set) : Set where
  infixl 6 _⊕_
  infixl 7 _×_
  field
    O : A
    _⊕_ _×_ : A → A → A
    opp : A → A
    opp-add : (x y : A) → opp (x ⊕ y) ≡ opp x ⊕ opp y
    opp-opp : (x : A) → opp (opp x) ≡ x
    opp-left : (x y : A) → opp x × y ≡ opp (x × y)
    opp-right : (x y : A) → x × opp y ≡ opp (x × y)
    cancel-weight : (w x y : A) → (w ≡ O → Empty) → w × x ≡ w × y → x ≡ y

module PhaseCurrent {A : Set} (laws : CurrentLaws A) where
  open CurrentLaws laws

  -- (x,y) are Re/Im of the field; (dx,dy) are its derivatives in
  -- one oriented direction. J = Im(conjugate(Psi)*dPsi).
  J : A → A → A → A → A
  J x y dx dy = (x × dy) ⊕ opp (y × dx)

  -- At fixed contour orientation, complex conjugation flips J.
  reflection-odd-current : (x y dx dy : A) →
    J x (opp y) dx (opp dy) ≡ opp (J x y dx dy)
  reflection-odd-current x y dx dy
    rewrite opp-right x dy | opp-left y dx
          | opp-add (x × dy) (opp (y × dx)) = refl

  squared-current-even : (j : A) → opp j × opp j ≡ j × j
  squared-current-even j rewrite opp-left j (opp j) | opp-right j j = opp-opp (j × j)

  -- If the model supplies J_theta = w*n with w known and nonzero,
  -- the oriented readout is injective in n. No contour calculus is assumed.
  known-weight-reconstruction : (w n m : A) →
    (w ≡ O → Empty) → w × n ≡ w × m → n ≡ m
  known-weight-reconstruction = cancel-weight
