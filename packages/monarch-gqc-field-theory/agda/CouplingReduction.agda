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
module CouplingReduction where

open import Agda.Builtin.Equality using (_≡_; refl)

data Empty : Set where

cong : {A B : Set} {x y : A} → (f : A → B) → x ≡ y → f x ≡ f y
cong f refl = refl

sym : {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

record Coefficients (A : Set) : Set where
  infixl 6 _⊕_
  infixl 7 _·_
  field
    _⊕_ _·_ : A → A → A
    neg : A → A
    O one : A
    mul-one : (a : A) → a · one ≡ a
    mul-zero : (a : A) → a · O ≡ O
    assoc : (a b c : A) → (a ⊕ b) ⊕ c ≡ a ⊕ (b ⊕ c)
    comm : (a b : A) → a ⊕ b ≡ b ⊕ a
    right-zero : (a : A) → a ⊕ O ≡ a
    cancel : (a : A) → a ⊕ neg a ≡ O
    neg-add : (a b : A) → neg (a ⊕ b) ≡ neg a ⊕ neg b
    neg-neg : (a : A) → neg (neg a) ≡ a
    dist-r : (a b c : A) → (a ⊕ b) · c ≡ (a · c) ⊕ (b · c)
    dist-l : (a b c : A) → a · (b ⊕ c) ≡ (a · b) ⊕ (a · c)
    neg-r : (a b : A) → a · neg b ≡ neg (a · b)
    neg-l : (a b : A) → neg a · b ≡ neg (a · b)

module Reduction {A : Set} (ops : Coefficients A) where
  open Coefficients ops

  twice four : A → A
  twice a = a ⊕ a
  four a = twice (twice a)

  rotate : (a b c : A) → (a ⊕ b) ⊕ c ≡ (a ⊕ c) ⊕ b
  rotate a b c =
    trans (assoc a b c) (trans (cong (a ⊕_) (comm b c)) (sym (assoc a c b)))

  shuffle : (a b c d : A) → (a ⊕ b) ⊕ (c ⊕ d) ≡ (a ⊕ c) ⊕ (b ⊕ d)
  shuffle a b c d =
    trans (assoc a b (c ⊕ d))
      (trans (cong (a ⊕_) (trans (sym (assoc b c d)) (trans (rotate b c d) (comm (b ⊕ d) c))))
        (sym (assoc a c (b ⊕ d))))

  twice-add : (a b : A) → twice (a ⊕ b) ≡ twice a ⊕ twice b
  twice-add a b = shuffle a b a b

  four-add : (a b : A) → four (a ⊕ b) ≡ four a ⊕ four b
  four-add a b rewrite twice-add a b = twice-add (twice a) (twice b)

  twice-scale : (a w : A) → a · twice w ≡ twice a · w
  twice-scale a w = trans (dist-l a w w) (sym (dist-r a a w))

  four-scale : (a w : A) → a · four w ≡ four a · w
  four-scale a w = trans (twice-scale a (twice w)) (twice-scale (twice a) w)

  record Form : Set where
    constructor form
    field ricci scalar : A

  -- u = P^mu P^nu R_mu_nu; w = (P^2 R)/4.
  -- The Einstein-tensor contraction is u - 2w.
  raw : A → A → A → A → A → A
  raw a b l u w =
    ((a · (u ⊕ neg (twice w))) ⊕ (b · u)) ⊕ (l · four w)

  reduce : A → A → A → Form
  reduce a b l = form (a ⊕ b) (neg (twice a) ⊕ four l)

  eval : Form → A → A → A
  eval (form a b) u w = (a · u) ⊕ (b · w)

  -- Formal probes establish independence of the two contraction slots.
  -- They are not claims that both probes are realized by a physical metric.
  recover-ricci : (a b : A) → eval (form a b) one O ≡ a
  recover-ricci a b rewrite mul-one a | mul-zero b | right-zero a = refl

  recover-scalar : (a b : A) → eval (form a b) O one ≡ b
  recover-scalar a b rewrite mul-zero a | mul-one b | comm O b | right-zero b = refl

  background-shift-visible-off-restriction : (a b t : A) →
    (t ≡ O → Empty) →
    eval (form (a ⊕ t) (b ⊕ neg t)) one O ≡ eval (form a b) one O →
    Empty
  background-shift-visible-off-restriction a b t nonzero eq
    rewrite recover-ricci (a ⊕ t) (b ⊕ neg t) | recover-ricci a b =
    nonzero
      (trans (sym (trans (rotate a t (neg a))
                     (trans (cong (_⊕ t) (cancel a)) (trans (comm O t) (right-zero t)))))
             (trans (cong (_⊕ neg a) eq) (cancel a)))

  tensor-reduction : (a b l u w : A) → raw a b l u w ≡ eval (reduce a b l) u w
  tensor-reduction a b l u w
    rewrite dist-l a u (neg (twice w))
          | neg-r a (twice w) | twice-scale a w | four-scale l w
          | rotate (a · u) (neg (twice a · w)) (b · u)
          | assoc ((a · u) ⊕ (b · u)) (neg (twice a · w)) (four l · w)
          | dist-r a b u | dist-r (neg (twice a)) (four l) w | neg-l (twice a) w =
          refl

  -- t = delta/2 over the reals. Using delta=2t avoids assuming fractions.
  coefficient-shift : (a b l t : A) →
    reduce (a ⊕ twice t) (b ⊕ neg (twice t)) (l ⊕ t) ≡ reduce a b l
  coefficient-shift a b l t
    rewrite shuffle a (twice t) b (neg (twice t))
          | cancel (twice t) | right-zero (a ⊕ b)
          | twice-add a (twice t) | neg-add (twice a) (four t)
          | four-add l t
          | shuffle (neg (twice a)) (neg (four t)) (four l) (four t)
          | comm (neg (four t)) (four t) | cancel (four t)
          | right-zero (neg (twice a) ⊕ four l) = refl

  action-shift : (a b l t u w : A) →
    raw (a ⊕ twice t) (b ⊕ neg (twice t)) (l ⊕ t) u w ≡ raw a b l u w
  action-shift a b l t u w =
    trans (tensor-reduction (a ⊕ twice t) (b ⊕ neg (twice t)) (l ⊕ t) u w)
      (trans (cong (λ f → eval f u w) (coefficient-shift a b l t))
             (sym (tensor-reduction a b l u w)))

  -- For R_mu_nu = (R/4) g_mu_nu, the contractions obey u = w.
  -- This restricts the two-coefficient action, not the underlying form.
  restricted : Form → A
  restricted (form a b) = a ⊕ b

  background-factorization : (f : Form) (w : A) →
    eval f w w ≡ restricted f · w
  background-factorization (form a b) w = sym (dist-r a b w)

  background-only-shift : (a b t : A) →
    restricted (form (a ⊕ t) (b ⊕ neg t)) ≡ restricted (form a b)
  background-only-shift a b t rewrite shuffle a t b (neg t) | cancel t
    | right-zero (a ⊕ b) = refl

  restricted-action-shift : (a b t w : A) →
    eval (form (a ⊕ t) (b ⊕ neg t)) w w ≡ eval (form a b) w w
  restricted-action-shift a b t w =
    trans (background-factorization (form (a ⊕ t) (b ⊕ neg t)) w)
      (trans (cong (_· w) (background-only-shift a b t))
             (sym (background-factorization (form a b) w)))

  background-polarization-coefficient : (a b l : A) →
    restricted (reduce a b l) ≡ (b ⊕ four l) ⊕ neg a
  background-polarization-coefficient a b l
    rewrite neg-add a a | sym (assoc (neg a) (neg a) (four l))
          | shuffle a b (neg a ⊕ neg a) (four l)
          | sym (assoc a (neg a) (neg a)) | cancel a
          | comm O (neg a) | right-zero (neg a)
          | comm (neg a) (b ⊕ four l) = refl

  -- Electromagnetic coefficient at a point, multiplied by 4:
  -- -h+4 eta Omega. The field family must separately admit this h shift.
  shift-h : A → A → A
  shift-h h etaOmega = h ⊕ neg (four etaOmega)

  em-reduction : (h etaOmega : A) →
    neg h ⊕ four etaOmega ≡ neg (shift-h h etaOmega)
  em-reduction h etaOmega rewrite neg-add h (neg (four etaOmega))
    | neg-neg (four etaOmega) = refl

  module FieldFamily {Site : Set} (Allowed : (Site → A) → Set) where
    shifted : (Site → A) → (Site → A) → Site → A
    shifted h e x = shift-h (h x) (e x)

    record Absorption (h e : Site → A) : Set where
      constructor absorbed
      field
        replacement : Site → A
        in-family : Allowed replacement
        same-coefficient : (x : Site) →
          neg (h x) ⊕ four (e x) ≡ neg (replacement x)

    -- Absorption stays within the chosen family only with closure
    -- under the shift for the specified field e = eta * Omega.
    em-admissible : (h e : Site → A) → Allowed h →
      ((f : Site → A) → Allowed f → Allowed (shifted f e)) →
      Absorption h e
    em-admissible h e member closed =
      absorbed (shifted h e) (closed h member) (λ x → em-reduction (h x) (e x))
