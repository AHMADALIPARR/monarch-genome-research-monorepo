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
From Coq Require Import ZArith Lia List Bool Arith.
Require Import QLAMBoundedTau.
Import ListNotations.
Open Scope Z_scope.

(* Every bound is exclusive. The factor for m>0 contains all terms
   of (1-X^m)^(-1) below that bound. *)
Definition geom_factor (bound m : nat) : poly :=
  match m with
  | O => []
  | S _ => map (fun k => ((k*m)%nat,1))
               (seq 0 (S (Nat.div (Nat.pred bound) m)))
  end.

Fixpoint partition_product (bound parts : nat) : poly :=
  match parts with
  | O => [(0%nat,1)]
  | S m => poly_trunc bound
      (poly_mul (geom_factor bound (S m)) (partition_product bound m))
  end.
Definition partition_series (bound : nat) :=
  poly_trunc bound (partition_product bound (Nat.pred bound)).

(* Independent recurrence; no polynomial coefficient lookup. *)
Definition pent_minus (k : nat) : nat := (k*(3*k-1)/2)%nat.
Definition pent_plus (k : nat) : nat := (k*(3*k+1)/2)%nat.
Definition signed_pent (k : nat) : Z := if Nat.odd k then 1 else -1.
Definition past (xs : list Z) (n g : nat) : Z :=
  if Nat.leb g n then nth (n-g)%nat xs 0 else 0.
Definition pent_step (xs : list Z) (n : nat) : Z :=
  fold_right (fun k acc =>
    signed_pent k * (past xs n (pent_minus k) + past xs n (pent_plus k)) + acc)
    0 (seq 1 n).

Fixpoint pent_table (n : nat) : list Z :=
  match n with
  | O => [1]
  | S k => let xs := pent_table k in xs ++ [pent_step xs (S k)]
  end.
Definition pent_partition (n : nat) : Z := nth n (pent_table n) 0.

Lemma pent_table_length : forall n, length (pent_table n) = S n.
Proof. induction n; [reflexivity|]. cbn [pent_table]. rewrite length_app, IHn. cbn. lia. Qed.

Lemma pent_prefix : forall n k, (k <= n)%nat ->
  nth k (pent_table n) 0 = pent_partition k.
Proof.
  induction n; intros k H.
  - assert (k=0)%nat by lia. subst. reflexivity.
  - destruct (Nat.eq_dec k (S n)) as [->|E]; [reflexivity|].
    cbn [pent_table]. rewrite app_nth1 by (rewrite pent_table_length; lia).
    apply IHn. lia.
Qed.

Theorem pent_recurrence_step : forall n,
  pent_partition (S n) = pent_step (pent_table n) (S n).
Proof.
  intros n. unfold pent_partition. cbn [pent_table].
  rewrite app_nth2 by (rewrite pent_table_length; lia).
  rewrite pent_table_length. now rewrite Nat.sub_diag.
Qed.

Lemma pent_minus_positive : forall k, (0 < k)%nat -> (0 < pent_minus k)%nat.
Proof.
  intros k H. unfold pent_minus. apply Nat.div_str_pos; nia.
Qed.

Lemma pent_plus_positive : forall k, (0 < k)%nat -> (0 < pent_plus k)%nat.
Proof.
  intros k H. unfold pent_plus. apply Nat.div_str_pos; nia.
Qed.

Definition pent_term (p : nat -> Z) (n g : nat) : Z :=
  if Nat.leb g n then p (n-g)%nat else 0.

(* Unbounded recurrence of the executable table, not a proof of Euler's
   infinite-product theorem. The product is cross-checked separately. *)
Theorem pentagonal_recurrence : forall n,
  pent_partition (S n) =
  fold_right (fun k acc =>
    signed_pent k * (pent_term pent_partition (S n) (pent_minus k) +
                     pent_term pent_partition (S n) (pent_plus k)) + acc)
    0 (seq 1 (S n)).
