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
From Coq Require Import List Bool Arith Lia ZArith QArith Qring.
Import ListNotations.
Open Scope nat_scope.

Definition parity (xs : list bool) := fold_right xorb false xs.
Definition complement (xs : list bool) := map negb xs.
Definition walk (xs : list bool) :=
  if parity xs then complement xs else xs.

Lemma complement_length : forall xs, length (complement xs) = length xs.
Proof. intros; apply length_map. Qed.

Lemma complement_twice : forall xs, complement (complement xs) = xs.
Proof. induction xs as [|b xs IH]; simpl; [reflexivity|].
  unfold complement in *. simpl. rewrite IH. destruct b; reflexivity.
Qed.

Lemma odd_length_step : forall n, Nat.odd (S n) = negb (Nat.odd n).
Proof. intros n; rewrite Nat.odd_succ, <- Nat.negb_odd. reflexivity. Qed.

Theorem complement_parity : forall xs,
  parity (complement xs) = xorb (parity xs) (Nat.odd (length xs)).
Proof.
  induction xs as [|b xs IH]; [reflexivity|].
  change (xorb (negb b) (parity (complement xs)) =
          xorb (xorb b (parity xs)) (Nat.odd (S (length xs)))).
  rewrite IH, odd_length_step.
  destruct b, (parity xs), (Nat.odd (length xs)); reflexivity.
Qed.

Theorem walk_involution : forall xs, Nat.odd (length xs) = false ->
  walk (walk xs) = xs.
Proof.
  intros xs H. unfold walk. destruct (parity xs) eqn:E; [|now rewrite E].
  rewrite complement_parity, E, H. apply complement_twice.
Qed.

Theorem walk_preserves_parity : forall xs, Nat.odd (length xs) = false ->
  parity (walk xs) = parity xs.
Proof.
  intros xs H; unfold walk. destruct (parity xs) eqn:E; [|exact E].
  now rewrite complement_parity, E, H.
Qed.

Lemma complement_no_fixed : forall b xs, complement (b::xs) <> b::xs.
Proof. intros [] xs H; discriminate. Qed.

Theorem fixed_iff_even : forall xs, walk xs = xs <-> parity xs = false.
Proof.
  intros [|b xs]; [simpl; tauto|].
  unfold walk. destruct (parity (b::xs)) eqn:E.
  - split; [intro H; exfalso; exact (complement_no_fixed b xs H)|discriminate].
  - split; reflexivity.
Qed.

(* Difference walk(x)+x over F2: either the all-one or all-zero word.
   Nilpotence holds at every even length, with no division by two. *)
Definition difference (xs : list bool) := repeat (parity xs) (length xs).
Lemma parity_repeat : forall n b, parity (repeat b n) = andb b (Nat.odd n).
Proof.
  induction n as [|n IH]; intros b; [now destruct b|].
  change (xorb b (parity (repeat b n)) = andb b (Nat.odd (S n))).
  rewrite IH, odd_length_step; destruct b, (Nat.odd n); reflexivity.
Qed.
Theorem difference_nilpotent : forall xs, Nat.odd (length xs) = false ->
  difference (difference xs) = repeat false (length xs).
Proof.
  intros xs H; unfold difference.
  rewrite parity_repeat, repeat_length, H. destruct (parity xs); reflexivity.
Qed.

(* Enumerate every length-n Boolean tuple, including the empty tuple. *)
Fixpoint tuples (n : nat) : list (list bool) :=
  match n with
  | O => [[]]
  | S k => map (cons false) (tuples k) ++ map (cons true) (tuples k)
  end.

Fixpoint count_parity (b : bool) (xs : list (list bool)) : nat :=
  match xs with
  | [] => 0
  | x::rest => (if Bool.eqb (parity x) b then 1 else 0) + count_parity b rest
  end.
Lemma count_append : forall b xs ys,
  count_parity b (xs ++ ys) = count_parity b xs + count_parity b ys.
Proof. intros b xs; induction xs; intros ys; simpl; [reflexivity|rewrite IHxs; lia]. Qed.
Lemma prefix_false_count : forall b xs,
  count_parity b (map (cons false) xs) = count_parity b xs.
Proof. intros b xs; induction xs; simpl; [reflexivity|now rewrite IHxs]. Qed.
Lemma prefix_true_count : forall b xs,
  count_parity b (map (cons true) xs) = count_parity (negb b) xs.
Proof.
  intros b xs; induction xs as [|x xs IH]; [reflexivity|].
  change ((if Bool.eqb (negb (parity x)) b then 1 else 0) +
          count_parity b (map (cons true) xs) =
          (if Bool.eqb (parity x) (negb b) then 1 else 0) + count_parity (negb b) xs).
  rewrite IH. destruct b, (parity x); reflexivity.
Qed.
Lemma parity_count_total : forall xs,
  count_parity false xs + count_parity true xs = length xs.
