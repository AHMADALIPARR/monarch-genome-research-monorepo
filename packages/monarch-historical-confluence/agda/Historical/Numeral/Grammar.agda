{-# OPTIONS --safe --without-K #-}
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
module Historical.Numeral.Grammar where

open import Agda.Builtin.Nat public renaming (Nat to ℕ)
  using (zero; suc; _+_; _*_; _-_)
open import Agda.Builtin.Bool public using (Bool; true; false)
open import Agda.Builtin.Maybe public using (Maybe; just; nothing)
open import Agda.Builtin.Equality public using (_≡_; refl)

infix 4 _≤_
data _≤_ : ℕ → ℕ → Set where
  z≤n : {n : ℕ} → zero ≤ n
  s≤s : {m n : ℕ} → m ≤ n → suc m ≤ suc n

infixr 8 _^_
_^_ : ℕ → ℕ → ℕ
m ^ zero = 1
m ^ suc n = m * (m ^ n)

record ⊤ : Set where
  constructor tt

data Family : Set where
  indoEuropean sumerian austroasiatic afroAsiatic sinoTibetan
    austronesian dravidian uralic altaic isolate : Family

data Base : Set where
  ten twelve twenty sixty : Base

baseValue : Base → ℕ
baseValue ten = 10
baseValue twelve = 12
baseValue twenty = 20
baseValue sixty = 60

data NumStage : Set where
  proto early classical late : NumStage

data Fin : ℕ → Set where
  fzero : {n : ℕ} → Fin (suc n)
  fsuc : {n : ℕ} → Fin n → Fin (suc n)

infixr 5 _∷_
data Vec (A : Set) : ℕ → Set where
  [] : Vec A zero
  _∷_ : {n : ℕ} → A → Vec A n → Vec A (suc n)

lookup : {A : Set} {n : ℕ} → Vec A n → Fin n → A
lookup (x ∷ xs) fzero = x
lookup (x ∷ xs) (fsuc i) = lookup xs i

toFin : (size index : ℕ) → Maybe (Fin size)
toFin zero _ = nothing
toFin (suc size) zero = just fzero
toFin (suc size) (suc index) with toFin size index
... | nothing = nothing
... | just i = just (fsuc i)

unitValue : {n : ℕ} → Fin n → ℕ
unitValue fzero = 1
unitValue (fsuc i) = suc (unitValue i)

unitIndex : (b : Base) → ℕ → Maybe (Fin (baseValue b - 1))
unitIndex b zero = nothing
unitIndex b (suc n) = toFin (baseValue b - 1) n

eqNat : ℕ → ℕ → Bool
eqNat zero zero = true
eqNat zero (suc n) = false
eqNat (suc m) zero = false
eqNat (suc m) (suc n) = eqNat m n

-- Word is an explicit parameter: the grammar does not assume an unavailable
-- phonological Feature representation. Missing lexical forms are typed as nothing.
record Grammar (Word : Set) (f : Family) (b : Base) (s : NumStage) : Set₁ where
  field
    AllowsAdd AllowsMultiply AllowsSubtract : ℕ → ℕ → Set
    BaseName : Maybe Word
    UnitNames : Fin (baseValue b - 1) → Maybe Word
    ExtraAtom : ℕ → Maybe Word
    TeenPattern TensPattern : Fin (baseValue b - 1) → Maybe Word
    ExtraAdd ExtraMultiply ExtraSubtract ExtraPower : ℕ → ℕ → Maybe Word
open Grammar public

-- A one-based unit is looked up only in 1..base-1.
lookupUnit : {Word : Set} {b : Base} →
  (Fin (baseValue b - 1) → Maybe Word) → ℕ → Maybe Word
lookupUnit {b = b} names n with unitIndex b n
... | nothing = nothing
... | just i = names i

-- The base has its own slot. Atomic exceptions outside the base are lexical
-- declarations, rather than unsound proofs that the value is below the radix.
atomName : {Word : Set} {f : Family} {b : Base} {s : NumStage} →
  Grammar Word f b s → ℕ → Maybe Word
atomName {b = b} G n with eqNat n (baseValue b)
... | true = BaseName G
... | false with unitIndex b n
...   | just i = UnitNames G i
...   | nothing = ExtraAtom G n

choose : {A : Set} → Maybe A → Maybe A → Maybe A
choose (just x) _ = just x
choose nothing y = y

-- Only the supplied operand order is licensed by a pattern. Other forms
-- require an independently declared compound label.
addName mulName : {Word : Set} {f : Family} {b : Base} {s : NumStage} →
  Grammar Word f b s → ℕ → ℕ → Maybe Word
addName {b = b} G m n with eqNat n (baseValue b)
... | true = choose (lookupUnit {b = b} (TeenPattern G) m) (ExtraAdd G m n)
... | false = ExtraAdd G m n
mulName {b = b} G m n with eqNat n (baseValue b)
... | true = choose (lookupUnit {b = b} (TensPattern G) m) (ExtraMultiply G m n)
... | false = ExtraMultiply G m n

-- Indexed arithmetic AST. An atom must carry evidence that the exact
-- surface was declared for that value. Arbitrary words cannot be relabelled.
data Numeral {Word : Set} (f : Family) (b : Base) (s : NumStage)
  (G : Grammar Word f b s) : ℕ → Set where
  atom : (surface : Word) (value : ℕ) →
    atomName G value ≡ just surface → Numeral f b s G value
  add : {m n : ℕ} → Numeral f b s G m → Numeral f b s G n →
    AllowsAdd G m n → Numeral f b s G (m + n)
  multiply : {m n : ℕ} → Numeral f b s G m → Numeral f b s G n →
    AllowsMultiply G m n → Numeral f b s G (m * n)
  subtract : {m n : ℕ} → n ≤ m →
    Numeral f b s G m → Numeral f b s G n →
    AllowsSubtract G m n → Numeral f b s G (m - n)
  power : {m n : ℕ} → Numeral f b s G m → Numeral f b s G n →
    Numeral f b s G (m ^ n)

eval : {Word : Set} {f : Family} {b : Base} {s : NumStage}
  {G : Grammar Word f b s} {n : ℕ} → Numeral f b s G n → ℕ
eval (atom _ n _) = n
eval (add a b _) = eval a + eval b
eval (multiply a b _) = eval a * eval b
eval (subtract _ a b _) = eval a - eval b
eval (power a b) = eval a ^ eval b

eval-correct : {Word : Set} {f : Family} {b : Base} {s : NumStage}
  {G : Grammar Word f b s} {n : ℕ} (t : Numeral f b s G n) → eval t ≡ n
eval-correct (atom _ _ _) = refl
eval-correct (add a b _) rewrite eval-correct a | eval-correct b = refl
eval-correct (multiply a b _) rewrite eval-correct a | eval-correct b = refl
eval-correct (subtract _ a b _) rewrite eval-correct a | eval-correct b = refl
eval-correct (power a b) rewrite eval-correct a | eval-correct b = refl

-- Render only explicitly supplied words. Arithmetic validity alone does
-- not certify a historical morphological form.
surface : {Word : Set} {f : Family} {b : Base} {s : NumStage}
  {G : Grammar Word f b s} {n : ℕ} → Numeral f b s G n → Maybe Word
surface (atom w _ _) = just w
surface {G = G} (add {m} {n} _ _ _) = addName G m n
surface {G = G} (multiply {m} {n} _ _ _) = mulName G m n
surface {G = G} (subtract {m} {n} _ _ _ _) = ExtraSubtract G m n
surface {G = G} (power {m} {n} _ _) = ExtraPower G m n

-- Arithmetic permissions mirror the proposed unrestricted arithmetic model.
-- They make no empirical claim about the languages' productive morphology.
allowArithmetic : ℕ → ℕ → Set
allowArithmetic _ _ = ⊤

noForm : {A : Set} → ℕ → Maybe A
noForm _ = nothing

noCompound : {A : Set} → ℕ → ℕ → Maybe A
noCompound _ _ = nothing

-- Proofs for finite unit indexing and lexical evidence.
finOffset : {n : ℕ} → Fin n → ℕ
finOffset fzero = zero
finOffset (fsuc i) = suc (finOffset i)

toFin-roundtrip : {n : ℕ} (i : Fin n) →
  toFin n (finOffset i) ≡ just i
toFin-roundtrip fzero = refl
toFin-roundtrip (fsuc i) rewrite toFin-roundtrip i = refl

unitValue-offset : {n : ℕ} (i : Fin n) →
  unitValue i ≡ suc (finOffset i)
unitValue-offset fzero = refl
unitValue-offset (fsuc i) rewrite unitValue-offset i = refl

unitIndex-roundtrip : (b : Base) (i : Fin (baseValue b - 1)) →
  unitIndex b (unitValue i) ≡ just i
unitIndex-roundtrip b i rewrite unitValue-offset i = toFin-roundtrip i

finOffset-bound : {n : ℕ} (i : Fin n) → suc (finOffset i) ≤ n
finOffset-bound fzero = s≤s z≤n
finOffset-bound (fsuc i) = s≤s (finOffset-bound i)

atom-label-unique : {Word : Set} {f : Family} {b : Base} {s : NumStage}
  {G : Grammar Word f b s} {n : ℕ} {a c : Word} →
  atomName G n ≡ just a → atomName G n ≡ just c → a ≡ c
atom-label-unique {G = G} {n = n} p q with atomName G n
... | nothing with p
...   | ()
atom-label-unique {G = G} {n = n} p q | just _ with p | q
... | refl | refl = refl
