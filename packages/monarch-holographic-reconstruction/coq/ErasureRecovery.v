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
From Coq Require Import QArith Qring List.
Require Import TensorTrace CodeIsometry TernarySecretSharing.
Open Scope Q_scope.

Definition reduced_pair (rho : mat trit) p u v u' v' :=
  qsum ix3 (fun z => encoded_direct rho (assemble p u v z) (assemble p u' v' z)).
Definition decoded_pair (rho : mat trit) p s w s' w' :=
  reduced_pair rho p (fst (pair_encode s w)) (snd (pair_encode s w))
                     (fst (pair_encode s' w')) (snd (pair_encode s' w')).

Theorem decoded_pair_factorizes : forall rho p s w s' w',
  decoded_pair rho p s w s' w' == (1#3) * rho s s' * delta w w'.
Proof.
  intros rho p s w s' w'; destruct p,s,w,s',w';
  cbv beta iota zeta delta [decoded_pair reduced_pair encoded_direct assemble pair_encode
    valid label first second third add3 sub3 neg3 eq3 delta qsum ix3 andb fst snd]; ring.
Qed.

Definition recovered (rho : mat trit) p s s' :=
  qsum ix3 (fun w => decoded_pair rho p s w s' w).

Theorem two_share_recovery : forall rho p s s', recovered rho p s s' == rho s s'.
Proof.
  intros. unfold recovered.
  setoid_transitivity (qsum ix3 (fun w => (1#3)*rho s s'*delta w w)).
  - apply qsum_ext; intro w; apply decoded_pair_factorizes.
  - cbv beta iota zeta delta [qsum ix3 delta eq3]; ring.
Qed.

(* A complex rational matrix consists of independent real/imaginary entries.
   The real permutation and real encoding act identically on each part. *)
Definition cmat := (mat trit * mat trit)%type.
Definition recover_complex (rho : cmat) p s s' :=
  (recovered (fst rho) p s s', recovered (snd rho) p s s').
Theorem coherent_two_share_recovery : forall rho p s s',
  fst (recover_complex rho p s s') == fst rho s s' /\
  snd (recover_complex rho p s s') == snd rho s s'.
Proof. intros; split; apply two_share_recovery. Qed.
Theorem recovered_offdiagonal : forall rho p,
  recovered rho p t0 t1 == rho t0 t1.
Proof. intros; apply two_share_recovery. Qed.

Print Assumptions decoded_pair_factorizes.
Print Assumptions two_share_recovery.
Print Assumptions coherent_two_share_recovery.
Print Assumptions recovered_offdiagonal.
