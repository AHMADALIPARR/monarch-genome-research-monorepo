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
From Coq Require Import List QArith Qring.
Require Import TensorTrace.
Import ListNotations.
Open Scope Q_scope.

Definition ix2 := [false; true].
Definition identity2 : mat bool := fun i j => if Bool.eqb i j then 1 else 0.
Definition diagonal_projector : mat bool := fun i j => if i && j then 1 else 0.
Definition mixed_basis_projector : mat bool := fun _ _ => 1#2.

Definition same_entries (a b : mat bool) := forall i j, a i j == b i j.

Lemma same_trace : forall a b, same_entries a b -> trace ix2 a == trace ix2 b.
Proof. intros a b E; unfold trace; apply qsum_ext; intro i; apply E. Qed.

Lemma mul_right_respects : forall a b c, same_entries b c ->
  same_entries (mul ix2 a b) (mul ix2 a c).
Proof.
  intros a b c E i j. unfold mul. apply qsum_ext. intro k.
  setoid_rewrite (E k j). reflexivity.
Qed.

Theorem diagonal_idempotent :
  same_entries (mul ix2 diagonal_projector diagonal_projector) diagonal_projector.
Proof. intros [] []; vm_compute; reflexivity. Qed.

Theorem mixed_basis_idempotent :
  same_entries (mul ix2 mixed_basis_projector mixed_basis_projector) mixed_basis_projector.
Proof. intros [] []; vm_compute; reflexivity. Qed.

Theorem diagonal_trace : trace ix2 diagonal_projector == 1.
Proof. vm_compute; reflexivity. Qed.

Theorem mixed_basis_trace : trace ix2 mixed_basis_projector == 1.
Proof. vm_compute; reflexivity. Qed.

Definition determinant2 (a : mat bool) :=
   a false false * a true true - a false true * a true false.
Definition characteristic (a : mat bool) (x : Q) :=
   determinant2 (fun i j => x * identity2 i j - a i j).

Theorem diagonal_characteristic : forall x,
  characteristic diagonal_projector x == x*(x-1).
Proof.
  intro x.
  change ((x*1-0)*(x*1-1)-(x*0-0)*(x*0-0) == x*(x-1)).
  ring.
Qed.

Theorem mixed_basis_characteristic : forall x,
  characteristic mixed_basis_projector x == x*(x-1).
