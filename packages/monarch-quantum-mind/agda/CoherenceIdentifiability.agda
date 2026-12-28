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
module CoherenceIdentifiability where

open import Agda.Builtin.Int using (Int; pos)
open import Agda.Builtin.Equality using (_≡_; refl)
open import SubstrateInterface using (Context; StaticContext; staticContext; quietContext; noisyContext)
open import ChannelWitness using (Matrix; plus; Empty)
open import PhotonResonance using (Pair; diagonal; cong; sym; trans)
open import GeometryChannel using (evolve; same-geometry-different-channel)

record SpectralContextRecord : Set where
  constructor reading
  field
    background : StaticContext
    populations : Pair Int

recordOf : Context → Matrix Int → SpectralContextRecord
recordOf c rho = reading (staticContext c) (diagonal (evolve c rho))

coherence-record-collision : recordOf quietContext plus ≡ recordOf noisyContext plus
coherence-record-collision = refl

no-static-decoder : (decode : SpectralContextRecord → Matrix Int) →
  decode (recordOf quietContext plus) ≡ evolve quietContext plus →
  decode (recordOf noisyContext plus) ≡ evolve noisyContext plus → Empty
no-static-decoder decode a b =
  same-geometry-different-channel
    (trans (sym a) (trans (cong decode coherence-record-collision) b))

coherence-probe : Context → Matrix Int → Int
coherence-probe c rho = Matrix.b (evolve c rho)

probe-quiet : coherence-probe quietContext plus ≡ pos 1
probe-quiet = refl

probe-noisy : coherence-probe noisyContext plus ≡ pos 0
probe-noisy = refl
