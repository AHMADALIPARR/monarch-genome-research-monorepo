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
module SpectralReconstruction where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (Int; pos; negsuc)
open import ChannelWitness using
  (AdditiveEntries; Empty; Matrix; mat; integers)

data Pair (A : Set) : Set where
  pair : A → A → Pair A

data Triple (A : Set) : Set where
  triple : A → A → A → Triple A

record Hermitian (A : Set) : Set where
  constructor herm
  field p q u v : A

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

module Readout {A : Set} (entries : AdditiveEntries A) where
  open AdditiveEntries entries

  -- A pair is (real part, imaginary part). The lower coherence is u + iv.
  asMatrix : Hermitian A → Matrix (Pair A)
  asMatrix (herm p q u v) =
    mat (pair p O) (pair u (neg v)) (pair u v) (pair q O)

  diagonal : Hermitian A → Pair A
  diagonal (herm p q u v) = pair p q

  traceH : Hermitian A → A
  traceH (herm p q u v) = p ⊕ q

  -- Diagonal of X rho, Y rho and Z rho after taking real parts.
  -- For Y the top entry is Re(-i (u + iv)), the bottom Re(i (u - iv)).
  x-readout y-readout z-readout : Hermitian A → A
  x-readout (herm p q u v) = u ⊕ u
  y-readout (herm p q u v) = v ⊕ v
  z-readout (herm p q u v) = p ⊕ neg q

  pauli : Hermitian A → Triple A
  pauli rho = triple (x-readout rho) (y-readout rho) (z-readout rho)

  z-from-diagonal : Pair A → A
  z-from-diagonal (pair p q) = p ⊕ neg q

  z-is-redundant : (rho : Hermitian A) →
    z-from-diagonal (diagonal rho) ≡ z-readout rho
  z-is-redundant (herm p q u v) = refl

  xz xy yz : Hermitian A → Pair A
  xz rho = pair (x-readout rho) (z-readout rho)
  xy rho = pair (x-readout rho) (y-readout rho)
  yz rho = pair (y-readout rho) (z-readout rho)

-- Laws used by the proof, satisfied by the additive structure of the reals.
-- No multiplication, positivity test or floating-point approximation is used.
module Reconstruction {A : Set} (entries : AdditiveEntries A) where
  open AdditiveEntries entries
  open Readout entries

  record ScalarLaws : Set where
    field
      assoc : (a b c : A) → (a ⊕ b) ⊕ c ≡ a ⊕ (b ⊕ c)
      comm : (a b : A) → a ⊕ b ≡ b ⊕ a
      neg-add : (a b : A) → neg (a ⊕ b) ≡ neg a ⊕ neg b
      neg-neg : (a : A) → neg (neg a) ≡ a
      half : A → A
      half-double : (a : A) → half (a ⊕ a) ≡ a

  module Proof (laws : ScalarLaws) where
    open ScalarLaws laws

    swap-middle : (a b c d : A) → (a ⊕ b) ⊕ (c ⊕ d) ≡ (a ⊕ c) ⊕ (b ⊕ d)
    swap-middle a b c d =
      trans (assoc a b (c ⊕ d))
        (trans (cong (λ w → a ⊕ w)
          (trans (sym (assoc b c d))
            (trans (cong (λ w → w ⊕ d) (comm b c)) (assoc c b d))))
          (sym (assoc a c (b ⊕ d))))

    recover-p : (p q : A) → half ((p ⊕ q) ⊕ (p ⊕ neg q)) ≡ p
    recover-p p q rewrite swap-middle p q p (neg q) | cancel q
      | zero-right (p ⊕ p) = half-double p

    recover-q : (p q : A) → half ((p ⊕ q) ⊕ neg (p ⊕ neg q)) ≡ q
    recover-q p q rewrite neg-add p (neg q) | neg-neg q
      | swap-middle p q (neg p) q | cancel p | zero-left (q ⊕ q) =
      half-double q

    decode : A → Triple A → Hermitian A
    decode t (triple x y z) = herm (half (t ⊕ z)) (half (t ⊕ neg z))
                                  (half x) (half y)

    reconstruct : (rho : Hermitian A) →
      decode (traceH rho) (pauli rho) ≡ rho
    reconstruct (herm p q u v)
      rewrite recover-p p q | recover-q p q | half-double u | half-double v = refl

    trace-one-reconstruction : (one : A) (rho : Hermitian A) →
      traceH rho ≡ one → decode one (pauli rho) ≡ rho
    trace-one-reconstruction one rho trace-eq rewrite sym trace-eq = reconstruct rho

    complete-record-injectivity : (one : A) (rho sigma : Hermitian A) →
      traceH rho ≡ one → traceH sigma ≡ one → pauli rho ≡ pauli sigma →
      rho ≡ sigma
    complete-record-injectivity one rho sigma r s measures =
      trans (sym (trace-one-reconstruction one rho r))
        (trans (cong (decode one) measures)
               (trace-one-reconstruction one sigma s))

    density-matrix-reconstruction : (one : A) (rho : Hermitian A) →
      traceH rho ≡ one → asMatrix (decode one (pauli rho)) ≡ asMatrix rho
    density-matrix-reconstruction one rho normal =
      cong asMatrix (trace-one-reconstruction one rho normal)

    decode-spectrum : Pair A → Pair A → Hermitian A
    decode-spectrum (pair p q) (pair x y) = herm p q (half x) (half y)

    spectrum-xy-sufficient : (rho : Hermitian A) →
      decode-spectrum (diagonal rho) (xy rho) ≡ rho
    spectrum-xy-sufficient (herm p q u v) rewrite half-double u | half-double v = refl

