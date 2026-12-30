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
Lemma qsum_map : forall A B (xs : list A) (f : A -> B) (g : B -> Q),
  qsum (map f xs) g == qsum xs (fun x => g (f x)).
Proof. intros A B xs; induction xs; intros; simpl; [reflexivity|rewrite IHxs; reflexivity]. Qed.
Lemma qsum_append : forall A (xs ys : list A) f,
  qsum (xs++ys) f == qsum xs f+qsum ys f.
Proof. intros A xs; induction xs; intros; simpl; [ring|rewrite IHxs; ring]. Qed.
Lemma qsum_flatmap : forall A B (xs : list A) (f : A -> list B) (g : B -> Q),
  qsum (flat_map f xs) g == qsum xs (fun x => qsum (f x) g).
Proof. intros A B xs; induction xs; intros; simpl; [reflexivity|rewrite qsum_append,IHxs; reflexivity]. Qed.
Lemma qsum_ext_in : forall A (xs : list A) f g,
  (forall i, In i xs -> f i == g i) -> qsum xs f == qsum xs g.
Proof.
  intros A xs; induction xs as [|a xs IH]; intros f g H; simpl; [reflexivity|].
  rewrite (H a) by (left; reflexivity).
  rewrite IH; [reflexivity|intros; apply H; right; assumption].
Qed.

Fixpoint words {A : Type} (ix : list A) (n : nat) : list (list A) :=
  match n with O => [[]] | S k => flat_map (fun i => map (cons i) (words ix k)) ix end.
Definition rotate {A : Type} (xs : list A) :=
  match xs with [] => [] | h::t => t++[h] end.
Fixpoint tensor_entry {A : Type} (m : mat A) (xs ys : list A) : Q :=
  match xs,ys with
  | i::xs',j::ys' => m i j*tensor_entry m xs' ys'
  | _,_ => 1
  end.
Definition cyclic_trace {A : Type} (ix : list A) (m : mat A) (n : nat) :=
  qsum (words ix n) (fun xs => tensor_entry m xs (rotate xs)).
Fixpoint chain {A : Type} (m : mat A) (i : A) (xs : list A) (j : A) : Q :=
  match xs with [] => m i j | k::rest => m i k*chain m k rest j end.
Fixpoint power1 {A : Type} (ix : list A) (m : mat A) (n : nat) : mat A :=
  match n with O => m | S k => mul ix m (power1 ix m k) end.

Lemma tensor_chain : forall A (m : mat A) i xs j,
  tensor_entry m (i::xs) (xs++[j]) == chain m i xs j.
Proof.
  intros A m i xs; revert i; induction xs as [|k xs IH]; intros i j; simpl.
  - ring.
  - change (m i k * tensor_entry m (k::xs) (xs++[j]) == m i k * chain m k xs j). rewrite IH; reflexivity.
Qed.
Lemma chain_sum_power : forall A (ix : list A) (m : mat A) n i j,
  qsum (words ix n) (fun xs => chain m i xs j) == power1 ix m n i j.
Proof.
  intros A ix m n; induction n as [|n IH]; intros i j; simpl.
  - ring.
  - rewrite qsum_flatmap.
    unfold mul. apply qsum_ext; intro k.
    rewrite qsum_map. simpl. rewrite qsum_scale, IH; reflexivity.
Qed.
(* Positive order n+1. The zero-replica contraction is 1, not dim(A). *)
Theorem cyclic_trace_identity : forall A (ix : list A) (m : mat A) n,
  cyclic_trace ix m (S n) == trace ix (power1 ix m n).
Proof.
  intros; unfold cyclic_trace,trace; simpl.
  rewrite qsum_flatmap. apply qsum_ext; intro i.
  rewrite qsum_map.
  setoid_transitivity (qsum (words ix n) (fun xs => chain m i xs i)).
  - apply qsum_ext; intro xs; change (tensor_entry m (i::xs) (xs++[i]) == chain m i xs i).
    apply tensor_chain.
  - apply chain_sum_power.
