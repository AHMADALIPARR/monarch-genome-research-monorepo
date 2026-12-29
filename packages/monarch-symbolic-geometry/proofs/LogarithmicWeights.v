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
From Coq Require Import ZArith Lia List Sorting.Permutation.
Require Import RamanujanSums.
Import ListNotations.
Open Scope Z_scope.

(* Integer-valued additive factor weights, e.g. a prime valuation.
   This is a finite algebraic model of the log-factor step, not real ln. *)
Fixpoint sum_rows (rows : list (Z * Z)) (f : Z -> Z -> Z) : Z :=
  match rows with
  | [] => 0
  | (u,v)::rest => f u v + sum_rows rest f
  end.

Definition swap_factors (p : Z * Z) : Z * Z := (snd p, fst p).

Lemma sum_rows_ext : forall rows f g,
  (forall u v, In (u,v) rows -> f u v = g u v) ->
  sum_rows rows f = sum_rows rows g.
Proof.
  induction rows as [|[u v] rs IH]; intros f g H.
  - reflexivity.
  - cbn [sum_rows].
    assert (E : f u v = g u v) by (apply H; left; reflexivity).
    assert (T : sum_rows rs f = sum_rows rs g).
    { apply IH. intros x y Hin. apply H. right. exact Hin. }
    now rewrite E, T.
Qed.

Lemma sum_rows_perm : forall (f : Z -> Z -> Z) xs ys,
  Permutation xs ys -> sum_rows xs f = sum_rows ys f.
Proof.
  intros f xs ys H.
  induction H as [|p xs ys H IH|p q xs|xs ys zs H1 IH1 H2 IH2].
  - reflexivity.
  - destruct p as [u v]. cbn [sum_rows]. now rewrite IH.
  - destruct p as [u v], q as [a b]. cbn [sum_rows]. ring.
  - now transitivity (sum_rows ys f).
Qed.

Lemma sum_rows_swap : forall rows f,
  sum_rows (map swap_factors rows) f =
  sum_rows rows (fun u v => f v u).
Proof.
  induction rows as [|[u v] rs IH]; intros f.
  - reflexivity.
  - cbn [map swap_factors fst snd sum_rows]. now rewrite IH.
Qed.

(* The additive factor-weight step underlying R1918 section 3.
   No symmetry of F is required. The hypothesis is local to the input rows. *)
Theorem factor_log_total : forall rows (F : Z -> Z -> Z) (L : Z -> Z) n,
  (forall u v, In (u,v) rows -> L u + L v = L n) ->
  sum_rows rows (fun u v => F u v * L u) +
  sum_rows rows (fun u v => F u v * L v) =
  L n * sum_rows rows F.
Proof.
  induction rows as [|[u v] rs IH]; intros F L n H.
  - cbn [sum_rows]. ring.
  - cbn [sum_rows].
    assert (E : L u + L v = L n) by (apply H; left; reflexivity).
    assert (Ht : forall x y, In (x,y) rs -> L x + L y = L n).
    { intros x y Hin. apply H. right. exact Hin. }
    assert (Head : F u v * L u + F u v * L v = L n * F u v).
    { rewrite <- E. ring. }
    pose proof (IH F L n Ht) as Tail. nia.
Qed.

(* For the half-weight reduction, both swap closure (including
   multiplicities) and symmetry of F are necessary hypotheses here. *)
Theorem factor_log_symmetric : forall rows (F : Z -> Z -> Z) (L : Z -> Z),
  (forall u v, F u v = F v u) ->
  Permutation rows (map swap_factors rows) ->
  sum_rows rows (fun u v => F u v * L u) =
  sum_rows rows (fun u v => F u v * L v).
Proof.
  intros rows F L HF HP.
  pose proof (sum_rows_perm (fun u v => F u v * L u)
                           rows (map swap_factors rows) HP) as E.
  rewrite sum_rows_swap in E.
  transitivity (sum_rows rows (fun u v => F v u * L v)).
  - exact E.
  - apply sum_rows_ext. intros u v _. now rewrite (HF v u).
Qed.

Theorem factor_log_double : forall rows (F : Z -> Z -> Z) (L : Z -> Z) n,
  (forall u v, In (u,v) rows -> L u + L v = L n) ->
  (forall u v, F u v = F v u) ->
  Permutation rows (map swap_factors rows) ->
  2 * sum_rows rows (fun u v => F u v * L u) =
  L n * sum_rows rows F.
Proof.
  intros rows F L n HL HF HP.
  pose proof (factor_log_total rows F L n HL) as T.
  pose proof (factor_log_symmetric rows F L HF HP) as S.
  rewrite <- S in T. lia.
Qed.

Definition ramanujan1 := divisor_sum [(1,1)].
Definition ramanujan3 := divisor_sum [(1,-1);(3,3)].

(* Clear the denominator 9 in the finite divisor-supported expansion
   at n=9. Only d=1,3,9 have nonzero input weights. *)
Theorem factor_expansion9 : forall a b c : Z,
  9 * (a+b+c) =
  ramanujan1 9 * (9*a+3*b+c) +
  ramanujan3 9 * (3*b+c) +
  ramanujan9 9 * c.
Proof.
  intros a b c.
  change (9*(a+b+c) = 1*(9*a+3*b+c)+2*(3*b+c)+6*c).
  ring.
Qed.

Definition factor_rows9 : list (Z * Z) := [(1,9);(3,3);(9,1)].
Definition combined_weight (F : Z -> Z -> Z) (L : Z -> Z) (u v : Z) :=
  (F u v + F v u) * L u.

(* Restricted finite, integer-valued analogue of (3.3), with
   off-divisor contributions set to zero and denominator cleared. *)
Theorem log_factor_expansion9 : forall (F : Z -> Z -> Z) (L : Z -> Z),
  L 1 = 0 -> L 9 = L 3 + L 3 ->
  9 * (L 9 * sum_rows factor_rows9 F) =
  ramanujan1 9 *
    (9*combined_weight F L 1 9 + 3*combined_weight F L 3 3 +
       combined_weight F L 9 1) +
  ramanujan3 9 *
    (3*combined_weight F L 3 3 + combined_weight F L 9 1) +
  ramanujan9 9 * combined_weight F L 9 1.
Proof.
  intros F L H1 H9.
  rewrite <- factor_expansion9.
  unfold factor_rows9, combined_weight.
  cbn [sum_rows]. rewrite H1, H9. ring.
Qed.

(* An asymmetric F at n=9 invalidates the unconditional half-weight step. *)
Definition asymmetric_weight (u v : Z) : Z := u.
Definition valuation3_fixture (u : Z) : Z :=
  if Z.eqb u 9 then 2 else if Z.eqb u 3 then 1 else 0.

Theorem asymmetric_half_weight_counterexample :
  sum_rows factor_rows9 (fun u v => asymmetric_weight u v * valuation3_fixture u) = 21 /\
  sum_rows factor_rows9 (fun u v => asymmetric_weight u v * valuation3_fixture v) = 5.
Proof. split; reflexivity. Qed.

Print Assumptions factor_log_total.
Print Assumptions factor_log_symmetric.
Print Assumptions factor_log_double.
Print Assumptions factor_expansion9.
Print Assumptions log_factor_expansion9.
Print Assumptions asymmetric_half_weight_counterexample.
