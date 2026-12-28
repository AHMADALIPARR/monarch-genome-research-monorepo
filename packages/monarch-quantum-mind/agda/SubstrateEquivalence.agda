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
module SubstrateEquivalence where

open import Agda.Builtin.Equality using (_≡_; refl)
open import SubstrateInterface using (Substrate; tubulin; posner; dipole; quietContext; Empty)
open import ChannelWitness using (plus)
open import PhotonResonance using (cong; sym; trans)
open import CoherenceIdentifiability using (SpectralContextRecord; recordOf)

-- The selected abstract adapters intentionally share a witness record.
-- This is an existence counterexample, not equivalence of physical substrates.
observe : Substrate → SpectralContextRecord
observe s = recordOf quietContext plus

substrate-record-collision : observe tubulin ≡ observe posner
substrate-record-collision = refl

third-record-collision : observe posner ≡ observe dipole
third-record-collision = refl

labels-distinct : tubulin ≡ posner → Empty
labels-distinct ()

no-substrate-decoder : (decode : SpectralContextRecord → Substrate) →
  decode (observe tubulin) ≡ tubulin →
  decode (observe posner) ≡ posner → Empty
no-substrate-decoder decode a b =
  labels-distinct (trans (sym a) (trans (cong decode substrate-record-collision) b))

record TaggedRecord : Set where
  constructor tagged
  field substrate : Substrate
        record-value : SpectralContextRecord

augment : Substrate → TaggedRecord
augment s = tagged s (observe s)

tagged-left-inverse : (s : Substrate) → TaggedRecord.substrate (augment s) ≡ s
tagged-left-inverse s = refl

tagged-injective : (a b : Substrate) → augment a ≡ augment b → a ≡ b
tagged-injective a b eq = cong TaggedRecord.substrate eq
