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
module InstructionCorrespondence where

open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.List renaming ([] to nil; _∷_ to _∷L_)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _==_)
open import BinaryInvariant using (Bit; O; I; Bits; []; _∷_; xor; xorBits; cancelBits)

Word32 : Set
Word32 = Bits 32

zeroes : (n : Nat) → Bits n
zeroes zero = []
zeroes (suc n) = O ∷ zeroes n

-- RAX is represented as two halves. Every EAX write clears the upper half.
record RAX : Set where
  constructor halves
  field high low : Word32
writeEAX : Word32 → RAX
writeEAX = halves (zeroes 32)

data Op : Set where
  mov xorESI ret : Op

-- A deliberately restricted decoder for these three opcodes and operands.
prepend : Op → Maybe (List Op) → Maybe (List Op)
prepend op nothing = nothing
prepend op (just more) = just (op ∷L more)

decode : List Nat → Maybe (List Op)
decode nil = just nil
decode (b ∷L nil) with b == 195
... | true = just (ret ∷L nil)
... | false = nothing
decode (a ∷L b ∷L rest) with a == 137 | b == 248 | a == 49 | b == 240
... | true | true | _ | _ = prepend mov (decode rest)
... | _ | _ | true | true = prepend xorESI (decode rest)
... | _ | _ | _ | _ = nothing

bytes : List Nat
bytes = 137 ∷L 248 ∷L 49 ∷L 240 ∷L 49 ∷L 240 ∷L 195 ∷L nil

decoded : decode bytes ≡ just (mov ∷L xorESI ∷L xorESI ∷L ret ∷L nil)
decoded = refl

not : Bool → Bool
not true = false
not false = true

isZero : {n : Nat} → Bits n → Bool
isZero [] = true
isZero (O ∷ xs) = isZero xs
isZero (I ∷ _) = false

msb : {n : Nat} → Bits (suc n) → Bool
msb (O ∷ _) = false
msb (I ∷ _) = true

evenParity : {n : Nat} → Bits n → Bool
evenParity [] = true
evenParity (O ∷ xs) = evenParity xs
evenParity (I ∷ xs) = not (evenParity xs)

drop : (m : Nat) → {n : Nat} → Bits (m + n) → Bits n
drop zero xs = xs
drop (suc m) (_ ∷ xs) = drop m xs

-- AF is undefined after XOR; other flag bits are outside this model.
record Flags : Set where
  constructor flags
  field cf oflag sf zf pf : Bool
        af : Maybe Bool

xorFlags : Word32 → Flags
xorFlags w = flags false false (msb w) (isZero w) (evenParity (drop 24 {8} w)) nothing

record State : Set where
  constructor state
  field rax : RAX
        status : Flags
open State

record Inputs : Set where
  constructor inputs
  field edi esi : Word32
open Inputs

exec : Inputs → Op → State → State
exec i mov s = state (writeEAX (edi i)) (status s)
exec i xorESI s = let w = xorBits (RAX.low (rax s)) (esi i)
                  in state (writeEAX w) (xorFlags w)
exec i ret s = s  -- Data/flags projection only; native trace checks return RIP/RSP.

trace : Inputs → List Op → State → List State
trace i nil s = nil
trace i (op ∷L ops) s = let s′ = exec i op s in s′ ∷L trace i ops s′

decodeTrace : Inputs → List Nat → State → Maybe (List State)
decodeTrace i bs s with decode bs
... | nothing = nothing
... | just ops = just (trace i ops s)

-- Proof covers every pair of 32-bit inputs, every initial RAX, and all modeled
-- initial flags. It pins the intermediate value, not just the round trip.
correspondence : (x k : Word32) (initial : State) →
  decodeTrace (inputs x k) bytes initial ≡
    just (state (writeEAX x) (status initial) ∷L
          state (writeEAX (xorBits x k)) (xorFlags (xorBits x k)) ∷L
          state (writeEAX x) (xorFlags x) ∷L
          state (writeEAX x) (xorFlags x) ∷L nil)
correspondence x k initial rewrite cancelBits x k = refl

data Empty : Set where

-- If the first XOR changes x, a return-input/identity intermediate cannot
-- satisfy the forward boundary. Concrete nonzero-key witness below.
topBit : Word32
topBit = I ∷ zeroes 31

identity-witness :
  xorBits (zeroes 32) topBit ≡ zeroes 32 → Empty
identity-witness ()

flags-not-restored :
  Flags.cf (xorFlags topBit) ≡ true → Empty
flags-not-restored ()
