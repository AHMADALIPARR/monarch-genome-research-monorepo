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
Require Import QLAMBoundedTau PartitionSeries.
Import ListNotations.
Open Scope Z_scope.

(* (1+X^m)^(-2) = sum_{k>=0} (-1)^k (k+1) X^(km). *)
Definition alternating (k : nat) : Z := if Nat.odd k then -1 else 1.
Definition inverse_square_coeff (k : nat) : Z :=
  alternating k * Z.of_nat (S k).

Lemma alternating_succ : forall k, alternating (S k) = - alternating k.
Proof.
  intro k. unfold alternating. rewrite Nat.odd_succ, <- Nat.negb_odd.
  destruct (Nat.odd k); reflexivity.
Qed.

Theorem inverse_square_recurrence : forall k,
  inverse_square_coeff (S (S k)) +
  2 * inverse_square_coeff (S k) + inverse_square_coeff k = 0.
Proof.
  intro k. unfold inverse_square_coeff.
  repeat rewrite alternating_succ. repeat rewrite Nat2Z.inj_succ. ring.
Qed.

Theorem inverse_square_initial :
  inverse_square_coeff 0 = 1 /\ inverse_square_coeff 1 = -2.
Proof. split; reflexivity. Qed.

Definition inverse_plus_square (bound m : nat) : poly :=
  match m with
  | O => []
  | S _ => map (fun k => ((k*m)%nat,inverse_square_coeff k))
    (seq 0 (S (Nat.div (Nat.pred bound) m)))
  end.
Definition plus_square (m : nat) : poly :=
  [(0%nat,1); (m,2); ((2*m)%nat,1)].

Fixpoint denominator_inverse (bound n : nat) : poly :=
  match n with
  | O => [(0%nat,1)]
  | S k => poly_trunc bound
      (poly_mul (inverse_plus_square bound (S k)) (denominator_inverse bound k))
  end.

Fixpoint mock_f_terms (bound n : nat) : poly :=
  match n with
  | O => [(0%nat,1)]
  | S k => poly_add (mock_f_terms bound k)
      (poly_trunc bound (poly_shift ((S k)*(S k))%nat (denominator_inverse bound (S k))))
  end.
Definition mock_f_series (bound : nat) : poly :=
  poly_trunc bound (mock_f_terms bound (Nat.sqrt (Nat.pred bound))).
Definition mock_snapshot : poly.
Proof. let p := eval vm_compute in (mock_f_series partition_bound) in exact p. Defined.
Theorem mock_snapshot_exact :
  mock_snapshot = mock_f_series partition_bound.
Proof. vm_compute. reflexivity. Qed.

Definition mock_window := map (poly_coeff mock_snapshot) (seq 0 partition_bound).

Theorem mock_f_fixture :
  firstn 7 mock_window = [1;1;-2;3;-3;3;-5].
Proof. vm_compute. reflexivity. Qed.

Theorem inverse_square_product_window :
  forallb (fun m =>
    let p := poly_trunc partition_bound
              (poly_mul (plus_square m) (inverse_plus_square partition_bound m)) in
    forallb (fun n => Z.eqb (poly_coeff p n) (if Nat.eqb n 0 then 1 else 0))
      (seq 0 partition_bound))
    (seq 1 8) = true.
Proof. vm_compute. reflexivity. Qed.

(* Dyson rank is largest part minus number of parts. Only parity is
   needed, so no truncated natural subtraction is used. *)
Definition rank_even (p : list nat) : bool :=
  Bool.eqb (Nat.odd (hd 0%nat p)) (Nat.odd (length p)).
Definition even_count (ps : list (list nat)) : Z :=
  Z.of_nat (length (filter rank_even ps)).
Definition odd_count (ps : list (list nat)) : Z :=
  Z.of_nat (length (filter (fun p => negb (rank_even p)) ps)).
Definition rank_balance (ps : list (list nat)) : Z :=
  fold_right (fun p z => (if rank_even p then 1 else -1)+z) 0 ps.

Theorem rank_population : forall ps,
  even_count ps + odd_count ps = Z.of_nat (length ps).
Proof.
  induction ps as [|p ps IH]; [reflexivity|].
  unfold even_count, odd_count in *. cbn [filter length].
  destruct (rank_even p); cbn [negb filter length]; rewrite !Nat2Z.inj_succ; lia.
Qed.

Theorem rank_signed_balance : forall ps,
  rank_balance ps = even_count ps - odd_count ps.
Proof.
  induction ps as [|p ps IH]; [reflexivity|].
  unfold even_count, odd_count, rank_balance in *. cbn [fold_right filter].
  destruct (rank_even p); cbn [negb filter length]; rewrite !Nat2Z.inj_succ; lia.
Qed.