Proof.
  intro x.
  change ((x*1-(1#2))*(x*1-(1#2))-(x*0-(1#2))*(x*0-(1#2))
           == x*(x-1)).
  ring.
Qed.

(* Columns are orthogonal with squared length two, so this rational
   change of basis is proportional to a real orthogonal matrix. *)
Definition change_of_basis : mat bool :=
  fun i j => if i && negb j then -1 else 1.
Definition inverse_basis : mat bool :=
  fun i j => if negb i && j then -(1#2) else 1#2.

Theorem basis_inverse :
  same_entries (mul ix2 change_of_basis inverse_basis) identity2 /\
  same_entries (mul ix2 inverse_basis change_of_basis) identity2.
Proof. split; intros [] []; vm_compute; reflexivity. Qed.

Theorem basis_conjugates :
  same_entries (mul ix2 (mul ix2 change_of_basis diagonal_projector) inverse_basis)
    mixed_basis_projector.
Proof. intros [] []; vm_compute; reflexivity. Qed.

Fixpoint projective_power (p : mat bool) (n : nat) : mat bool :=
  match n with
  | O => identity2
  | S O => p
  | S k => mul ix2 p (projective_power p k)
  end.

Lemma positive_projective_power : forall n p,
  same_entries (mul ix2 p p) p ->
  same_entries (projective_power p (S n)) p.
Proof.
  induction n as [|n IH]; intros p E.
  - intros i j; reflexivity.
  - change (same_entries (mul ix2 p (projective_power p (S n))) p).
    intros i j. transitivity (mul ix2 p p i j).
    + apply mul_right_respects, IH, E.
    + apply E.
Qed.

Theorem positive_moment_collision : forall n,
  trace ix2 (projective_power diagonal_projector (S n)) == 1 /\
  trace ix2 (projective_power mixed_basis_projector (S n)) == 1.
Proof.
  intro n; split.
  - transitivity (trace ix2 diagonal_projector); [|apply diagonal_trace].
    apply same_trace, positive_projective_power, diagonal_idempotent.
  - transitivity (trace ix2 mixed_basis_projector); [|apply mixed_basis_trace].
    apply same_trace, positive_projective_power, mixed_basis_idempotent.
Qed.

(* Projector two-eigenvalue functional calculus. Evaluating a function
   requires only its values a=f(0), b=f(1); no exponential axiom is used. *)
Definition projector_function (p : mat bool) (a b : Q) : mat bool :=
  fun i j => a*(identity2 i j - p i j) + b*p i j.

Theorem spectral_weight_trace_collision : forall a b,
  trace ix2 (projector_function diagonal_projector a b) == a+b /\
  trace ix2 (projector_function mixed_basis_projector a b) == a+b.
Proof.
  intros a b; split.
  - change (a*(1-0)+b*0+(a*(1-1)+b*1+0) == a+b); ring.
  - change (a*(1-(1#2))+b*(1#2)+(a*(1-(1#2))+b*(1#2)+0) == a+b); ring.
Qed.

Definition candidate (c : bool) : mat bool :=
  if c then mixed_basis_projector else diagonal_projector.
Definition spectral_record (p : mat bool) : list Q :=
  map Qred [trace ix2 p; determinant2 p].
Definition spectral_trace_record (weights : list (Q * Q)) (p : mat bool) : list Q :=
  map (fun ab => Qred (trace ix2 (projector_function p (fst ab) (snd ab)))) weights.

Theorem arbitrary_spectral_trace_records_collide : forall weights,
  spectral_trace_record weights diagonal_projector =
  spectral_trace_record weights mixed_basis_projector.
Proof.
  induction weights as [|[a b] rest IH]; cbn [spectral_trace_record map]; [reflexivity|].
  f_equal.
  - apply Qred_complete. destruct (spectral_weight_trace_collision a b) as [A B].
    transitivity (a+b); [exact A|symmetry; exact B].
  - exact IH.
Qed.

Theorem off_diagonal_spectral_response : forall a b,
  projector_function diagonal_projector a b false true == 0 /\
  projector_function mixed_basis_projector a b false true == (b-a)*(1#2).
Proof.
  intros a b; split.
  - change (a*(0-0)+b*0 == 0); ring.
  - change (a*(0-(1#2))+b*(1#2) == (b-a)*(1#2)); ring.
Qed.

Definition fixed_basis_observable : mat bool :=
  fun i j => if negb i && negb j then 1 else 0.
Definition basis_readout (p : mat bool) : Q :=
  trace ix2 (mul ix2 p fixed_basis_observable).

Theorem spectral_record_collision :
  spectral_record diagonal_projector = spectral_record mixed_basis_projector.
Proof. vm_compute; reflexivity. Qed.

Theorem fixed_basis_expectation_separation :
  basis_readout diagonal_projector == 0 /\ basis_readout mixed_basis_projector == 1#2.
Proof. split; vm_compute; reflexivity. Qed.

Theorem no_spectral_decoder :
  ~ exists decode : list Q -> bool, forall c, decode (spectral_record (candidate c)) = c.
Proof.
  intros [decode E].
  specialize (E false) as D; specialize (E true) as M.
  change (decode (spectral_record diagonal_projector) = false) in D.
  change (decode (spectral_record mixed_basis_projector) = true) in M.
  rewrite spectral_record_collision, M in D. discriminate.
Qed.

Theorem no_finite_spectral_trace_decoder : forall weights,
  ~ exists decode : list Q -> bool,
    forall c, decode (spectral_trace_record weights (candidate c)) = c.
Proof.
  intros weights [decode E].
  specialize (E false) as D; specialize (E true) as M.
  change (decode (spectral_trace_record weights diagonal_projector) = false) in D.
  change (decode (spectral_trace_record weights mixed_basis_projector) = true) in M.
  rewrite arbitrary_spectral_trace_records_collide, M in D. discriminate.
Qed.

Definition decode_basis (r : Q) : bool := negb (Qeq_bool r 0).

Theorem fixed_basis_recovers_both : forall c,
  decode_basis (basis_readout (candidate c)) = c.
Proof. intros []; vm_compute; reflexivity. Qed.

Definition full_spectral_trace (p : mat bool) (w : Q*Q) : Q :=
  Qred (trace ix2 (projector_function p (fst w) (snd w))).

Theorem full_spectral_trace_collision : forall w,
  full_spectral_trace diagonal_projector w = full_spectral_trace mixed_basis_projector w.
Proof.
  intros [a b]. unfold full_spectral_trace; cbn [fst snd].
  apply Qred_complete. destruct (spectral_weight_trace_collision a b) as [A B].
  transitivity (a+b); [exact A|symmetry; exact B].
Qed.

Theorem no_extensional_full_trace_decoder : forall decode : (Q*Q -> Q) -> bool,
  (forall f g, (forall w, f w = g w) -> decode f = decode g) ->
  ~ (forall c, decode (full_spectral_trace (candidate c)) = c).
Proof.
  intros decode ext correct.
  specialize (correct false) as C0; specialize (correct true) as C1.
  change (decode (full_spectral_trace diagonal_projector) = false) in C0.
  change (decode (full_spectral_trace mixed_basis_projector) = true) in C1.
  pose proof (ext _ _ full_spectral_trace_collision) as E. congruence.
Qed.

Print Assumptions full_spectral_trace_collision.
Print Assumptions no_extensional_full_trace_decoder.
Print Assumptions diagonal_idempotent.
Print Assumptions mixed_basis_idempotent.
Print Assumptions diagonal_trace.
Print Assumptions mixed_basis_trace.
Print Assumptions diagonal_characteristic.
Print Assumptions mixed_basis_characteristic.
Print Assumptions basis_inverse.
Print Assumptions basis_conjugates.
Print Assumptions positive_moment_collision.
Print Assumptions spectral_weight_trace_collision.
Print Assumptions arbitrary_spectral_trace_records_collide.
Print Assumptions off_diagonal_spectral_response.
Print Assumptions no_finite_spectral_trace_decoder.
Print Assumptions spectral_record_collision.
Print Assumptions fixed_basis_expectation_separation.
Print Assumptions no_spectral_decoder.
Print Assumptions fixed_basis_recovers_both.
