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
module GraphLaplacian where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Sigma using (Σ; _,_)

data Empty : Set where
absurd : {A : Set} → Empty → A
absurd ()

cong : {A B : Set} {a b : A} → (f : A → B) → a ≡ b → f a ≡ f b
cong f refl = refl
sym : {A : Set} {a b : A} → a ≡ b → b ≡ a
sym refl = refl
trans : {A : Set} {a b c : A} → a ≡ b → b ≡ c → a ≡ c
trans refl q = q
subst : {A : Set} (P : A → Set) {a b : A} → a ≡ b → P a → P b
subst P refl p = p

data Fin : Nat → Set where
  fz : {n : Nat} → Fin (suc n)
  fs : {n : Nat} → Fin n → Fin (suc n)

infixr 5 _∷_ _•_
data Vec (A : Set) : Nat → Set where
  [] : Vec A zero
  _∷_ : {n : Nat} → A → Vec A n → Vec A (suc n)

lookup : {A : Set} {n : Nat} → Vec A n → Fin n → A
lookup (a ∷ v) fz = a
lookup (a ∷ v) (fs i) = lookup v i

data Graph (n : Nat) : Set where
  none : Graph n
  _•_ : (Σ (Fin n) (λ _ → Fin n)) → Graph n → Graph n

-- Edges are stored once, with an arbitrary orientation. Step accepts both.
data Step {n : Nat} : Graph n → Fin n → Fin n → Set where
  forward : {i j : Fin n} {es : Graph n} → Step ((i , j) • es) i j
  backward : {i j : Fin n} {es : Graph n} → Step ((i , j) • es) j i
  later : {i j : Fin n} {e : Σ (Fin n) (λ _ → Fin n)} {es : Graph n} →
    Step es i j → Step (e • es) i j

data Path {n : Nat} (g : Graph n) : Fin n → Fin n → Set where
  stay : {i : Fin n} → Path g i i
  travel : {i j k : Fin n} → Step g i j → Path g j k → Path g i k

Connected : {n : Nat} → Graph n → Set
Connected {n} g = (i j : Fin n) → Path g i j

record RingLaws (A : Set) : Set where
  infixl 6 _⊕_
  infixl 7 _·_
  field
    O : A
    _⊕_ _·_ : A → A → A
    neg : A → A
    assoc : (a b c : A) → (a ⊕ b) ⊕ c ≡ a ⊕ (b ⊕ c)
    comm : (a b : A) → a ⊕ b ≡ b ⊕ a
    zero-L : (a : A) → O ⊕ a ≡ a
    zero-R : (a : A) → a ⊕ O ≡ a
    cancel : (a : A) → a ⊕ neg a ≡ O
    times-zero : (a : A) → a · O ≡ O
    dist-L : (a b c : A) → a · (b ⊕ c) ≡ (a · b) ⊕ (a · c)
    dist-R : (a b c : A) → (a ⊕ b) · c ≡ (a · c) ⊕ (b · c)
    neg-L : (a b : A) → neg a · b ≡ neg (a · b)
    neg-R : (a b : A) → a · neg b ≡ neg (a · b)

data Dec (P : Set) : Set where
  yes : P → Dec P
  no : (P → Empty) → Dec P

