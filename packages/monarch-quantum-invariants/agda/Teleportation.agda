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
module Teleportation where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Int using (Int; pos)
open import Agda.Builtin.Nat using (Nat; _*_)
import ChannelWitness as W
open W using (AdditiveEntries; Matrix; mat; Empty; integers; negI; plus; minus)
import ConditionalRecovery as R

data Bell : Set where
  o00 o01 o10 o11 : Bell

record Ket (A : Set) : Set where
  constructor ket
  field alpha beta : A

record Three (A : Set) : Set where
  constructor amplitudes
  field q000 q001 q010 q011 q100 q101 q110 q111 : A

module Protocol {A : Set} (laws : AdditiveEntries A)
    (neg-involutive : (a : A) →
      AdditiveEntries.neg laws (AdditiveEntries.neg laws a) ≡ a)
    (neg-zero : AdditiveEntries.neg laws (AdditiveEntries.O laws) ≡ AdditiveEntries.O laws) where
  open AdditiveEntries laws

  X Z : Ket A → Ket A
  X (ket a b) = ket b a
  Z (ket a b) = ket a (neg b)

  minusKet : Ket A → Ket A
  minusKet (ket a b) = ket (neg a) (neg b)

  X-involution : (v : Ket A) → X (X v) ≡ v
  X-involution (ket a b) = refl

  Z-involution : (v : Ket A) → Z (Z v) ≡ v
  Z-involution (ket a b) rewrite neg-involutive b = refl

  Pauli-anticommutation : (v : Ket A) → X (Z v) ≡ minusKet (Z (X v))
  Pauli-anticommutation (ket a b) rewrite neg-involutive a = refl

  -- Amplitude numerators in order 000 .. 111. Bell preparation and the
  -- Hadamard each contribute a scalar 1/sqrt(2), giving total factor 1/2.
  bellTensor : Ket A → Three A
  bellTensor (ket a b) = amplitudes a O O a b O O b

  cnot : Three A → Three A
  cnot (amplitudes a b c d e f g h) = amplitudes a b c d g h e f

  hadamardNumerator : Three A → Three A
  hadamardNumerator (amplitudes a b c d e f g h) =
    amplitudes (a ⊕ e) (b ⊕ f) (c ⊕ g) (d ⊕ h)
               (a ⊕ neg e) (b ⊕ neg f) (c ⊕ neg g) (d ⊕ neg h)

  select : Bell → Three A → Ket A
  select o00 (amplitudes a b c d e f g h) = ket a b
  select o01 (amplitudes a b c d e f g h) = ket c d
  select o10 (amplitudes a b c d e f g h) = ket e f
  select o11 (amplitudes a b c d e f g h) = ket g h

  bellBranch : Bell → Ket A → Ket A
  bellBranch i v = select i (hadamardNumerator (cnot (bellTensor v)))

  pauliBranch : Bell → Ket A → Ket A
  pauliBranch o00 v = v
  pauliBranch o01 v = X v
  pauliBranch o10 v = Z v
  pauliBranch o11 v = X (Z v)

  bell-branch-expansion : (i : Bell) (v : Ket A) → bellBranch i v ≡ pauliBranch i v
  bell-branch-expansion o00 (ket a b) rewrite zero-right a | zero-left b = refl
  bell-branch-expansion o01 (ket a b) rewrite zero-left b | zero-right a = refl
  bell-branch-expansion o10 (ket a b) rewrite neg-zero | zero-right a | zero-left (neg b) = refl
  bell-branch-expansion o11 (ket a b) rewrite zero-left (neg b) | neg-zero | zero-right a = refl

  correction : Bell → Ket A → Ket A
  correction o00 v = v
  correction o01 v = X v
  correction o10 v = Z v
  correction o11 v = Z (X v)

  correction-inverts-pauli : (i : Bell) (v : Ket A) → correction i (pauliBranch i v) ≡ v
  correction-inverts-pauli o00 v = refl
  correction-inverts-pauli o01 v = X-involution v
  correction-inverts-pauli o10 v = Z-involution v
  correction-inverts-pauli o11 v = R.trans (R.cong Z (X-involution (Z v))) (Z-involution v)

  conditional-correction : (i : Bell) (v : Ket A) → correction i (bellBranch i v) ≡ v
  conditional-correction i v = R.trans (R.cong (correction i) (bell-branch-expansion i v))
    (correction-inverts-pauli i v)

  amplitudeDenom : Nat
  amplitudeDenom = 2

  probabilityDenom : Nat
  probabilityDenom = amplitudeDenom * amplitudeDenom

  bell-probability-denominator : probabilityDenom ≡ 4
  bell-probability-denominator = refl

  module BornWeight {N : Set} (squaredNorm : A → N) (_⊞_ : N → N → N)
      (swap : (x y : N) → (x ⊞ y) ≡ (y ⊞ x))
      (norm-neg : (x : A) → squaredNorm (neg x) ≡ squaredNorm x) where

    weight : Ket A → N
    weight (ket a b) = squaredNorm a ⊞ squaredNorm b

    pauli-weight : (i : Bell) (v : Ket A) → weight (pauliBranch i v) ≡ weight v
    pauli-weight o00 v = refl
    pauli-weight o01 (ket a b) = swap (squaredNorm b) (squaredNorm a)
    pauli-weight o10 (ket a b) rewrite norm-neg b = refl
    pauli-weight o11 (ket a b) rewrite norm-neg b = swap (squaredNorm b) (squaredNorm a)

    -- Physical branch weight is this numerator divided by probabilityDenom,
    -- so a normalized input gives probability 1/4 at each outcome.
    bell-branch-normalization : (i : Bell) (v : Ket A) → weight (bellBranch i v) ≡ weight v
    bell-branch-normalization i v = R.trans (R.cong weight (bell-branch-expansion i v))
      (pauli-weight i v)