Proof.
  intro n. rewrite pent_recurrence_step. unfold pent_step.
  assert (H : forall g, (0 < g)%nat ->
     past (pent_table n) (S n) g = pent_term pent_partition (S n) g).
  { intros g Hg. unfold past, pent_term.
    destruct (Nat.leb g (S n)) eqn:E; [|reflexivity].
    apply Nat.leb_le in E. apply pent_prefix. lia. }
  assert (L : forall ks, (forall k, In k ks -> (0 < k)%nat) ->
    fold_right (fun k acc =>
       signed_pent k * (past (pent_table n) (S n) (pent_minus k) +
                        past (pent_table n) (S n) (pent_plus k)) + acc) 0 ks =
    fold_right (fun k acc =>
       signed_pent k * (pent_term pent_partition (S n) (pent_minus k) +
                        pent_term pent_partition (S n) (pent_plus k)) + acc) 0 ks).
  { induction ks as [|k ks IH]; intro K; [reflexivity|].
    cbn [fold_right].
    assert (P : (0 < k)%nat) by (apply K; now left).
    rewrite H by now apply pent_minus_positive.
    rewrite H by now apply pent_plus_positive.
    rewrite IH; [reflexivity|]. intros j J. apply K. now right. }
  apply L. intros k K. apply in_seq in K. lia.
Qed.

Definition partition_bound : nat := 65.
Definition partition_snapshot : poly.
Proof. let p := eval vm_compute in (partition_series partition_bound) in exact p. Defined.
Theorem partition_snapshot_exact :
  partition_snapshot = partition_series partition_bound.
Proof. vm_compute. reflexivity. Qed.
Definition partition_window := map (poly_coeff partition_snapshot) (seq 0 partition_bound).
Theorem partition_product_recurrence_window :
  partition_window = pent_table 64.
Proof. vm_compute. reflexivity. Qed.

Theorem partition_fixture :
  firstn 11 partition_window = [1;1;2;3;5;7;11;15;22;30;42].
Proof. vm_compute. reflexivity. Qed.

Definition congruence_check (modulus residue count : nat) :=
  andb (Nat.ltb 0 modulus)
    (forallb (fun k =>
      let n := (modulus*k+residue)%nat in
      andb (Nat.ltb n partition_bound)
        (Z.eqb (poly_coeff partition_snapshot n mod Z.of_nat modulus) 0))
      (seq 0 count)).

Theorem ramanujan_congruence5_window : congruence_check 5 4 13 = true.
Proof. vm_compute. reflexivity. Qed.
Theorem ramanujan_congruence7_window : congruence_check 7 5 9 = true.
Proof. vm_compute. reflexivity. Qed.
Theorem ramanujan_congruence11_window : congruence_check 11 6 6 = true.
Proof. vm_compute. reflexivity. Qed.

(* Explicit nonincreasing positive-part enumeration, independent of q-series
   and the pentagonal implementation. Empty partition counts once for n=0. *)
Fixpoint enumerate_parts (fuel maxpart n : nat) : list (list nat) :=
  match n with
  | O => [[]]
  | S _ =>
    match fuel with
    | O => []
    | S f => flat_map
       (fun k => map (cons k) (enumerate_parts f k (n-k)%nat))
       (seq 1 (Nat.min n maxpart))
    end
  end.
Definition partitions (n : nat) := enumerate_parts n n n.
Definition enumeration_count (n : nat) := Z.of_nat (length (partitions n)).

Theorem partition_enumeration_window :
  map enumeration_count (seq 0 19) = firstn 19 partition_window.
Proof. vm_compute. reflexivity. Qed.

Print Assumptions pent_table_length.
Print Assumptions pent_prefix.
Print Assumptions pent_recurrence_step.
Print Assumptions pent_minus_positive.
Print Assumptions pent_plus_positive.
Print Assumptions pentagonal_recurrence.
Print Assumptions partition_snapshot_exact.
Print Assumptions partition_product_recurrence_window.
Print Assumptions partition_fixture.
Print Assumptions ramanujan_congruence5_window.
Print Assumptions ramanujan_congruence7_window.
Print Assumptions ramanujan_congruence11_window.
Print Assumptions partition_enumeration_window.

Theorem congruence_rejects_outside_window :
  congruence_check 5 4 14 = false /\ congruence_check 0 0 0 = false.
Proof. vm_compute. split; reflexivity. Qed.
Print Assumptions congruence_rejects_outside_window.