Proof.
  induction xs as [|x xs IH]; [reflexivity|].
  simpl. destruct (parity x); simpl; lia.
Qed.
Theorem tuple_count : forall n, length (tuples n) = 2^n.
Proof. induction n; [reflexivity|]. cbn [tuples]. rewrite length_app, !length_map, IHn. simpl; lia. Qed.
Theorem parity_half : forall n b, count_parity b (tuples (S n)) = 2^n.
Proof.
  intros n []; cbn [tuples]; rewrite count_append, prefix_false_count, prefix_true_count;
  pose proof (parity_count_total (tuples n)) as H; rewrite tuple_count in H; simpl in *; lia.
Qed.

(* Every odd orbit has exactly one false-leading representative.
   For n+2 bits its representatives are the odd tails of length n+1. *)
Definition orbit_signature (n : nat) : nat * nat :=
  let fixed := count_parity false (tuples (S (S n))) in
  let pairs := count_parity true (tuples (S n)) in
  (fixed+pairs,pairs).
Definition halfturn_signature (n : nat) : nat * nat :=
  (2^(S n),2^(S n)).
Theorem orbit_multiplicities : forall n,
  orbit_signature n = (3*2^n,2^n).
Proof.
  intros n. unfold orbit_signature. rewrite !parity_half.
  simpl. f_equal; lia.
Qed.
Theorem multiplicity_obstruction : forall n,
  orbit_signature n <> halfturn_signature n.
Proof.
  intros n H. rewrite orbit_multiplicities in H. unfold halfturn_signature in H.
  injection H as H1 H2. simpl in H1,H2.
  pose proof (Nat.pow_nonzero 2 n ltac:(lia)). lia.
Qed.

(* Encode a nonempty orbit by orientation and its false-leading word. *)
Definition orient (xs : list bool) : bool * list bool :=
  if hd false xs then (true,complement xs) else (false,xs).
Definition restore (p : bool * list bool) :=
  if fst p then complement (snd p) else snd p.
Definition halfturn (p : bool * list bool) := (negb (fst p),snd p).

Theorem orientation_roundtrip : forall xs, restore (orient xs) = xs.
Proof.
  intros [|[] xs]; cbn [orient restore]; try reflexivity.
  change (complement (complement (true::xs)) = true::xs).
  apply complement_twice.
Qed.
Theorem restricted_intertwiner : forall xs, parity xs = true ->
  orient (walk xs) = halfturn (orient xs).
Proof.
  intros [|[] xs] H; [discriminate| |].
  - unfold walk; rewrite H. change ((false, complement (true::xs)) = (false,complement (true::xs))). reflexivity.
  - unfold walk; rewrite H. change ((true, complement (complement (false::xs))) = (true,false::xs)). now rewrite complement_twice.
Qed.
Theorem orientation_canonical : forall xs,
  parity xs = true -> hd false (snd (orient xs)) = false.
Proof. intros [|[] xs] H; cbn [orient]; reflexivity. Qed.
Theorem orient_injective : forall xs ys, orient xs = orient ys -> xs = ys.
Proof. intros xs ys H; now rewrite <- (orientation_roundtrip xs), <- (orientation_roundtrip ys), H. Qed.

(* An orientation pair forms a two-element complex-permutation orbit.
   These integer identities are the exact blocks of the eigenbasis:
   sum is even, difference odd, and decoding only needs division by 2
   in a field of characteristic different from 2. *)
Open Scope Z_scope.
Definition swap2 (x : Z*Z) := (snd x,fst x).
Definition split2 (x : Z*Z) := (fst x+snd x,fst x-snd x).
Definition join2 (x : Z*Z) := (fst x+snd x,fst x-snd x).
Theorem swap_signed_eigenvectors : forall x,
  split2 (swap2 x) = (fst (split2 x),-snd (split2 x)).
Proof. intros [a b]; unfold swap2,split2; simpl; f_equal; lia. Qed.
Theorem split_decode_doubled : forall x,
  join2 (split2 x) = (2*fst x,2*snd x).
Proof. intros [a b]; change ((a+b+(a-b),a+b-(a-b))=(2*a,2*b)).
  replace (a+b+(a-b)) with (2*a) by ring.
  replace (a+b-(a-b)) with (2*b) by ring. reflexivity. Qed.
Theorem modulo2_eigenvalue_collision : (1 mod 2 = (-1) mod 2)%Z.
Proof. reflexivity. Qed.


Close Scope Z_scope.
Open Scope nat_scope.
Theorem tuple_complete : forall n xs, In xs (tuples n) <-> length xs=n.
Proof.
  induction n as [|n IH]; intros xs.
  - destruct xs; simpl; [tauto|split; [intros [H|[]]; discriminate|discriminate]].
  - cbn [tuples]; rewrite in_app_iff, !in_map_iff.
    split.
    + intros [[x [<- H]]|[x [<- H]]]; apply IH in H; simpl; lia.
    + destruct xs as [|[] xs]; simpl; [discriminate| |].
      * intro H; injection H as H; right; exists xs; split; [reflexivity|now apply IH].
      * intro H; injection H as H; left; exists xs; split; [reflexivity|now apply IH].
