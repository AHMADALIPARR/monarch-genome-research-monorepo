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
From Coq Require Import QArith Qring List Bool.
Require Import TensorTrace.
Import ListNotations.
Open Scope Q_scope.

Inductive trit : Set := t0 | t1 | t2.
Definition ix3 := [t0;t1;t2].
Definition add3 (a b : trit) : trit :=
  match a,b with
  | t0,x | x,t0 => x
  | t1,t1 => t2 | t2,t2 => t1 | _,_ => t0
  end.
Definition neg3 (a : trit) := match a with t0=>t0 | t1=>t2 | t2=>t1 end.
Definition sub3 (a b : trit) := add3 a (neg3 b).
Definition eq3 (a b : trit) : bool :=
  match a,b with t0,t0 | t1,t1 | t2,t2 => true | _,_ => false end.
Definition delta (a b : trit) : Q := if eq3 a b then 1 else 0.
Definition digit (a : trit) : Q := match a with t0=>0 | t1=>1 | t2=>2 end.

Record triple := T { first : trit; second : trit; third : trit }.
Definition ix27 := flat_map (fun a => flat_map (fun b => map (T a b) ix3) ix3) ix3.
Definition codeword (s r : trit) := T r (add3 r s) (add3 (add3 r s) s).
Definition label (x : triple) := sub3 (second x) (first x).
Definition valid (x : triple) := eq3 (third x) (add3 (second x) (label x)).
Definition B (x : triple) (i : trit) : Q :=
  if valid x then delta (label x) i else 0.

Theorem codeword_label : forall s r, label (codeword s r) = s.
Proof. destruct s,r; reflexivity. Qed.
Theorem codeword_valid : forall s r, valid (codeword s r) = true.
Proof. destruct s,r; reflexivity. Qed.
Theorem codeword_support : forall x, valid x = true -> x = codeword (label x) (first x).
Proof. intros [a b c]; destruct a,b,c; simpl; intros H; try discriminate; reflexivity. Qed.
Theorem encoding_gram_exact : forall i j,
  qsum ix27 (fun x => B x i * B x j) == 3 * delta i j.
Proof. destruct i,j; vm_compute; reflexivity. Qed.
Theorem encoding_basis_distinct : forall i j r r',
  codeword i r = codeword j r' -> i = j /\ r = r'.
Proof. intros i j r r' H; split.
- apply (f_equal label) in H. now rewrite !codeword_label in H.
- now inversion H.
Qed.

(* The matrix identity uses the unnormalized numerator B; V=B/sqrt(3).
   Density matrices and matrix actions therefore need only rational factors. *)
Definition encoded_direct (rho : mat trit) (x y : triple) : Q :=
  if valid x && valid y then (1#3) * rho (label x) (label y) else 0.
Definition encoded_matrix (rho : mat trit) (x y : triple) : Q :=
  (1#3) * qsum ix3 (fun i => qsum ix3 (fun j => B x i * rho i j * B y j)).

Lemma delta_left : forall i (f : trit -> Q),
  qsum ix3 (fun j => delta i j * f j) == f i.
Proof. destruct i; intro f; cbv beta iota zeta delta [qsum ix3 delta eq3]; ring. Qed.
Lemma delta_right : forall i (f : trit -> Q),
  qsum ix3 (fun j => f j * delta i j) == f i.
Proof. destruct i; intro f; cbv beta iota zeta delta [qsum ix3 delta eq3]; ring. Qed.

Theorem encoded_matrix_identity : forall rho x y,
  encoded_matrix rho x y == encoded_direct rho x y.
Proof.
  intros rho x y. unfold encoded_matrix,encoded_direct,B.
  destruct (valid x) eqn:Ex, (valid y) eqn:Ey; simpl.
  - assert (Hsum : qsum ix3 (fun i => qsum ix3
        (fun j => delta (label x) i * rho i j * delta (label y) j))
        == rho (label x) (label y)).
    { setoid_transitivity (qsum ix3 (fun i => delta (label x) i * rho i (label y))).
      - apply qsum_ext; intro i. exact (delta_right (label y) (fun j => delta (label x) i * rho i j)).
      - exact (delta_left (label x) (fun i => rho i (label y))). }
    now rewrite Hsum.
  - destruct (label x); cbv beta iota zeta delta [qsum ix3 delta eq3]; ring.
  - destruct (label y); cbv beta iota zeta delta [qsum ix3 delta eq3]; ring.
  - cbv beta iota zeta delta [qsum ix3]; ring.
Qed.

Print Assumptions codeword_label.
Print Assumptions codeword_valid.
Print Assumptions codeword_support.
Print Assumptions encoding_gram_exact.
Print Assumptions encoding_basis_distinct.
Print Assumptions delta_left.
Print Assumptions delta_right.
Print Assumptions encoded_matrix_identity.
