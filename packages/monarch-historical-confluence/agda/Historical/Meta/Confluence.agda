-- ========================================================================
-- SOVEREIGN LEVIATHAN NODE LICENSE
-- License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
-- SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
-- Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
-- ========================================================================
-- This file is a covered work under the GNU Affero General Public License,
-- version 3, together with the Sovereign Leviathan additional terms.
-- Hark, though this node be but a spark,
-- Its covenant endureth through the dark.
-- Ignorantia juris non excusat.
-- ========================================================================

{-# OPTIONS --safe --without-K #-}
module Historical.Meta.Confluence where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Sigma using (Σ; _,_; fst; snd)

Rel : Set → Set₁
Rel A = A → A → Set

infixr 4 _×_
_×_ : Set → Set → Set
P × Q = Σ P (λ _ → Q)

flip : {A : Set} → Rel A → Rel A
flip R x y = R y x

data Star {A : Set} (R : Rel A) : A → A → Set where
  done : ∀ {x} → Star R x x
  step : ∀ {x y z} → R x y → Star R y z → Star R x z

append : ∀ {A : Set} {R : Rel A} {x y z} →
  Star R x y → Star R y z → Star R x z
append done q = q
append (step p ps) q = step p (append ps q)

Join : ∀ {A : Set} → Rel A → A → A → Set
Join {A} R y z = Σ A (λ u → Star R y u × Star R z u)

LocalConfluence : ∀ {A : Set} → Rel A → Set
LocalConfluence R = ∀ {x y z} → R x y → R x z → Join R y z

Confluence : ∀ {A : Set} → Rel A → Set
Confluence R = ∀ {x y z} → Star R x y → Star R x z → Join R y z

-- Forward rewriting terminates when the reverse relation is well-founded.
data Acc {A : Set} (R : Rel A) (x : A) : Set where
  acc : (∀ {y} → R y x → Acc R y) → Acc R x

WellFounded : ∀ {A : Set} → Rel A → Set
WellFounded {A} R = (x : A) → Acc R x

Terminates : ∀ {A : Set} → Rel A → Set
Terminates R = WellFounded (flip R)

-- Both recursive calls descend to immediate accessible successors.
-- Join the right branch with the local diamond, then the left branch
-- with the path through the resulting join. No false elimination.
newmanAcc : ∀ {A : Set} {R : Rel A} → LocalConfluence R →
  ∀ {x} → Acc (flip R) x → ∀ {y z} →
  Star R x y → Star R x z → Join R y z
newmanAcc lc a {z = z} done q = z , (q , done)
newmanAcc lc a {y = y} p done = y , (done , p)
newmanAcc {R = R} lc (acc next) (step p ps) (step q qs) =
  let d = lc p q
      e = newmanAcc {R = R} lc (next q) qs (snd (snd d))
      f = newmanAcc {R = R} lc (next p) ps
            (append (fst (snd d)) (snd (snd e)))
  in fst f , (fst (snd f) , append (fst (snd e)) (snd (snd f)))

newmansLemma : ∀ {A : Set} {R : Rel A} →
  Terminates R → LocalConfluence R → Confluence R
newmansLemma {R = R} wf lc {x} p q = newmanAcc {R = R} lc (wf x) p q

data ⊥ : Set where

absurd : ∀ {P : Set} → ⊥ → P
absurd ()

Normal : ∀ {A : Set} → Rel A → A → Set
Normal R x = ∀ {y} → R x y → ⊥

normalPath : ∀ {A : Set} {R : Rel A} {x y} →
  Normal R x → Star R x y → x ≡ y
normalPath n done = refl
normalPath n (step p ps) = absurd (n p)

sym : ∀ {A : Set} {x y : A} → x ≡ y → y ≡ x
sym refl = refl

trans : ∀ {A : Set} {x y z : A} → x ≡ y → y ≡ z → x ≡ z
trans refl q = q

uniqueNormalForms : ∀ {A : Set} {R : Rel A} →
  Confluence R → ∀ {x y z} → Star R x y → Star R x z →
  Normal R y → Normal R z → y ≡ z
uniqueNormalForms cf p q ny nz =
  let j = cf p q
  in trans (normalPath ny (fst (snd j))) (sym (normalPath nz (snd (snd j))))

-- Synthetic rule-order positive control.
data State : Set where
  start left right finish : State

data Diamond : State → State → Set where
  startLeft : Diamond start left
  startRight : Diamond start right
  leftFinish : Diamond left finish
  rightFinish : Diamond right finish

diamondTerminates : Terminates Diamond
diamondTerminates finish = acc (λ ())
diamondTerminates left = acc (λ { leftFinish → acc (λ ()) })
diamondTerminates right = acc (λ { rightFinish → acc (λ ()) })
diamondTerminates start = acc (λ { startLeft → acc (λ { leftFinish → acc (λ ()) })
                                 ; startRight → acc (λ { rightFinish → acc (λ ()) }) })

diamondLocal : LocalConfluence Diamond
diamondLocal startLeft startLeft = left , (done , done)
diamondLocal startLeft startRight = finish , (step leftFinish done , step rightFinish done)
diamondLocal startRight startLeft = finish , (step rightFinish done , step leftFinish done)
diamondLocal startRight startRight = right , (done , done)
diamondLocal leftFinish leftFinish = finish , (done , done)
diamondLocal rightFinish rightFinish = finish , (done , done)

diamondConfluent : Confluence Diamond
diamondConfluent = newmansLemma {R = Diamond} diamondTerminates diamondLocal

diamondFixture : Join Diamond left right
diamondFixture = diamondConfluent (step startLeft done) (step startRight done)

-- Negative control: termination alone does not imply confluence.
data Fork : State → State → Set where
  forkLeft : Fork start left
  forkRight : Fork start right

forkTerminates : Terminates Fork
forkTerminates finish = acc (λ ())
forkTerminates left = acc (λ ())
forkTerminates right = acc (λ ())
forkTerminates start = acc (λ { forkLeft → acc (λ ())
                              ; forkRight → acc (λ ()) })

leftNormal : Normal Fork left
leftNormal ()

rightNormal : Normal Fork right
rightNormal ()

leftNotRight : left ≡ right → ⊥
leftNotRight ()

forkNotConfluent : Confluence Fork → ⊥
forkNotConfluent cf =
  leftNotRight (uniqueNormalForms {R = Fork} cf (step forkLeft done)
    (step forkRight done) leftNormal rightNormal)

forkNotLocal : LocalConfluence Fork → ⊥
forkNotLocal lc = forkNotConfluent (newmansLemma {R = Fork} forkTerminates lc)
