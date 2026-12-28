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
module GeometryChannel where

open import Agda.Builtin.Int using (Int; pos)
open import Agda.Builtin.Equality using (_≡_; refl)
open import SubstrateInterface using (Context; context; quiet; dephasing;
  quietContext; noisyContext; staticContext)
open import ChannelWitness using (Matrix; mat; plus; Empty)
open import PhotonResonance using (diagonal)

-- Common denominator unchanged: the second channel is full dephasing.
-- The channel selection is an illustrative environmental assumption.
dephase : Matrix Int → Matrix Int
dephase (mat a b c d) = mat a (pos 0) (pos 0) d

evolve : Context → Matrix Int → Matrix Int
evolve (context a g h quiet) rho = rho
evolve (context a g h dephasing) rho = dephase rho

population-preservation : (c : Context) (rho : Matrix Int) →
  diagonal (evolve c rho) ≡ diagonal rho
population-preservation (context a g h quiet) rho = refl
population-preservation (context a g h dephasing) (mat p q r s) = refl

dephase-idempotent : (rho : Matrix Int) → dephase (dephase rho) ≡ dephase rho
dephase-idempotent (mat a b c d) = refl

fixed-geometry : staticContext quietContext ≡ staticContext noisyContext
fixed-geometry = refl

quiet-coherence : Matrix.b (evolve quietContext plus) ≡ pos 1
quiet-coherence = refl

noisy-coherence : Matrix.b (evolve noisyContext plus) ≡ pos 0
noisy-coherence = refl

same-geometry-different-channel : evolve quietContext plus ≡ evolve noisyContext plus → Empty
same-geometry-different-channel ()