module Density {A : Set} (laws : AdditiveEntries A)
    (neg-involutive : (x : A) →
      AdditiveEntries.neg laws (AdditiveEntries.neg laws x) ≡ x) where
  open AdditiveEntries laws
  open W.Dephase laws using (addM; twice; zConjugate; randomSum; random-dephases)
  open R using (cong; sym; trans)

  xConjugate : Matrix A → Matrix A
  xConjugate (mat a b c d) = mat d c b a

  branch : Bell → Matrix A → Matrix A
  branch o00 m = m
  branch o01 m = xConjugate m
  branch o10 m = zConjugate m
  branch o11 m = xConjugate (zConjugate m)

  fix : Bell → Matrix A → Matrix A
  fix o00 m = m
  fix o01 m = xConjugate m
  fix o10 m = zConjugate m
  fix o11 m = zConjugate (xConjugate m)

  recover-density : (i : Bell) (m : Matrix A) → fix i (branch i m) ≡ m
  recover-density o00 m = refl
  recover-density o01 (mat a b c d) = refl
  recover-density o10 (mat a b c d) rewrite neg-involutive b | neg-involutive c = refl
  recover-density o11 (mat a b c d) rewrite neg-involutive b | neg-involutive c = refl

  sum4 : Matrix A → Matrix A → Matrix A → Matrix A → Matrix A
  sum4 a b c d = addM (addM a b) (addM c d)

  correctedNumerator : Matrix A → Matrix A
  correctedNumerator m = sum4 (fix o00 (branch o00 m)) (fix o10 (branch o10 m))
                              (fix o01 (branch o01 m)) (fix o11 (branch o11 m))

  -- In common denominator 4D the corrected result is 4 times the input at D.
  teleportation-identity : (m : Matrix A) → correctedNumerator m ≡ twice (twice m)
  teleportation-identity (mat a b c d)
    rewrite neg-involutive b | neg-involutive c = refl

  eraseRecord : Matrix A → Matrix A
  eraseRecord m = sum4 (branch o00 m) (branch o10 m) (branch o01 m) (branch o11 m)

  trace : Matrix A → A
  trace (mat a b c d) = a ⊕ d

  mixedNumerator : A → Matrix A
  mixedNumerator t = mat (t ⊕ t) O O (t ⊕ t)

  module NoMessage (assoc : (a b c : A) → ((a ⊕ b) ⊕ c) ≡ (a ⊕ (b ⊕ c)))
      (comm : (a b : A) → (a ⊕ b) ≡ (b ⊕ a)) where

    shuffle : (a b : A) → ((a ⊕ a) ⊕ (b ⊕ b)) ≡ ((a ⊕ b) ⊕ (a ⊕ b))
    shuffle a b = trans (assoc a a (b ⊕ b))
      (trans (cong (a ⊕_) (trans (sym (assoc a b b))
        (trans (cong (_⊕ b) (comm a b)) (assoc b a b))))
        (sym (assoc a b (a ⊕ b))))

    erase-as-sums : (m : Matrix A) → eraseRecord m ≡ addM (randomSum m) (randomSum (xConjugate m))
    erase-as-sums (mat a b c d) = refl

    diagonal-sum : (a d : A) →
      addM (mat (a ⊕ a) O O (d ⊕ d)) (mat (d ⊕ d) O O (a ⊕ a)) ≡ mixedNumerator (a ⊕ d)
    diagonal-sum a d rewrite comm (d ⊕ d) (a ⊕ a) | shuffle a d | zero-left O = refl

    -- At denominator 4D, a unit-trace input therefore gives I/2.
    no-message-marginal : (m : Matrix A) → eraseRecord m ≡ mixedNumerator (trace m)
    no-message-marginal (mat a b c d) =
      trans (erase-as-sums (mat a b c d))
        (trans (cong (λ m → addM m (randomSum (mat d c b a))) (random-dephases a b c d))
          (trans (cong (addM (mat (a ⊕ a) O O (d ⊕ d))) (random-dephases d c b a))
            (diagonal-sum a d)))

    no-signaling : (m n : Matrix A) → trace m ≡ trace n → eraseRecord m ≡ eraseRecord n
    no-signaling m n h =
      trans (no-message-marginal m) (trans (cong mixedNumerator h) (sym (no-message-marginal n)))

module IntegerProtocol = Protocol integers R.negI-involutive refl
module IntegerDensity = Density integers R.negI-involutive

-- For the exact |+> numerator (denominator 2), this output has denominator 8.
uniform-marginal-witness :
  IntegerDensity.eraseRecord plus ≡ mat (pos 4) (pos 0) (pos 0) (pos 4)
uniform-marginal-witness = refl

missing-record-collision : IntegerDensity.eraseRecord plus ≡ IntegerDensity.eraseRecord minus
missing-record-collision = refl

missing-record-noninjectivity :
  (decode : Matrix Int → Matrix Int) →
  decode (IntegerDensity.eraseRecord plus) ≡ plus →
  decode (IntegerDensity.eraseRecord minus) ≡ minus → Empty
missing-record-noninjectivity decode plusOK minusOK =
  R.inputs-distinct (R.trans (R.sym plusOK)
    (R.trans (R.cong decode missing-record-collision) minusOK))
