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
Import ListNotations.
Open Scope Z_scope.

(* A row (d,w) contributes w when d divides the argument.
   For a Ramanujan modulus q the intended weight is d * mu(q/d). *)
Definition divisor_indicator (d n : Z) : Z :=
  if Z.eqb (n mod d) 0 then 1 else 0.

Definition divisor_sum (rows : list (Z * Z)) (n : Z) : Z :=
  fold_right (fun r total => snd r * divisor_indicator (fst r) n + total)
    0 rows.

Theorem divisor_sum_period : forall rows q n,
  Forall (fun r => fst r <> 0 /\ (fst r | q)) rows ->
  divisor_sum rows (n + q) = divisor_sum rows n.
Proof.
  intros rows q n H.
  induction H as [|[d w] rows [Hd [k Hq]] Htail IH].
  - reflexivity.
  - unfold divisor_sum in *; cbn [fold_right fst snd] in *.
    rewrite IH.
    unfold divisor_indicator at 1 2.
    replace (n + q) with (n + k*d) by nia.
    now rewrite Z.mod_add by exact Hd.
Qed.

Lemma divisor_indicator_even : forall d n, d <> 0 ->
  divisor_indicator d (-n) = divisor_indicator d n.
Proof.
  intros d n Hd. unfold divisor_indicator.
  destruct (Z.eqb ((-n) mod d) 0) eqn:Hl;
    destruct (Z.eqb (n mod d) 0) eqn:Hr; try reflexivity.
  - apply Z.eqb_eq in Hl. apply Z.eqb_neq in Hr.
    exfalso. apply Hr. apply Z.mod_divide; [exact Hd|].
    apply Z.mod_divide in Hl; [|exact Hd].
    destruct Hl as [k Hk]. exists (-k). nia.
  - apply Z.eqb_neq in Hl. apply Z.eqb_eq in Hr.
    exfalso. apply Hl. apply Z.mod_divide; [exact Hd|].
    apply Z.mod_divide in Hr; [|exact Hd].
    destruct Hr as [k Hk]. exists (-k). nia.
Qed.

Theorem divisor_sum_even : forall rows n,
  Forall (fun r => fst r <> 0) rows ->
  divisor_sum rows (-n) = divisor_sum rows n.
Proof.
  intros rows n H. induction H as [|[d w] rows Hd Htail IH].
  - reflexivity.
  - unfold divisor_sum in *; cbn [fold_right fst snd] in *.
    rewrite divisor_indicator_even by exact Hd. now rewrite IH.
Qed.

(* d=1 has zero Mobius weight; mu(3)=-1 and mu(1)=1. *)
Definition ramanujan9 := divisor_sum [(3,-3); (9,9)].

Theorem ramanujan9_period : forall n k,
  ramanujan9 (n + k*9) = ramanujan9 n.
Proof.
  intros n k. unfold ramanujan9. apply divisor_sum_period.
  constructor.
  - split; [discriminate|]. exists (3*k). change (k*9 = (3*k)*3). ring.
  - constructor.
    + split; [discriminate|]. now exists k.
    + constructor.
Qed.

Theorem ramanujan9_even : forall n, ramanujan9 (-n) = ramanujan9 n.
Proof.
  intros. unfold ramanujan9. apply divisor_sum_even.
  repeat constructor; discriminate.
Qed.

Definition phases9 : list Z := [0;1;2;3;4;5;6;7;8].

Theorem ramanujan9_values :
  map ramanujan9 phases9 = [6;0;0;-3;0;0;-3;0;0].
Proof. reflexivity. Qed.

(* A point list is projected to one lattice axis as (position, signed weight).
   Shifting a signal shifts its response in phase; this is covariance,
   not invariance of the response at a fixed phase. *)
Definition signature9 (points : list (Z * Z)) (phase : Z) : Z :=
  fold_right (fun p total => snd p * ramanujan9 (fst p - phase) + total)
    0 points.

Theorem signature9_translation : forall points shift phase,
  signature9 (map (fun p => (fst p + shift, snd p)) points) (phase + shift)
  = signature9 points phase.
Proof.
  intros points shift phase. induction points as [|[x w] rest IH].
  - reflexivity.
  - unfold signature9 in *; cbn [map fold_right fst snd] in *.
    replace (x+shift-(phase+shift)) with (x-phase) by ring.
    now rewrite IH.
Qed.

Theorem signature9_phase_period : forall points phase k,
  signature9 points (phase+k*9) = signature9 points phase.
Proof.
  intros points phase k. induction points as [|[x w] rest IH].
  - reflexivity.
  - unfold signature9 in *; cbn [fold_right fst snd] in *.
    replace (x-(phase+k*9)) with (x-phase+(-k)*9) by ring.
    rewrite ramanujan9_period. now rewrite IH.
Qed.

Definition period3_train_a : list (Z*Z) := [(0,1); (3,1); (6,1)].
Definition period3_train_b : list (Z*Z) := [(1,1); (4,1); (7,1)].

(* q=9 observes the primitive-nine component, not every repeating pattern. *)
Theorem signature9_period3_collision :
  period3_train_a <> period3_train_b /\
  map (signature9 period3_train_a) phases9 = [0;0;0;0;0;0;0;0;0] /\
  map (signature9 period3_train_b) phases9 = [0;0;0;0;0;0;0;0;0].
Proof. split; [discriminate|split; reflexivity]. Qed.

Theorem signature9_coordinate_wrap : forall points phase,
  signature9 (map (fun p => (fst p mod 9, snd p)) points) phase
  = signature9 points phase.
Proof.
  intros points phase. induction points as [|[x w] rest IH].
  - reflexivity.
  - unfold signature9 in *; cbn [map fold_right fst snd] in *.
    pose proof (Z.div_mod x 9 ltac:(discriminate)) as H.
    replace (x mod 9-phase) with (x-phase+(-(x/9))*9) by lia.
    rewrite ramanujan9_period. now rewrite IH.
Qed.

Print Assumptions divisor_sum_period.
Print Assumptions divisor_sum_even.
Print Assumptions ramanujan9_period.
Print Assumptions ramanujan9_even.
Print Assumptions ramanujan9_values.
Print Assumptions signature9_translation.
Print Assumptions signature9_phase_period.
Print Assumptions signature9_period3_collision.
Print Assumptions signature9_coordinate_wrap.
