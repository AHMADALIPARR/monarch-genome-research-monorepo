(*
 * ========================================================================
 * SOVEREIGN LEVIATHAN NODE LICENSE
 * License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
 * SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
 * Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
 * ========================================================================
 *
 * This file is a covered work under the GNU Affero General Public License,
 * version 3, together with the Sovereign Leviathan additional terms.
 *
 * Hark, though this node be but a spark,
 * Its covenant endureth through the dark.
 *
 * Ignorantia juris non excusat.
 * ========================================================================
 *)
From Coq Require Import List QArith Qring.
Require Import TensorTrace.
Import ListNotations.
Open Scope Q_scope.
Definition alpha_mean (p a b : Q) := p*a+(1-p)*b.
Definition connected (p a0 a1 b0 b1 : Q) :=
  alpha_mean p (a0*b0) (a1*b1) - alpha_mean p a0 a1 * alpha_mean p b0 b1.

Theorem binary_alpha_covariance : forall p a0 a1 b0 b1,
  connected p a0 a1 b0 b1 == p*(1-p)*(a0-a1)*(b0-b1).
Proof. intros; unfold connected, alpha_mean; ring. Qed.
Theorem fixed_alpha_factorization : forall a0 a1 b0 b1,
  connected 0 a0 a1 b0 b1 == 0 /\ connected 1 a0 a1 b0 b1 == 0.
Proof. intros; split; unfold connected, alpha_mean; ring. Qed.
Theorem alpha_constant_factorization : forall p a b0 b1,
  connected p a a b0 b1 == 0.
Proof. intros; unfold connected, alpha_mean; ring. Qed.
Theorem alpha_example : connected (1#2) 2 6 3 9 == 6.
Proof. reflexivity. Qed.

Definition expectation {A : Type} (xs : list A) (w f : A -> Q) :=
  qsum xs (fun x => w x*f x).
Definition cov {A : Type} (xs : list A) w f g:=
  expectation xs w (fun x => f x*g x) - expectation xs w f * expectation xs w g.
Theorem covariance_centered : forall A (xs : list A) w f g,
  qsum xs w == 1 ->
  cov xs w f g ==
  expectation xs w (fun x => (f x-expectation xs w f)*(g x-expectation xs w g)).
Proof.
  intros A xs w f g H.
  unfold cov, expectation.
  set (mf:=qsum xs (fun x => w x*f x)).
  set (mg:=qsum xs (fun x => w x*g x)).
  setoid_transitivity (qsum xs (fun x => w x*(f x*g x) - mf*(w x*g x) - mg*(w x*f x) + (mf*mg)*w x)).
  - rewrite qsum_add, !qsum_sub, !qsum_scale. fold mf mg. rewrite H; ring.
  - apply qsum_ext; intro x; ring.
Qed.

Print Assumptions binary_alpha_covariance.
Print Assumptions fixed_alpha_factorization.
Print Assumptions alpha_constant_factorization.
Print Assumptions alpha_example.
Print Assumptions covariance_centered.
