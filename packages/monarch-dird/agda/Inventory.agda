{-# OPTIONS --safe --without-K #-}
module Inventory where
open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)

length : List Nat → Nat
length [] = zero
length (_ ∷ xs) = suc (length xs)

sum : List Nat → Nat
sum [] = zero
sum (x ∷ xs) = x + sum xs

pages : List Nat
pages = 30 ∷ 20 ∷ 37 ∷ 32 ∷ 27 ∷ 56 ∷ 29 ∷ 35 ∷ 72 ∷ 27 ∷ 37 ∷ 36 ∷ 33 ∷ 16 ∷ 17 ∷ 32 ∷ 19 ∷ 42 ∷ 44 ∷ 45 ∷ 57 ∷ 38 ∷ 31 ∷ 57 ∷ 55 ∷ 38 ∷ 77 ∷ 57 ∷ 43 ∷ 50 ∷ 46 ∷ 34 ∷ 32 ∷ 31 ∷ 54 ∷ 51 ∷ 36 ∷ []

inventory-count : length pages ≡ 37
inventory-count = refl

inventory-pages : sum pages ≡ 1473
inventory-pages = refl
