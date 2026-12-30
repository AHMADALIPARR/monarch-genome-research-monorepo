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
From Coq Require Import QArith Qring List ZArith Lia.
Require Import RamanujanSums.
Import ListNotations.
Open Scope Q_scope.

(* A fixed beam is a family of responses to point components.
   The component list is stored in reverse chronological order. *)
Definition component := (nat * Q)%type.
Definition beam := nat -> nat -> Q.
Definition image := nat -> Q.
Fixpoint predict (B : beam) (m : list component) (p : nat) : Q :=
  match m with
  | [] => 0
  | (site,a)::rest => a * B site p + predict B rest p
  end.
Definition record := (list component * image)%type.
Definition initial (dirty : image) : record := ([],dirty).
Definition step (B : beam) (s : record) (c : component) : record :=
  (c :: fst s, fun p => snd s p - snd c * B (fst c) p).
Definition conserved (B : beam) (dirty : image) (s : record) : Prop :=
  forall p, predict B (fst s) p + snd s p == dirty p.

Theorem initial_conserved : forall B dirty, conserved B dirty (initial dirty).
Proof. intros B dirty p; cbn [initial fst snd predict]; ring. Qed.

Theorem clean_step_conservation : forall B dirty s c,
  conserved B dirty s -> conserved B dirty (step B s c).
Proof.
  intros B dirty [m r] [site a] H p.
  specialize (H p); cbn [fst snd] in H.
  cbn [step fst snd predict].
  setoid_replace (a * B site p + predict B m p + (r p - a * B site p))
    with (predict B m p + r p) by ring.
  exact H.
Qed.

Fixpoint replay (B : beam) (s : record) (cs : list component) : record :=
  match cs with [] => s | c::rest => replay B (step B s c) rest end.

Theorem clean_replay_conservation : forall B dirty cs s,
  conserved B dirty s -> conserved B dirty (replay B s cs).
Proof.
  intros B dirty cs; induction cs as [|c cs IH]; intros s H; simpl.
  - exact H.
  - apply IH. now apply clean_step_conservation.
Qed.

Theorem dirty_roundtrip : forall B dirty cs p,
  let s := replay B (initial dirty) cs in
  predict B (fst s) p + snd s p == dirty p.
Proof.
  intros. apply (clean_replay_conservation B dirty cs (initial dirty)).
  apply initial_conserved.
Qed.

Theorem zero_residual_fits_data : forall B dirty s,
  conserved B dirty s -> (forall p, snd s p == 0) ->
  forall p, predict B (fst s) p == dirty p.
Proof.
  intros B dirty s H Hr p. specialize (H p).
  setoid_rewrite Hr in H. setoid_replace (predict B (fst s) p + 0)
    with (predict B (fst s) p) in H by ring. exact H.
Qed.

(* Two-pixel circular convolution by [1,1]. *)
Close Scope Q_scope.
Open Scope Z_scope.
Definition pixel2 := (Z * Z)%type.
Definition observe (x : pixel2) : pixel2 :=
  (fst x + snd x, fst x + snd x).
Definition mode2 (n : Z) : Z := divisor_sum [(1,-1);(2,2)] n.
Definition ramanujan_null : pixel2 := (mode2 0, mode2 1).

Theorem ramanujan_null_mode :
  ramanujan_null = (1,-1) /\ observe ramanujan_null = (0,0).
Proof. split; reflexivity. Qed.

Theorem mode2_period : forall n, mode2 (n+2) = mode2 n.
Proof.
  intros n; unfold mode2; apply divisor_sum_period.
  repeat constructor; simpl; try discriminate; try (exists 2; ring); try (exists 1; ring).
Qed.

Theorem nonnegative_collision :
  (1,0) <> (0,1) /\ observe (1,0) = observe (0,1).
Proof. split; [discriminate|reflexivity]. Qed.

Theorem no_observation_decoder :
  ~ exists decode : pixel2 -> pixel2,
     forall x, 0 <= fst x -> 0 <= snd x -> decode (observe x) = x.
Proof.
  intros [decode H].
  pose proof (H (1,0) ltac:(simpl; lia) ltac:(simpl; lia)) as H1.
  pose proof (H (0,1) ltac:(simpl; lia) ltac:(simpl; lia)) as H2.
  change (decode (1,1) = (1,0)) in H1.
  change (decode (1,1) = (0,1)) in H2.
  congruence.
Qed.

Definition oriented_probe (x : pixel2) : Z := fst x - snd x.
Definition augmented (x : pixel2) : pixel2 :=
  (fst (observe x), oriented_probe x).
Definition decode_twice (y : pixel2) : pixel2 :=
  (fst y + snd y, fst y - snd y).
Theorem independent_probe_roundtrip : forall x,
  decode_twice (augmented x) = (2 * fst x, 2 * snd x).
Proof. intros [a b].
  change ((a+b+(a-b), a+b-(a-b)) = (2*a,2*b)).
  replace (a+b+(a-b)) with (2*a) by ring.
  replace (a+b-(a-b)) with (2*b) by ring. reflexivity.
Qed.
Theorem augmented_injective : forall x y,
  augmented x = augmented y -> x = y.
Proof.
  intros [a b] [c d] H.
  pose proof (f_equal decode_twice H) as K.
  rewrite !independent_probe_roundtrip in K.
  change ((2*a,2*b) = (2*c,2*d)) in K.
  injection K as K1 K2. change (2*a=2*c) in K1. change (2*b=2*d) in K2. assert (a=c) by lia. assert (b=d) by lia. congruence.
Qed.

(* The synthetic runtime beam uses central weight 4 and four unit
   neighbors. Every alternating cell has four opposite neighbors. *)
Definition cross_response (center north south west east : Z) : Z :=
  4*center+north+south+west+east.
Theorem cross_checker_null : forall h, cross_response h (-h) (-h) (-h) (-h) = 0.
Proof. intros; unfold cross_response; ring. Qed.
Theorem cross_checker_collision : forall c h,
  cross_response (c+h) (c-h) (c-h) (c-h) (c-h) = 8*c.
Proof. intros; unfold cross_response; ring. Qed.

Print Assumptions initial_conserved.
Print Assumptions clean_step_conservation.
Print Assumptions clean_replay_conservation.
Print Assumptions dirty_roundtrip.
Print Assumptions zero_residual_fits_data.
Print Assumptions ramanujan_null_mode.
Print Assumptions mode2_period.
Print Assumptions nonnegative_collision.
Print Assumptions no_observation_decoder.
Print Assumptions independent_probe_roundtrip.
Print Assumptions augmented_injective.
Print Assumptions cross_checker_null.
Print Assumptions cross_checker_collision.