module Finite {A : Set} (laws : RingLaws A) where
  open RingLaws laws
  addV : {n : Nat} → Vec A n → Vec A n → Vec A n
  addV [] [] = []
  addV (a ∷ v) (b ∷ w) = (a ⊕ b) ∷ addV v w

  zeros : (n : Nat) → Vec A n
  zeros zero = []
  zeros (suc n) = O ∷ zeros n

  inject : {n : Nat} → Fin n → A → Vec A n
  inject (fz {n}) d = d ∷ zeros n
  inject (fs i) d = O ∷ inject i d

  sumV : {n : Nat} → Vec A n → A
  sumV [] = O
  sumV (a ∷ v) = a ⊕ sumV v

  dot : {n : Nat} → Vec A n → Vec A n → A
  dot [] [] = O
  dot (a ∷ v) (b ∷ w) = (a · b) ⊕ dot v w

  shuffle : (a b c d : A) → (a ⊕ b) ⊕ (c ⊕ d) ≡ (a ⊕ c) ⊕ (b ⊕ d)
  shuffle a b c d =
    trans (assoc a b (c ⊕ d))
      (trans (cong (a ⊕_)
        (trans (sym (assoc b c d))
          (trans (cong (_⊕ d) (comm b c)) (assoc c b d))))
        (sym (assoc a c (b ⊕ d))))

  sum-add : {n : Nat} (v w : Vec A n) → sumV (addV v w) ≡ sumV v ⊕ sumV w
  sum-add [] [] = sym (zero-L O)
  sum-add (a ∷ v) (b ∷ w) rewrite sum-add v w = shuffle a b (sumV v) (sumV w)

  dot-add : {n : Nat} (x v w : Vec A n) → dot x (addV v w) ≡ dot x v ⊕ dot x w
  dot-add [] [] [] = sym (zero-L O)
  dot-add (a ∷ x) (b ∷ v) (c ∷ w) rewrite dist-L a b c | dot-add x v w =
    shuffle (a · b) (a · c) (dot x v) (dot x w)

  sum-zeros : (n : Nat) → sumV (zeros n) ≡ O
  sum-zeros zero = refl
  sum-zeros (suc n) rewrite zero-L (sumV (zeros n)) = sum-zeros n

  dot-zeros : {n : Nat} (x : Vec A n) → dot x (zeros n) ≡ O
  dot-zeros [] = refl
  dot-zeros (a ∷ x) rewrite times-zero a | dot-zeros x = zero-L O

  sum-inject : {n : Nat} (i : Fin n) (d : A) → sumV (inject i d) ≡ d
  sum-inject (fz {n}) d rewrite sum-zeros n = zero-R d
  sum-inject (fs i) d rewrite sum-inject i d = zero-L d

  dot-inject : {n : Nat} (x : Vec A n) (i : Fin n) (d : A) →
    dot x (inject i d) ≡ lookup x i · d
  dot-inject (a ∷ x) fz d rewrite dot-zeros x = zero-R (a · d)
  dot-inject (a ∷ x) (fs i) d rewrite times-zero a | dot-inject x i d = zero-L (lookup x i · d)

  difference : {n : Nat} → Vec A n → Fin n → Fin n → A
  difference x i j = lookup x i ⊕ neg (lookup x j)

  flux : {n : Nat} → Vec A n → Fin n → Fin n → Vec A n
  flux x i j = addV (inject i (difference x i j)) (inject j (neg (difference x i j)))

  laplacian : {n : Nat} → Graph n → Vec A n → Vec A n
  laplacian {n} none x = zeros n
  laplacian ((i , j) • es) x = addV (flux x i j) (laplacian es x)

  square : A → A
  square a = a · a

  energy : {n : Nat} → Graph n → Vec A n → A
  energy none x = O
  energy ((i , j) • es) x = square (difference x i j) ⊕ energy es x

  flux-zero : {n : Nat} (x : Vec A n) (i j : Fin n) → sumV (flux x i j) ≡ O
  flux-zero x i j with difference x i j
  ... | d rewrite sum-add (inject i d) (inject j (neg d))
      | sum-inject i d | sum-inject j (neg d) = cancel d

  flux-cancellation : {n : Nat} (g : Graph n) (x : Vec A n) → sumV (laplacian g x) ≡ O
  flux-cancellation {n} none x = sum-zeros n
  flux-cancellation ((i , j) • es) x
    rewrite sum-add (flux x i j) (laplacian es x) | flux-zero x i j
          | flux-cancellation es x = zero-L O

  edge-energy : {n : Nat} (x : Vec A n) (i j : Fin n) →
    dot x (flux x i j) ≡ square (difference x i j)
  edge-energy x i j =
    let d = difference x i j; a = lookup x i; b = lookup x j in
    trans (dot-add x (inject i d) (inject j (neg d)))
      (trans (cong (λ w → w ⊕ dot x (inject j (neg d))) (dot-inject x i d))
        (trans (cong ((a · d) ⊕_) (dot-inject x j (neg d)))
          (trans (cong ((a · d) ⊕_) (trans (neg-R b d) (sym (neg-L b d))))
                 (sym (dist-R a (neg b) d)))))

  sum-of-squares : {n : Nat} (g : Graph n) (x : Vec A n) →
    dot x (laplacian g x) ≡ energy g x
  sum-of-squares none x = dot-zeros x
  sum-of-squares ((i , j) • es) x
    rewrite dot-add x (flux x i j) (laplacian es x) | edge-energy x i j
          | sum-of-squares es x = refl

  Always : {n : Nat} → (A → Set) → Vec A n → Set
  Always {n} P x = (i : Fin n) → P (lookup x i)

  Some : {n : Nat} → (A → Set) → Vec A n → Set
  Some {n} P x = Σ (Fin n) (λ i → P (lookup x i))

  search : {n : Nat} (P : A → Set) → ((a : A) → Dec (P a)) →
    (x : Vec A n) → Dec (Some P x)
  search P decide [] = no (λ { (() , _) })
  search P decide (a ∷ x) with decide a
  ... | yes p = yes (fz , p)
  ... | no head with search P decide x
  ...   | yes (i , p) = yes (fs i , p)
  ...   | no tail = no (λ { (fz , p) → head p ; (fs i , p) → tail (i , p) })

  record Cone (P : A → Set) : Set where
    field
      contains-zero : P O
      closed-add : (a b : A) → P a → P b → P (a ⊕ b)
      split-zero : (a b : A) → P a → P b → a ⊕ b ≡ O →
        Σ (a ≡ O) (λ _ → b ≡ O)

  sum-in-cone : {n : Nat} {P : A → Set} → Cone P →
    (x : Vec A n) → Always P x → P (sumV x)
  sum-in-cone cone [] p = Cone.contains-zero cone
  sum-in-cone cone (a ∷ x) p =
    Cone.closed-add cone a (sumV x) (p fz) (sum-in-cone cone x (λ i → p (fs i)))

  sum-zero-pointwise : {n : Nat} {P : A → Set} (cone : Cone P) (x : Vec A n) →
    Always P x → sumV x ≡ O → Always (λ a → a ≡ O) x
  sum-zero-pointwise cone [] p eq ()
  sum-zero-pointwise cone (a ∷ x) p eq i
    with Cone.split-zero cone a (sumV x) (p fz) (sum-in-cone cone x (λ j → p (fs j))) eq
  ... | (head , tail) with i
  ...   | fz = head
  ...   | fs j = sum-zero-pointwise cone x (λ k → p (fs k)) tail j

  record Order : Set₁ where
    field
      NN NP Pos Neg : A → Set
      positive-cone : Cone NN
      negative-cone : Cone NP
      dec-pos : (a : A) → Dec (Pos a)
      dec-neg : (a : A) → Dec (Neg a)
      not-pos-np : (a : A) → (Pos a → Empty) → NP a
      not-neg-nn : (a : A) → (Neg a → Empty) → NN a
      square-nn : (a : A) → NN (square a)
      square-zero : (a : A) → square a ≡ O → a ≡ O
      difference-zero : (a b : A) → a ⊕ neg b ≡ O → a ≡ b

  module Ordered (order : Order) where
    open Order order

    energy-nn : {n : Nat} (g : Graph n) (x : Vec A n) → NN (energy g x)
    energy-nn none x = Cone.contains-zero positive-cone
    energy-nn ((i , j) • es) x =
      Cone.closed-add positive-cone _ _ (square-nn (difference x i j)) (energy-nn es x)

    positive-semidefinite : {n : Nat} (g : Graph n) (x : Vec A n) → NN (dot x (laplacian g x))
    positive-semidefinite g x = subst NN (sym (sum-of-squares g x)) (energy-nn g x)

    edge-equal : {n : Nat} {g : Graph n} (x : Vec A n) →
      energy g x ≡ O → {i j : Fin n} → Step g i j → lookup x i ≡ lookup x j
    edge-equal {g = (i , j) • g} x eq forward with
      Cone.split-zero positive-cone _ _ (square-nn (difference x i j)) (energy-nn g x) eq
    ... | (zero-edge , _) = difference-zero _ _ (square-zero _ zero-edge)
    edge-equal {g = (i , j) • g} x eq backward with
      Cone.split-zero positive-cone _ _ (square-nn (difference x i j)) (energy-nn g x) eq
    ... | (zero-edge , _) = sym (difference-zero _ _ (square-zero _ zero-edge))
    edge-equal {g = (i , j) • g} x eq (later e) with
      Cone.split-zero positive-cone _ _ (square-nn (difference x i j)) (energy-nn g x) eq
    ... | (_ , zero-tail) = edge-equal x zero-tail e

    path-equal : {n : Nat} {g : Graph n} (x : Vec A n) →
      energy g x ≡ O → {i j : Fin n} → Path g i j → lookup x i ≡ lookup x j
    path-equal x eq stay = refl
    path-equal x eq (travel e tail) = trans (edge-equal x eq e) (path-equal x eq tail)

    dot-pointwise-zero : {n : Nat} (x y : Vec A n) →
      Always (λ a → a ≡ O) y → dot x y ≡ O
    dot-pointwise-zero [] [] z = refl
    dot-pointwise-zero (a ∷ x) (b ∷ y) z
      rewrite z fz | times-zero a | dot-pointwise-zero x y (λ i → z (fs i)) = zero-L O

    kernel-is-constant : {n : Nat} (g : Graph n) → Connected g →
      (x : Vec A n) → Always (λ a → a ≡ O) (laplacian g x) →
      (i j : Fin n) → lookup x i ≡ lookup x j
    kernel-is-constant g conn x zeros-on-vertices i j =
      path-equal x (trans (sym (sum-of-squares g x))
        (dot-pointwise-zero x (laplacian g x) zeros-on-vertices)) (conn i j)

    inject-zero : {n : Nat} (i : Fin n) → inject i O ≡ zeros n
    inject-zero fz = refl
    inject-zero (fs i) = cong (O ∷_) (inject-zero i)

    add-zeros : (n : Nat) → addV (zeros n) (zeros n) ≡ zeros n
    add-zeros zero = refl
    add-zeros (suc n) rewrite zero-L O | add-zeros n = refl

    neg-is-zero : neg O ≡ O
    neg-is-zero = trans (sym (zero-L (neg O))) (cancel O)

    constant-kernel-vector : {n : Nat} (g : Graph n) (x : Vec A n) →
      ((i j : Fin n) → lookup x i ≡ lookup x j) → laplacian g x ≡ zeros n
    constant-kernel-vector none x eq = refl
    constant-kernel-vector {n} ((i , j) • g) x eq
      rewrite constant-kernel-vector g x eq | eq i j | cancel (lookup x j)
            | inject-zero i | neg-is-zero | inject-zero j | add-zeros n | add-zeros n = refl
    record BothSigns {n : Nat} (y : Vec A n) : Set where
      constructor both
      field
        positive : Some Pos y
        negative : Some Neg y

    signs : {n : Nat} (g : Graph n) → Connected g →
      (x : Vec A n) (i j : Fin n) → (lookup x i ≡ lookup x j → Empty) →
      BothSigns (laplacian g x)
    signs g conn x i j different = both has-positive has-negative
      where
        y = laplacian g x
        has-positive : Some Pos y
        has-positive with search Pos dec-pos y
        ... | yes p = p
        ... | no absent =
          absurd (different (kernel-is-constant g conn x
            (sum-zero-pointwise negative-cone y
              (λ k → not-pos-np (lookup y k) (λ pp → absent (k , pp)))
              (flux-cancellation g x)) i j))
        has-negative : Some Neg y
        has-negative with search Neg dec-neg y
        ... | yes p = p
        ... | no absent =
          absurd (different (kernel-is-constant g conn x
            (sum-zero-pointwise positive-cone y
              (λ k → not-neg-nn (lookup y k) (λ pp → absent (k , pp)))
              (flux-cancellation g x)) i j))