Qed.
Lemma prefix_nodup : forall (b : bool) (xs : list (list bool)), NoDup xs -> NoDup (map (cons b) xs).
Proof.
  intros b xs H; induction H as [|x xs Hnot Hnd IH]; simpl; [constructor|].
  constructor; [|exact IH].
  rewrite in_map_iff; intros [y [E Hy]]; inversion E; congruence.
Qed.
Theorem tuple_nodup : forall n, NoDup (tuples n).
Proof.
  induction n as [|n IH]; [repeat constructor; simpl; tauto|].
  cbn [tuples]. apply NoDup_app; try (apply prefix_nodup; exact IH).
  intros a H H'. apply in_map_iff in H,H'.
  destruct H as [x [<- _]], H' as [y [E _]]; discriminate.
Qed.

Definition xor_words (x y : list bool) := map (fun p => xorb (fst p) (snd p)) (combine x y).
Lemma xor_self : forall x, xor_words x x = repeat false (length x).
Proof.
  induction x as [|[] x IH]; [reflexivity| |].
  all: change (false :: xor_words x x = false :: repeat false (length x)); now rewrite IH.
Qed.
Lemma xor_comp : forall x, xor_words (complement x) x = repeat true (length x).
Proof.
  induction x as [|[] x IH]; [reflexivity| |].
  all: change (true :: xor_words (complement x) x = true :: repeat true (length x)); now rewrite IH.
Qed.
Theorem difference_is_xor : forall x, xor_words (walk x) x = difference x.
Proof. intros; unfold walk, difference; destruct (parity x); [apply xor_comp|apply xor_self]. Qed.
Theorem canonical_odd : forall xs, Nat.odd (length xs)=false -> parity xs=true ->
  parity (snd (orient xs)) = true.
Proof.
  intros [|[] xs] H E; [discriminate| |].
  - change (parity (complement (true::xs))=true).
    now rewrite complement_parity, H, E.
  - exact E.
Qed.

Open Scope Z_scope.
Definition cycle_index (half : Z) (side : bool) (j : Z) :=
  if side then half+j else j.
Theorem halfturn_modulo : forall half j side, 0<half -> 0<=j<half ->
  (cycle_index half side j + half) mod (2*half) =
  cycle_index half (negb side) j.
Proof.
  intros half j [] Hh Hj.
  - change ((half+j+half) mod (2*half) = j).
    replace (half+j+half) with (j+1*(2*half)) by ring.
    rewrite Z.mod_add by lia. apply Z.mod_small; lia.
  - change ((j+half) mod (2*half) = half+j).
    rewrite Z.mod_small by lia. ring.
Qed.

Open Scope Q_scope.
Definition radius_record (q : Q) := q + /q.
Definition orientation_record (q : Q) := q - /q.
Theorem reciprocal_radius_invariant : forall q : Q,
  ~ q == 0 -> radius_record (/q) == radius_record q.
Proof. intros q H. unfold radius_record. rewrite Qinv_involutive. ring. Qed.
Theorem reciprocal_orientation_odd : forall q : Q,
  ~ q == 0 -> orientation_record (/q) == -orientation_record q.
Proof. intros q H. unfold orientation_record. rewrite Qinv_involutive. ring. Qed.
Theorem reciprocal_probe_decode : forall q : Q,
  radius_record q + orientation_record q == 2*q.
Proof. intros; unfold radius_record, orientation_record; ring. Qed.
Theorem reciprocal_collision : ~ (2 == /2) /\ radius_record 2 == radius_record (/2).
Proof. split; [vm_compute; discriminate|vm_compute; reflexivity]. Qed.

Print Assumptions complement_parity.
Print Assumptions walk_involution.
Print Assumptions walk_preserves_parity.
Print Assumptions fixed_iff_even.
Print Assumptions difference_nilpotent.
Print Assumptions tuple_count.
Print Assumptions parity_half.
Print Assumptions orbit_multiplicities.
Print Assumptions multiplicity_obstruction.
Print Assumptions orientation_roundtrip.
Print Assumptions restricted_intertwiner.
Print Assumptions orientation_canonical.
Print Assumptions orient_injective.
Print Assumptions swap_signed_eigenvectors.
Print Assumptions split_decode_doubled.
Print Assumptions modulo2_eigenvalue_collision.
Print Assumptions tuple_complete.
Print Assumptions tuple_nodup.
Print Assumptions difference_is_xor.
Print Assumptions canonical_odd.
Print Assumptions halfturn_modulo.
Print Assumptions reciprocal_radius_invariant.
Print Assumptions reciprocal_orientation_odd.
Print Assumptions reciprocal_probe_decode.
Print Assumptions reciprocal_collision.
