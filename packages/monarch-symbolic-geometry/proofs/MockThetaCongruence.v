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
Require Import QLAMBoundedTau PartitionSeries MockTheta.
Import ListNotations.
Open Scope Z_scope.

Definition congr4 (a b : Z) := exists r : Z, a-b = 4*r.

Lemma congr4_refl : forall a, congr4 a a.
Proof. intro a. exists 0. ring. Qed.
Lemma congr4_add : forall a b c d,
  congr4 a b -> congr4 c d -> congr4 (a+c) (b+d).
Proof. intros a b c d [r Hr] [s Hs]. exists (r+s). lia. Qed.
Lemma congr4_mul : forall a b c d,
  congr4 a b -> congr4 c d -> congr4 (a*c) (b*d).
Proof.
  intros a b c d [r Hr] [s Hs]. exists (r*c+b*s).
  replace (a*c-b*d) with ((a-b)*c+b*(c-d)) by ring.
  rewrite Hr, Hs. ring.
Qed.
Lemma congr4_sum : forall (A : Type) (a b : A -> Z) xs,
  (forall x, In x xs -> congr4 (a x) (b x)) ->
  congr4 (fold_right (fun x z => a x+z) 0 xs)
         (fold_right (fun x z => b x+z) 0 xs).
Proof.
  intros A a b xs. induction xs as [|x xs IH]; intro H; cbn [fold_right].
  - apply congr4_refl.
  - apply congr4_add; [apply H; now left|].
    apply IH. intros y Hy. apply H. now right.
Qed.

(* Positive coefficients of (1-X)^(-2), and the existing signed
   coefficients of (1+X)^(-2). *)
Definition positive_square_coeff (k : nat) : Z := Z.of_nat (S k).
Theorem positive_square_recurrence : forall k,
  positive_square_coeff (S (S k)) -
  2 * positive_square_coeff (S k) + positive_square_coeff k = 0.
Proof. intro k. unfold positive_square_coeff; repeat rewrite Nat2Z.inj_succ; ring. Qed.
Theorem positive_square_initial :
  positive_square_coeff 0 = 1 /\ positive_square_coeff 1 = 2.
Proof. split; reflexivity. Qed.

Theorem inverse_square_congruence4 : forall k,
  congr4 (positive_square_coeff k) (inverse_square_coeff k).
Proof.
  intro k. unfold positive_square_coeff, inverse_square_coeff, alternating.
  destruct (Nat.odd k) eqn:H.
  - apply Nat.odd_spec in H. destruct H as [j Hj].
    exists (Z.of_nat j + 1).
    repeat rewrite Nat2Z.inj_succ.
    replace (Z.of_nat k) with (2*Z.of_nat j+1).
    + ring.
    + rewrite Hj, Nat2Z.inj_add, Nat2Z.inj_mul. reflexivity.
  - exists 0. ring.
Qed.

(* Coefficient of the product of the first m inverse-square factors,
   with a weight function for the multiplicity in each factor.
   The inner index j is bounded by degree/m.  No truncation parameter
   is imposed on the degree of the coefficient itself. *)
Fixpoint square_product_coeff (w : nat -> Z) (m degree : nat) : Z :=
  match m with
  | O => if Nat.eqb degree 0 then 1 else 0
  | S k => fold_right
      (fun j z => w j * square_product_coeff w k (degree-j*S k)%nat + z)
      0 (seq 0 (S (Nat.div degree (S k))))
  end.

Theorem square_product_mod4 : forall m degree,
  congr4 (square_product_coeff positive_square_coeff m degree)
         (square_product_coeff inverse_square_coeff m degree).
Proof.
  induction m as [|m IH]; intro d; cbn [square_product_coeff].
  - apply congr4_refl.
  - apply congr4_sum. intros j _. apply congr4_mul.
    + apply inverse_square_congruence4.
    + apply IH.
Qed.

Definition durfee_term (w : nat -> Z) (n degree : nat) :=
  if Nat.leb (n*n) degree
  then square_product_coeff w n (degree-n*n)%nat else 0.

Lemma durfee_term_outside : forall w n degree, (degree < n)%nat ->
  durfee_term w n degree = 0.
Proof.
  intros w n degree H. unfold durfee_term.
  destruct (Nat.leb (n*n) degree) eqn:E; [apply Nat.leb_le in E; nia|reflexivity].
Qed.

Definition durfee_series (w : nat -> Z) (degree : nat) :=
  fold_right (fun n z => durfee_term w n degree + z) 0 (seq 0 (S degree)).
Definition durfee_partition := durfee_series positive_square_coeff.
Definition durfee_mock_f := durfee_series inverse_square_coeff.

(* All-degree coefficientwise result for the two Durfee expressions.
   The classical equivalence of the positive Durfee expression to the
   unrestricted Euler product is cited separately, not an axiom here. *)
Theorem mock_partition_divisible4 : forall degree,
  congr4 (durfee_partition degree) (durfee_mock_f degree).
