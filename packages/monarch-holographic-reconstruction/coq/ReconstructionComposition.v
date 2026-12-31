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
From Coq Require Import QArith.
Require Import TensorTrace CodeIsometry TernarySecretSharing ErasureRecovery LogicalOperators RestrictedEquivalence.
Open Scope Q_scope.

(* The recovered logical density can be encoded again and recovered using
   a different authorized pair. Equality is stated entrywise over Qeq,
   without requiring function extensionality or matrix normalization. *)
Definition logical_recovered_matrix (rho : mat trit) p : mat trit := recovered rho p.
Theorem recovery_composition : forall rho p q s s',
  recovered (logical_recovered_matrix rho p) q s s' == rho s s'.
Proof. intros. rewrite two_share_recovery. apply two_share_recovery. Qed.
Theorem recovery_pair_independent : forall rho p q s s',
  recovered rho p s s' == recovered rho q s s'.
Proof. intros; rewrite !two_share_recovery; reflexivity. Qed.
Theorem complex_recovery_composition : forall rho p q s s',
  recovered (logical_recovered_matrix (fst rho) p) q s s' == fst rho s s' /\
  recovered (logical_recovered_matrix (snd rho) p) q s s' == snd rho s s'.
Proof. intros; split; apply recovery_composition. Qed.

Print Assumptions recovery_composition.
Print Assumptions recovery_pair_independent.
Print Assumptions complex_recovery_composition.
