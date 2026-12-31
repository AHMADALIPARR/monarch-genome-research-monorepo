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

Definition unpack p s w z :=
  assemble p (fst (pair_encode s w)) (snd (pair_encode s w)) z.
Definition packed_s p x := fst (pair_decode (pair_first p x) (pair_second p x)).
Definition packed_w p x := snd (pair_decode (pair_first p x) (pair_second p x)).

Theorem unpack_pack : forall p x, unpack p (packed_s p x) (packed_w p x) (erased p x) = x.
Proof. destruct p; intros [a b c]; destruct a,b,c; reflexivity. Qed.
Theorem pack_unpack : forall p s w z,
  packed_s p (unpack p s w z) = s /\
  packed_w p (unpack p s w z) = w /\ erased p (unpack p s w z) = z.
Proof. destruct p,s,w,z; repeat split; reflexivity. Qed.
Theorem encoding_in_decoded_basis : forall p s w z i,
  B (unpack p s w z) i = delta s i * delta w z.
Proof. destruct p,s,w,z,i; reflexivity. Qed.

(* The representative acts on the authorized pair only, and trivially on
   the erased site. Unpack is a basis permutation of the whole space. *)
Definition physical_entry (p : pair_choice) (L : mat trit) (x y : triple) : Q :=
  L (packed_s p x) (packed_s p y) *
  delta (packed_w p x) (packed_w p y) * delta (erased p x) (erased p y).

Theorem physical_entry_packed : forall p L s w z r u v,
  physical_entry p L (unpack p s w z) (unpack p r u v) =
  L s r * delta w u * delta z v.
Proof.
  intros. unfold physical_entry.
  destruct (pack_unpack p s w z) as [Hs [Hw Hz]].
  destruct (pack_unpack p r u v) as [Hr [Hu Hv]].
  now rewrite Hs,Hw,Hz,Hr,Hu,Hv.
Qed.

Definition physical_action (p : pair_choice) (L : mat trit) (x : triple) (i : trit) :=
  qsum ix3 (fun r => qsum ix3 (fun u => qsum ix3 (fun v =>
    physical_entry p L x (unpack p r u v) * B (unpack p r u v) i))).
Definition logical_action (L : mat trit) (x : triple) (i : trit) :=
  qsum ix3 (fun r => B x r * L r i).

Theorem logical_operator_intertwining_packed : forall p L s w z i,
  physical_action p L (unpack p s w z) i == logical_action L (unpack p s w z) i.
Proof.
  intros. unfold physical_action,logical_action.
  setoid_transitivity
    (qsum ix3 (fun r => qsum ix3 (fun u => qsum ix3 (fun v =>
      (L s r * delta w u * delta z v) * (delta r i * delta u v))))).
  - apply qsum_ext; intro r. apply qsum_ext; intro u. apply qsum_ext; intro v.
    rewrite physical_entry_packed, encoding_in_decoded_basis. reflexivity.
  - setoid_transitivity (qsum ix3 (fun r => (delta s r * delta w z) * L r i)).
    + destruct w,z,i;
      cbv beta iota zeta delta [qsum ix3 delta eq3]; destruct s; ring.
    + apply qsum_ext; intro r. rewrite encoding_in_decoded_basis; reflexivity.
Qed.

Theorem logical_operator_intertwining : forall p L x i,
  physical_action p L x i == logical_action L x i.
Proof.
  intros p L x i. rewrite <- (unpack_pack p x).
  apply logical_operator_intertwining_packed.
Qed.

Print Assumptions unpack_pack.
Print Assumptions pack_unpack.
Print Assumptions encoding_in_decoded_basis.
Print Assumptions physical_entry_packed.
Print Assumptions logical_operator_intertwining_packed.
Print Assumptions logical_operator_intertwining.