Qed.
Fixpoint qpow (x : Q) (n : nat) : Q :=
  match n with O=>1 | S k => x*qpow x k end.
Lemma qpow_one : forall n, qpow 1 n == 1.
Proof. induction n; simpl; [reflexivity|rewrite IHn; ring]. Qed.
Lemma scaled_power : forall A (ix : list A) (m : mat A) (s : Q),
  (forall i j, In i ix -> In j ix -> mul ix m m i j == s*m i j) ->
  forall n i j, In i ix -> In j ix -> power1 ix m n i j == qpow s n*m i j.
Proof.
  intros A ix m s H n; induction n as [|n IH]; intros i j Hi Hj; simpl.
  - ring.
  - unfold mul.
    setoid_transitivity (qsum ix (fun k => qpow s n*(m i k*m k j))).
    + apply qsum_ext_in; intros k Hk. rewrite IH by assumption; ring.
    + rewrite qsum_scale. change (qpow s n*mul ix m m i j == s*qpow s n*m i j).
      rewrite H by assumption; ring.
Qed.
Theorem cyclic_scaled_projector : forall A (ix : list A) (m : mat A) (s : Q),
  (forall i j, In i ix -> In j ix -> mul ix m m i j == s*m i j) ->
  forall n, cyclic_trace ix m (S n) == qpow s n*trace ix m.
Proof.
  intros A ix m s H n. rewrite cyclic_trace_identity.
  unfold trace. rewrite <- qsum_scale.
  apply qsum_ext_in; intros i Hi. apply scaled_power; assumption.
Qed.

(* Direct enumeration of independently drawn labels, not an assumption
   that replicas share a label. A label supplies a matrix per replica. *)
Fixpoint label_weight {A : Type} (p : A -> Q) (labels : list A) : Q :=
  match labels with [] => 1 | a::rest => p a*label_weight p rest end.
Fixpoint labeled_entry {A I : Type} (rho : A -> mat I) (labels : list A) (xs ys : list I) : Q :=
  match labels,xs,ys with
  | a::as_,i::is_,j::js_ => rho a i j*labeled_entry rho as_ is_ js_
  | _,_,_ => 1
  end.
Definition mixture_entry {A I : Type} (labels : list A) p (rho : A -> mat I) : mat I :=
  fun i j => qsum labels (fun a => p a*rho a i j).
Theorem independent_tensor_mixture : forall A I (labels : list A) p (rho : A -> mat I) n xs ys,
  length xs=n -> length ys=n ->
  qsum (words labels n) (fun as_ => label_weight p as_*labeled_entry rho as_ xs ys) ==
  tensor_entry (mixture_entry labels p rho) xs ys.
Proof.
  intros A I labels p rho n; induction n as [|n IH]; intros xs ys Hx Hy.
  - destruct xs,ys; simpl in *; try discriminate; ring.
  - destruct xs as [|i xs],ys as [|j ys]; try discriminate.
    simpl in Hx,Hy; injection Hx as Hx; injection Hy as Hy.
    cbn [words tensor_entry]; rewrite qsum_flatmap. unfold mixture_entry at 1.
    setoid_transitivity (qsum labels (fun a => (p a*rho a i j)*qsum (words labels n) (fun rest => label_weight p rest*labeled_entry rho rest xs ys))).
    + apply qsum_ext; intro a; rewrite qsum_map, <- qsum_scale; apply qsum_ext; intro rest; simpl; ring.
    + setoid_transitivity (qsum labels (fun a => tensor_entry (mixture_entry labels p rho) xs ys*(p a*rho a i j))).
      * apply qsum_ext; intro a; rewrite IH by assumption; ring.
      * rewrite qsum_scale; ring.
Qed.

Print Assumptions qsum_map.
Print Assumptions qsum_flatmap.
Print Assumptions qsum_ext_in.
Print Assumptions tensor_chain.
Print Assumptions chain_sum_power.
Print Assumptions cyclic_trace_identity.
Print Assumptions scaled_power.
Print Assumptions cyclic_scaled_projector.
Print Assumptions independent_tensor_mixture.