Proof.
  intro d. unfold durfee_partition, durfee_mock_f, durfee_series.
  apply congr4_sum. intros n _. unfold durfee_term.
  destruct (Nat.leb (n*n) d); [apply square_product_mod4|apply congr4_refl].
Qed.

Theorem mock_partition_mod4 : forall n,
  durfee_partition n mod 4 = durfee_mock_f n mod 4.
Proof.
  intro n. destruct (mock_partition_divisible4 n) as [r H].
  replace (durfee_partition n) with (durfee_mock_f n+r*4) by lia.
  apply Z.mod_add. discriminate.
Qed.

Theorem mock_partition_mod2 : forall n,
  durfee_partition n mod 2 = durfee_mock_f n mod 2.
Proof.
  intro n. destruct (mock_partition_divisible4 n) as [r H].
  replace (durfee_partition n) with (durfee_mock_f n+(2*r)*2) by lia.
  apply Z.mod_add. discriminate.
Qed.

Definition mock_residual (n : nat) : Z :=
  (durfee_partition n - durfee_mock_f n) / 4.

Theorem mock_residual_integral : forall n,
  durfee_partition n - durfee_mock_f n = 4*mock_residual n.
Proof.
  intro n. destruct (mock_partition_divisible4 n) as [r H].
  unfold mock_residual. rewrite H.
  replace (4*r) with (r*4) at 2 by ring.
  rewrite Z.div_mul by discriminate. ring.
Qed.

Theorem mock_residual_roundtrip : forall n,
  durfee_mock_f n + 4*mock_residual n = durfee_partition n /\
  durfee_partition n - 4*mock_residual n = durfee_mock_f n.
Proof. intro n. pose proof (mock_residual_integral n). lia. Qed.

Theorem mock_partition_mod8_counterexample :
  durfee_partition 2 = 2 /\ durfee_mock_f 2 = -2 /\
  durfee_partition 2 mod 8 <> durfee_mock_f 2 mod 8.
Proof. vm_compute. repeat split; discriminate || reflexivity. Qed.

Theorem residual_fixture :
  map mock_residual (seq 0 7) = [0;0;1;0;2;1;4].
Proof. vm_compute. reflexivity. Qed.

(* Conformance to the production sparse kernels on their declared window.
   The all-degree congruence above concerns the coefficient definitions,
   not an unchecked extrapolation of these bounded comparisons. *)
Theorem durfee_partition_window :
  map durfee_partition (seq 0 partition_bound) = partition_window.
Proof. vm_compute. reflexivity. Qed.

Theorem durfee_mock_f_window :
  map durfee_mock_f (seq 0 partition_bound) = mock_window.
Proof. vm_compute. reflexivity. Qed.

Print Assumptions congr4_refl.
Print Assumptions congr4_add.
Print Assumptions congr4_mul.
Print Assumptions congr4_sum.
Print Assumptions positive_square_recurrence.
Print Assumptions positive_square_initial.
Print Assumptions inverse_square_congruence4.
Print Assumptions square_product_mod4.
Print Assumptions durfee_term_outside.
Print Assumptions mock_partition_divisible4.
Print Assumptions mock_partition_mod4.
Print Assumptions mock_partition_mod2.
Print Assumptions mock_residual_integral.
Print Assumptions mock_residual_roundtrip.
Print Assumptions mock_partition_mod8_counterexample.
Print Assumptions residual_fixture.
Print Assumptions durfee_partition_window.
Print Assumptions durfee_mock_f_window.

(* A shared residue and the relative residual are not by themselves
   sufficient to recover both absolute integer coefficients. *)
Definition relative_record (p f : Z) : Z * Z :=
  (f mod 4, (p-f)/4).
Theorem residual_record_collision :
  (2,-2) <> (6,2) /\ relative_record 2 (-2) = relative_record 6 2.
Proof. vm_compute. split; discriminate || reflexivity. Qed.

(* One additional quotient fixes the common additive ambiguity. *)
Definition decode_record (r q d : Z) : Z * Z :=
  (r+4*q+4*d, r+4*q).
Theorem residue_quotient_roundtrip : forall n,
  decode_record (durfee_mock_f n mod 4) (durfee_mock_f n / 4) (mock_residual n)
    = (durfee_partition n, durfee_mock_f n).
Proof.
  intro n. unfold decode_record.
  pose proof (Z.div_mod (durfee_mock_f n) 4 ltac:(discriminate)) as H.
  pose proof (mock_residual_integral n) as Hr.
  f_equal; lia.
Qed.

Theorem residual_rank_window :
  map (fun n => 2*mock_residual n) (seq 0 19) =
  map (fun n => odd_count (partitions n)) (seq 0 19).
Proof. vm_compute. reflexivity. Qed.

Print Assumptions residual_record_collision.
Print Assumptions residue_quotient_roundtrip.
Print Assumptions residual_rank_window.
