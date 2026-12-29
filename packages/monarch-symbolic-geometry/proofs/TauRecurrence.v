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
From Coq Require Import ZArith Lia List.
Require Import QLAMBoundedTau.
Import ListNotations.
Open Scope Z_scope.

(* Direct divisor enumeration; independent of the Euler product. *)
Definition sigma1 (n : nat) : Z :=
  fold_right
    (fun d s => if Nat.eqb (Nat.modulo n d) 0 then Z.of_nat d + s else s)
    0 (seq 1 n).

Definition recurrence_ls (coeff : nat -> Z) (n : nat) : Z :=
  fold_right
    (fun k s => sigma1 k * coeff (n-k)%nat + s)
    0 (seq 1 (n-1)).

Definition tau_residual (coeff : nat -> Z) (n : nat) : Z :=
  Z.of_nat (n-1) * coeff n + 24 * recurrence_ls coeff n.

Definition window_indices := seq 2 (TAU_BOUND - 2).

(* Freeze the reference polynomial as a computed Coq value. The equality
   below checks the snapshot against the original implementation. *)
Definition tau_snapshot : poly.
Proof. let p := eval vm_compute in (delta_trunc TAU_BOUND) in exact p. Defined.

Lemma tau_snapshot_exact : tau_snapshot = delta_trunc TAU_BOUND.
Proof. vm_compute. reflexivity. Qed.

Local Opaque delta_trunc.

Definition check_tau_window : bool :=
  forallb (fun n => Z.eqb (tau_residual (poly_coeff tau_snapshot) n) 0) window_indices.

Theorem tau_recurrence_window_computes : check_tau_window = true.
Proof. vm_compute. reflexivity. Qed.

Lemma coeff_agrees_in_window : forall n, (n < TAU_BOUND)%nat ->
  poly_coeff (delta_trunc TAU_BOUND) n = RamanujanTau n.
Proof.
  intros n H. unfold RamanujanTau, tau_bounded.
  apply Nat.ltb_lt in H. symmetry.
  exact (f_equal (fun b : bool => if b then poly_coeff (delta_trunc TAU_BOUND) n else 0) H).
Qed.

Lemma recurrence_ls_ext : forall ks (f g : nat -> Z) n,
  (forall k, In k ks -> f (n-k)%nat = g (n-k)%nat) ->
  fold_right (fun k s => sigma1 k * f (n-k)%nat + s) 0 ks =
  fold_right (fun k s => sigma1 k * g (n-k)%nat + s) 0 ks.
Proof.
  induction ks as [|k ks IH]; intros f g n H.
  - reflexivity.
  - cbn [fold_right].
    rewrite (H k (or_introl eq_refl)).
    rewrite (IH f g n); [reflexivity|].
    intros j Hj. apply H. now right.
Qed.

Theorem tau_recurrence_below_bound : forall n, (2 <= n < TAU_BOUND)%nat ->
  tau_residual RamanujanTau n = 0.
Proof.
  intros n H.
  assert (Hin : In n window_indices).
  { unfold window_indices. apply in_seq. unfold TAU_BOUND in *. lia. }
  pose proof tau_recurrence_window_computes as Checked.
  unfold check_tau_window in Checked.
  apply forallb_forall with (x:=n) in Checked; [|exact Hin].
  apply Z.eqb_eq in Checked.
  rewrite tau_snapshot_exact in Checked.
  unfold tau_residual in Checked |- *.
  rewrite (coeff_agrees_in_window n) in Checked by lia.
  unfold recurrence_ls in Checked |- *.
  rewrite (recurrence_ls_ext (seq 1 (n-1))
             (poly_coeff (delta_trunc TAU_BOUND)) RamanujanTau n) in Checked.
  - exact Checked.
  - intros k Hk. apply in_seq in Hk.
    apply coeff_agrees_in_window. lia.
Qed.

Print Assumptions tau_snapshot_exact.
Print Assumptions tau_recurrence_window_computes.
Print Assumptions tau_recurrence_below_bound.
