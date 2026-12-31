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
Require Import TensorTrace CodeIsometry.
Open Scope Q_scope.

Inductive pair_choice := AB | BC | CA.
Definition assemble (p : pair_choice) (u v w : trit) :=
  match p with AB => T u v w | BC => T w u v | CA => T v w u end.
Definition pair_first p x :=
  match p with AB=>first x | BC=>second x | CA=>third x end.
Definition pair_second p x :=
  match p with AB=>second x | BC=>third x | CA=>first x end.
Definition erased p x :=
  match p with AB=>third x | BC=>first x | CA=>second x end.

Theorem assemble_roundtrip : forall p x,
  assemble p (pair_first p x) (pair_second p x) (erased p x) = x.
Proof. destruct p; intros []; reflexivity. Qed.
Theorem code_in_cyclic_order : forall p u v w i,
  B (assemble p u v w) i = B (T u v w) i.
Proof. destruct p,u,v,w,i; reflexivity. Qed.

(* s=v-u and w=-u-v are the logical and junk digits, respectively.
   The inverse works for all nine pair basis states, not only codewords. *)
Definition pair_decode (u v : trit) : trit * trit :=
  (sub3 v u, neg3 (add3 u v)).
Definition pair_encode (s w : trit) : trit * trit :=
  (add3 w s, add3 (add3 w s) s).

Theorem pair_decode_encode : forall s w,
  pair_decode (fst (pair_encode s w)) (snd (pair_encode s w)) = (s,w).
Proof. destruct s,w; reflexivity. Qed.
Theorem pair_encode_decode : forall u v,
  pair_encode (fst (pair_decode u v)) (snd (pair_decode u v)) = (u,v).
Proof. destruct u,v; reflexivity. Qed.

Definition single_reduced (rho : mat trit) p u u' :=
  qsum ix3 (fun v => qsum ix3
    (fun w => encoded_direct rho (assemble p u v w) (assemble p u' v w))).

(* AB, BC and CA respectively retain first, second and third share.
   Entrywise statement applies independently to real and imaginary parts. *)
Theorem single_share_independence : forall rho p u u',
  single_reduced rho p u u' == (1#3) * trace ix3 rho * delta u u'.
Proof.
  intros rho p u u'; destruct p,u,u';
  cbv beta iota zeta delta [single_reduced encoded_direct assemble valid label
    first second third add3 sub3 neg3 eq3 delta qsum ix3 trace andb]; ring.
Qed.
Theorem single_share_trace_one : forall rho p u u',
  trace ix3 rho == 1 -> single_reduced rho p u u' == (1#3)*delta u u'.
Proof. intros; rewrite single_share_independence,H; ring. Qed.

Print Assumptions assemble_roundtrip.
Print Assumptions code_in_cyclic_order.
Print Assumptions pair_decode_encode.
Print Assumptions pair_encode_decode.
Print Assumptions single_share_independence.
Print Assumptions single_share_trace_one.