open Readout integers

-- Exact numerator witnesses at common denominator 2. These are the pure
-- eigenstates along each Pauli axis. Trace numerator 2 represents trace 1.
x-plus x-minus y-plus y-minus z-plus z-minus : Hermitian Int
x-plus  = herm (pos 1) (pos 1) (pos 1) (pos 0)
x-minus = herm (pos 1) (pos 1) (negsuc 0) (pos 0)
y-plus  = herm (pos 1) (pos 1) (pos 0) (pos 1)
y-minus = herm (pos 1) (pos 1) (pos 0) (negsuc 0)
z-plus  = herm (pos 2) (pos 0) (pos 0) (pos 0)
z-minus = herm (pos 0) (pos 2) (pos 0) (pos 0)

witness-traces :
  triple (pair (traceH x-plus) (traceH x-minus))
         (pair (traceH y-plus) (traceH y-minus))
         (pair (traceH z-plus) (traceH z-minus)) ≡
  triple (pair (pos 2) (pos 2)) (pair (pos 2) (pos 2)) (pair (pos 2) (pos 2))
witness-traces = refl

diagonal-collision : diagonal x-plus ≡ diagonal x-minus
diagonal-collision = refl

xz-collision : xz y-plus ≡ xz y-minus
xz-collision = refl

xy-collision : xy z-plus ≡ xy z-minus
xy-collision = refl

yz-collision : yz x-plus ≡ yz x-minus
yz-collision = refl

x-states-distinct : x-plus ≡ x-minus → Empty
x-states-distinct ()

y-states-distinct : y-plus ≡ y-minus → Empty
y-states-distinct ()

z-states-distinct : z-plus ≡ z-minus → Empty
z-states-distinct ()

-- Traces and XZ coincide, but the omitted expectation is +1 versus -1.
y-splits-xz-collision :
  pair (y-readout y-plus) (y-readout y-minus) ≡ pair (pos 2) (negsuc 1)
y-splits-xz-collision = refl

Injective : {A B : Set} → (A → B) → Set
Injective {A} f = {a b : A} → f a ≡ f b → a ≡ b

diagonal-record-noninjective : Injective diagonal → Empty
diagonal-record-noninjective inject = x-states-distinct (inject {a = x-plus} {b = x-minus} diagonal-collision)

xz-noninjective : Injective xz → Empty
xz-noninjective inject = y-states-distinct (inject {a = y-plus} {b = y-minus} xz-collision)

xy-noninjective : Injective xy → Empty
xy-noninjective inject = z-states-distinct (inject {a = z-plus} {b = z-minus} xy-collision)

yz-noninjective : Injective yz → Empty
yz-noninjective inject = x-states-distinct (inject {a = x-plus} {b = x-minus} yz-collision)
