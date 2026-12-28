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
module CollectiveField where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.Equality using (_≡_)
open import GraphLaplacian using (Graph; Vec; RingLaws; module Finite)

-- A discretized scalar field on a finite graph; not continuum QFT.
-- All ring assumptions are inherited from the existing verified module.
module Fields {A : Set} (laws : RingLaws A) where
  open RingLaws laws using (O)
  open Finite laws

  field-flux : {n : Nat} (g : Graph n) (x : Vec A n) →
    sumV (laplacian g x) ≡ O
  field-flux = flux-cancellation

  field-energy : {n : Nat} (g : Graph n) (x : Vec A n) →
    dot x (laplacian g x) ≡ energy g x
  field-energy = sum-of-squares
