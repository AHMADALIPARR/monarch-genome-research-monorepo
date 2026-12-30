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
Require Import TensorTrace BellMixture.
Import ListNotations.
Open Scope Q_scope.
Definition swap_right {A : Type} (m : mat (A*A)) : mat (A*A) :=
  fun ij kl => m ij (snd kl,fst kl).
Definition overlap {A : Type} (ix : list A) (a b : mat A) :=
  trace ix (mul ix a b).
Definition replica_swap {A : Type} (ix : list A) (a b : mat A) :=
  tensor_trace ix ix (swap_right (tensor a b)).
Theorem replica_swap_identity : forall A (ix : list A) a b,
  replica_swap ix a b == overlap ix a b.
Proof. intros; reflexivity. Qed.
Theorem replica_purity : forall A (ix : list A) a,
  replica_swap ix a a == trace ix (mul ix a a).
Proof. intros; apply replica_swap_identity. Qed.
Theorem bell_mixture_swap_control :
  replica_swap ix4 bell bell == 1 /\ replica_swap ix4 mixture mixture == 1#2.
Proof. split; reflexivity. Qed.

Print Assumptions replica_swap_identity.
Print Assumptions replica_purity.
Print Assumptions bell_mixture_swap_control.