Theorem rank_reconstruction : forall ps,
  2 * even_count ps = Z.of_nat (length ps) + rank_balance ps /\
  2 * odd_count ps = Z.of_nat (length ps) - rank_balance ps.
Proof.
  intro ps. pose proof (rank_population ps). pose proof (rank_signed_balance ps). lia.
Qed.

Theorem rank_parity_projection : forall ps,
  Z.odd (rank_balance ps) = Z.odd (Z.of_nat (length ps)).
Proof.
  induction ps as [|p ps IH]; [reflexivity|]. unfold rank_balance in *; cbn [fold_right length].
  rewrite Z.odd_add, Nat2Z.inj_succ, Z.odd_succ, <- Z.negb_odd, IH.
  destruct (rank_even p), (Z.odd (Z.of_nat (length ps))); reflexivity.
Qed.

Theorem mock_rank_window :
  map (fun n => rank_balance (partitions n)) (seq 0 19) = firstn 19 mock_window.
Proof. vm_compute. reflexivity. Qed.

Theorem mock_partition_parity_window :
  map Z.odd mock_window = map Z.odd partition_window.
Proof. vm_compute. reflexivity. Qed.

Theorem mock_partition_distinct :
  poly_coeff mock_snapshot 2 = -2 /\ poly_coeff partition_snapshot 2 = 2.
Proof. vm_compute. split; reflexivity. Qed.

(* Third-order omega(q) has exponent 2n(n+1) and denominator
   (1-q)^2...(1-q^(2n+1))^2. *)
Definition inverse_minus_square (bound m : nat) : poly :=
  poly_trunc bound (poly_mul (geom_factor bound m) (geom_factor bound m)).
Fixpoint odd_denominator_inverse (bound n : nat) : poly :=
  match n with
  | O => inverse_minus_square bound 1
  | S k => poly_trunc bound
      (poly_mul (inverse_minus_square bound (2*(S k)+1)%nat)
                (odd_denominator_inverse bound k))
  end.
Definition omega_exponent (n : nat) : nat := (2*n*(n+1))%nat.
Fixpoint mock_omega_terms (bound n : nat) : poly :=
  match n with
  | O => odd_denominator_inverse bound 0
  | S k => poly_add (mock_omega_terms bound k)
      (poly_trunc bound (poly_shift (omega_exponent (S k))
                                    (odd_denominator_inverse bound (S k))))
  end.
Definition mock_omega_series (bound : nat) : poly :=
  poly_trunc bound (mock_omega_terms bound (Nat.sqrt (Nat.pred bound))).
Definition omega_snapshot : poly.
Proof. let p := eval vm_compute in (mock_omega_series partition_bound) in exact p. Defined.
Theorem omega_snapshot_exact :
  omega_snapshot = mock_omega_series partition_bound.
Proof. vm_compute. reflexivity. Qed.

(* Independent coefficient-only recursion: each odd part size m with
   multiplicity k contributes k+1 choices of two colors. *)
Fixpoint odd_color_coeff (factors degree : nat) : Z :=
  match factors with
  | O => if Nat.eqb degree 0 then 1 else 0
  | S k =>
      let m := (2*k+1)%nat in
      fold_right (fun j acc =>
        Z.of_nat (S j) * odd_color_coeff k (degree-j*m)%nat + acc)
        0 (seq 0 (S (Nat.div degree m)))
  end.
Definition omega_reference (degree : nat) : Z :=
  fold_right (fun n acc =>
    if Nat.leb (omega_exponent n) degree
    then odd_color_coeff (S n) (degree-omega_exponent n)%nat + acc
    else acc) 0 (seq 0 (S (Nat.sqrt degree))).

Definition omega_window := map (poly_coeff omega_snapshot) (seq 0 partition_bound).
Theorem omega_fixture :
  firstn 10 omega_window = [1;2;3;4;6;8;10;14;18;22].
Proof. vm_compute. reflexivity. Qed.
Theorem omega_reference_window :
  omega_window = map omega_reference (seq 0 partition_bound).
Proof. vm_compute. reflexivity. Qed.

Print Assumptions alternating_succ.
Print Assumptions inverse_square_recurrence.
Print Assumptions inverse_square_initial.
Print Assumptions mock_snapshot_exact.
Print Assumptions mock_f_fixture.
Print Assumptions inverse_square_product_window.
Print Assumptions rank_population.
Print Assumptions rank_signed_balance.
Print Assumptions rank_reconstruction.
Print Assumptions rank_parity_projection.
Print Assumptions mock_rank_window.
Print Assumptions mock_partition_parity_window.
Print Assumptions mock_partition_distinct.
Print Assumptions omega_snapshot_exact.
Print Assumptions omega_fixture.
Print Assumptions omega_reference_window.
