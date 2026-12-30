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
Require Import TensorTrace BellMixture CoherenceFamily ReplicaSwap SharedAlpha.
Import ListNotations.
Open Scope Q_scope.
Definition z_record (r : mat nat) :=
  map Qred [expectation4 r obsZI;expectation4 r obsIZ;expectation4 r obsZZ].
Definition coherence_record (r : mat nat) := Qred (expectation4 r obsXX).
Theorem z_record_collision : z_record bell = z_record mixture.
Proof. vm_compute; reflexivity. Qed.
Theorem coherence_record_separation : coherence_record bell <> coherence_record mixture.
Proof. vm_compute; discriminate. Qed.
Theorem no_z_decoder :
  ~ exists f : list Q -> Q, forall c, f (z_record (rho c)) == c.
Proof.
  intros [f H].
  pose proof (H 1) as H1; pose proof (H 0) as H0.
  change (f (z_record bell) == 1) in H1.
  change (f (z_record mixture) == 0) in H0.
  rewrite z_record_collision in H1.
  assert (1 == 0) by (rewrite <- H1; exact H0); vm_compute in H2; discriminate.
Qed.
Theorem coherence_decoder : forall c, expectation4 (rho c) obsXX == c.
Proof. exact family_XX. Qed.
Definition joint_record (r : mat nat) (s : Q) := z_record r ++ [Qred s].
(* Unknown replica preparation: equal observed SWAP and Z records need
   not identify single-copy coherence. The classical sector label is
   shared across copies rather than independently drawn. *)
Theorem replica_preparation_collision :
  joint_record bell (replica_swap ix4 bell bell) =
  joint_record mixture (shared_swap ix4 (1#2) classical00 classical11).
Proof. vm_compute; reflexivity. Qed.
Theorem no_joint_decoder :
  ~ exists f : list Q -> Q,
    f (joint_record bell (replica_swap ix4 bell bell)) == 1 /\
    f (joint_record mixture (shared_swap ix4 (1#2) classical00 classical11)) == 0.
Proof.
  intros [f [H1 H0]]. rewrite replica_preparation_collision in H1.
  assert (1 == 0) by (rewrite <- H1; exact H0); vm_compute in H; discriminate.
Qed.

Print Assumptions z_record_collision.
Print Assumptions coherence_record_separation.
Print Assumptions no_z_decoder.
Print Assumptions coherence_decoder.
Print Assumptions replica_preparation_collision.
Print Assumptions no_joint_decoder.
