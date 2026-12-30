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
From Coq Require Import List QArith Qring Psatz.
Require Import TensorTrace AlphaEnsemble BellMixture CoherenceFamily ReplicaSwap.
Open Scope Q_scope.
Definition alpha_matrix {A : Type} (p : Q) (a b : mat A) : mat A :=
  fun i j => alpha_mean p (a i j) (b i j).
Definition shared_swap {A : Type} (ix : list A) p a b :=
  alpha_mean p (replica_swap ix a a) (replica_swap ix b b).
Definition independent_swap {A : Type} (ix : list A) p a b :=
  replica_swap ix (alpha_matrix p a b) (alpha_matrix p a b).
Definition hs_distance2 {A : Type} (ix : list A) (a b : mat A) :=
  qsum ix (fun i => qsum ix (fun j => (a i j-b i j)*(a i j-b i j))).
Definition symmetric {A : Type} (a : mat A) := forall i j, a i j == a j i.

Theorem shared_independent_replica_gap : forall A (ix : list A) p a b,
  symmetric a -> symmetric b ->
  shared_swap ix p a b - independent_swap ix p a b ==
  p*(1-p)*hs_distance2 ix a b.
Proof.
  intros A ix p a b Ha Hb.
  unfold shared_swap, independent_swap, replica_swap, tensor_trace, swap_right, tensor,
    alpha_matrix, alpha_mean, hs_distance2; simpl.
  setoid_transitivity (qsum ix (fun i => p*qsum ix (fun j => a i j*a j i) + (1-p)*qsum ix (fun j => b i j*b j i) - qsum ix (fun j => (p*a i j+(1-p)*b i j)*(p*a j i+(1-p)*b j i)))).
  - rewrite qsum_sub, qsum_add, !qsum_scale; reflexivity.
  - rewrite <- (qsum_scale A ix (p*(1-p)) (fun i => qsum ix (fun j => (a i j-b i j)*(a i j-b i j)))).
    apply qsum_ext; intro i.
    setoid_transitivity (qsum ix (fun j => p*(a i j*a j i)+(1-p)*(b i j*b j i)-(p*a i j+(1-p)*b i j)*(p*a j i+(1-p)*b j i))).
    + rewrite qsum_sub, qsum_add, !qsum_scale; reflexivity.
    + rewrite <- qsum_scale. apply qsum_ext; intro j; rewrite (Ha j i), (Hb j i); ring.
Qed.
Theorem shared_alpha_orthogonal_control :
  shared_swap ix4 (1#2) classical00 classical11 == 1 /\
  independent_swap ix4 (1#2) classical00 classical11 == 1#2.
Proof. split; reflexivity. Qed.
Theorem shared_alpha_gap_exact :
  shared_swap ix4 (1#2) classical00 classical11 -
  independent_swap ix4 (1#2) classical00 classical11 == 1#2.
Proof. reflexivity. Qed.
Theorem shared_alpha_fixed : forall A (ix : list A) a b,
  symmetric a -> symmetric b ->
  shared_swap ix 1 a b == independent_swap ix 1 a b.
Proof.
  intros A ix a b Ha Hb. pose proof (shared_independent_replica_gap A ix 1 a b Ha Hb) as H.
  setoid_replace (1*(1-1)*hs_distance2 ix a b) with 0 in H by ring; lra.
Qed.

Lemma qsum_nonnegative : forall A (ix : list A) f, (forall i, 0<=f i) -> 0<=qsum ix f.
Proof. intros A ix; induction ix; intros f H; simpl; [apply Qle_refl|].
  setoid_replace 0 with (0+0) at 1 by ring. apply Qplus_le_compat; [apply H|apply IHix; exact H].
Qed.
Theorem hs_distance_nonnegative : forall A (ix : list A) a b, 0<=hs_distance2 ix a b.
Proof. intros; unfold hs_distance2; apply qsum_nonnegative; intro; apply qsum_nonnegative; intro; apply square_nonneg_q. Qed.
Theorem shared_purity_at_least_independent : forall A (ix : list A) p a b, symmetric a -> symmetric b -> 0<=p<=1 ->
  0 <= shared_swap ix p a b-independent_swap ix p a b.
Proof. intros; rewrite shared_independent_replica_gap by assumption; apply Qmult_le_0_compat; [apply Qmult_le_0_compat; lra|apply hs_distance_nonnegative]. Qed.

Theorem shared_single_copy_mixture : forall i j, (i<4)%nat -> (j<4)%nat ->
  alpha_matrix (1#2) classical00 classical11 i j == mixture i j.
Proof. intros i j Hi Hj; rewrite mixture_separable_witness by assumption; unfold alpha_matrix, alpha_mean, Qdiv; change (/2) with (1#2); ring. Qed.

Print Assumptions shared_independent_replica_gap.
Print Assumptions shared_alpha_orthogonal_control.
Print Assumptions shared_alpha_gap_exact.
Print Assumptions shared_alpha_fixed.
Print Assumptions hs_distance_nonnegative.
Print Assumptions shared_purity_at_least_independent.
Print Assumptions shared_single_copy_mixture.
