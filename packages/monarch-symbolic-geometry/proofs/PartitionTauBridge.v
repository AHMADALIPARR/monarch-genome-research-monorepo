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
From Coq Require Import ZArith List Arith.
Require Import QLAMBoundedTau TauRecurrence PartitionSeries.
Import ListNotations.
Open Scope Z_scope.

(* Reciprocal Euler factor product, with every multiplication truncated.
   This uses QLAM's existing factor, multiplication and truncation. *)
Fixpoint reciprocal_partition (bound m : nat) : poly :=
  match m with
  | O => [(0%nat,1)]
  | S k => poly_trunc bound
    (poly_mul (factor_one_minus (S k)) (reciprocal_partition bound k))
  end.
Definition coeffs (bound : nat) (p : poly) := map (poly_coeff p) (seq 0 bound).
Definition reciprocal_window :=
  reciprocal_partition partition_bound (Nat.pred partition_bound).
Definition unit_coeff (n : nat) : Z := if Nat.eqb n 0 then 1 else 0.

Theorem partition_reciprocal_window :
  coeffs partition_bound
    (poly_trunc partition_bound (poly_mul partition_snapshot reciprocal_window)) =
  map unit_coeff (seq 0 partition_bound).
Proof. vm_compute. reflexivity. Qed.

Definition partition_residual (n : nat) : Z :=
  Z.of_nat n * poly_coeff partition_snapshot n -
  fold_right (fun k acc =>
    sigma1 k * poly_coeff partition_snapshot (n-k)%nat + acc) 0 (seq 1 n).

Theorem partition_divisor_recurrence_window :
  map partition_residual (seq 1 (Nat.pred partition_bound)) =
    repeat 0 (Nat.pred partition_bound).
Proof. vm_compute. reflexivity. Qed.

Fixpoint trunc_power (bound exponent : nat) (p : poly) : poly :=
  match exponent with
  | O => [(0%nat,1)]
  | S k => poly_trunc bound (poly_mul p (trunc_power bound k p))
  end.

(* Delta(q) * P(q)^24 = q, restricted to the already verified tau window. *)
Theorem partition_tau_product_window :
  coeffs TAU_BOUND
    (poly_trunc TAU_BOUND (poly_mul tau_snapshot
      (trunc_power TAU_BOUND 24 (poly_trunc TAU_BOUND partition_snapshot)))) =
  map (fun n => if Nat.eqb n 1 then 1 else 0) (seq 0 TAU_BOUND).
Proof. vm_compute. reflexivity. Qed.

Print Assumptions partition_reciprocal_window.
Print Assumptions partition_divisor_recurrence_window.
Print Assumptions partition_tau_product_window.
