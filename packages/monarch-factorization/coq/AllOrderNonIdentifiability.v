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
From Coq Require Import List Arith Lia QArith Qring.
Require Import TensorTrace BellMixture CoherenceFamily NonIdentifiability CyclicReplica.
Import ListNotations.
Open Scope Q_scope.
Ltac ix4_bound H := unfold ix4 in H; apply in_seq in H.
Lemma bell_projector : forall i j, In i ix4 -> In j ix4 ->
  mul ix4 bell bell i j == 1*bell i j.
Proof.
  intros i j Hi Hj; ix4_bound Hi; ix4_bound Hj.
  destruct i as [|[|[|[|i]]]]; destruct j as [|[|[|[|j]]]]; try lia; reflexivity.
Qed.
Lemma mixture_scaled_projector : forall i j, In i ix4 -> In j ix4 ->
  mul ix4 mixture mixture i j == (1#2)*mixture i j.
Proof.
  intros i j Hi Hj; ix4_bound Hi; ix4_bound Hj.
  destruct i as [|[|[|[|i]]]]; destruct j as [|[|[|[|j]]]]; try lia; reflexivity.
Qed.
Lemma pure00_projector : forall i j, In i ix4 -> In j ix4 ->
  mul ix4 classical00 classical00 i j == 1*classical00 i j.
Proof.
  intros i j Hi Hj; ix4_bound Hi; ix4_bound Hj.
  destruct i as [|[|[|[|i]]]]; destruct j as [|[|[|[|j]]]]; try lia; reflexivity.
Qed.
Lemma pure11_projector : forall i j, In i ix4 -> In j ix4 ->
  mul ix4 classical11 classical11 i j == 1*classical11 i j.
Proof.
  intros i j Hi Hj; ix4_bound Hi; ix4_bound Hj.
  destruct i as [|[|[|[|i]]]]; destruct j as [|[|[|[|j]]]]; try lia; reflexivity.
Qed.
Definition bell_moment n := cyclic_trace ix4 bell (S n).
Definition independent_moment n := cyclic_trace ix4 mixture (S n).
Definition shared_moment (p : Q) n :=
  p*cyclic_trace ix4 classical00 (S n)+(1-p)*cyclic_trace ix4 classical11 (S n).
Theorem bell_all_orders : forall n, bell_moment n == 1.
Proof.
  intros; unfold bell_moment. rewrite (cyclic_scaled_projector nat ix4 bell 1 bell_projector),qpow_one.
  unfold bell; rewrite family_trace_one; ring.
Qed.
Theorem independent_all_orders : forall n, independent_moment n == qpow (1#2) n.
Proof.
  intros; unfold independent_moment. rewrite (cyclic_scaled_projector nat ix4 mixture (1#2) mixture_scaled_projector).
  unfold mixture; rewrite family_trace_one; ring.
Qed.
Theorem shared_all_orders : forall p n, shared_moment p n == 1.
Proof.
  intros; unfold shared_moment.
  rewrite (cyclic_scaled_projector nat ix4 classical00 1 pure00_projector),
          (cyclic_scaled_projector nat ix4 classical11 1 pure11_projector), !qpow_one.
  assert (H0 : trace ix4 classical00 == 1) by reflexivity.
  assert (H1 : trace ix4 classical11 == 1) by reflexivity.
  rewrite H0,H1; ring.
Qed.
Theorem all_order_collision : forall n, bell_moment n == shared_moment (1#2) n.
Proof. intros; rewrite bell_all_orders,shared_all_orders; reflexivity. Qed.

(* An infinite observation is compared pointwise, not by a postulated
   functional extensionality axiom. An observation decoder is required
   to respect equality of the measured records. *)
Definition all_record := (list Q * (nat -> Q))%type.
Definition all_bell : all_record := (z_record bell,bell_moment).
Definition all_shared : all_record := (z_record mixture,shared_moment (1#2)).
Definition same_record (u v : all_record) :=
  fst u=fst v /\ forall n, snd u n == snd v n.
Theorem all_records_collide : same_record all_bell all_shared.
Proof. split; [apply z_record_collision|apply all_order_collision]. Qed.
Theorem no_extensional_all_order_decoder :
  ~ exists dec : all_record -> Q,
    (forall u v, same_record u v -> dec u == dec v) /\
    dec all_bell == 1 /\ dec all_shared == 0.
Proof.
  intros [dec [H [Hb Hm]]].
  pose proof (H all_bell all_shared all_records_collide) as E.
  assert (C : 1==0) by (rewrite <- Hb,E; exact Hm).
  vm_compute in C; discriminate.
Qed.
(* Every finite selected list of orders also gives literally equal records
   after rational canonicalization, so no decoder-extensionality premise
   is required for the finite case. *)
Definition selected_record (orders : list nat) (r : all_record) :=
  fst r ++ map (fun n => Qred (snd r n)) orders.
Theorem selected_records_collide : forall orders,
  selected_record orders all_bell = selected_record orders all_shared.
Proof.
  intro orders; change (z_record bell ++ map (fun n => Qred (bell_moment n)) orders = z_record mixture ++ map (fun n => Qred (shared_moment (1#2) n)) orders). rewrite z_record_collision.
  f_equal. apply map_ext. intro n. apply Qred_complete. apply all_order_collision.
Qed.
Theorem no_selected_order_decoder : forall orders,
  ~ exists dec : list Q -> Q,
  dec (selected_record orders all_bell) == 1 /\
  dec (selected_record orders all_shared) == 0.
Proof.
  intros orders [dec [Hb Hm]]; rewrite selected_records_collide in Hb.
  assert (C : 1==0) by (rewrite <- Hb; exact Hm). vm_compute in C; discriminate.
Qed.

Print Assumptions bell_projector.
Print Assumptions mixture_scaled_projector.
Print Assumptions pure00_projector.
Print Assumptions pure11_projector.
Print Assumptions bell_all_orders.
Print Assumptions independent_all_orders.
Print Assumptions shared_all_orders.
Print Assumptions all_order_collision.
Print Assumptions all_records_collide.
Print Assumptions no_extensional_all_order_decoder.
Print Assumptions selected_records_collide.
Print Assumptions no_selected_order_decoder.
