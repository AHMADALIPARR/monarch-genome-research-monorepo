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
From Coq Require Import QArith Qring.
Require Import TensorTrace CodeIsometry TernarySecretSharing LogicalOperators.
Open Scope Q_scope.

Theorem code_restricted_equivalence : forall L p q x i,
  physical_action p L x i == physical_action q L x i.
Proof. intros; rewrite !logical_operator_intertwining; reflexivity. Qed.

Definition label_observable : mat trit := fun s r => delta s r * digit s.
Definition off_code := T t0 t0 t1.
Theorem outside_code_counterexample :
  valid off_code = false /\
  physical_entry AB label_observable off_code off_code == 0 /\
  physical_entry BC label_observable off_code off_code == 1.
Proof. vm_compute; repeat split; reflexivity. Qed.
Theorem physical_representatives_not_equal :
  ~ (forall x y, physical_entry AB label_observable x y ==
                physical_entry BC label_observable x y).
Proof.
  intro H; specialize (H off_code off_code); vm_compute in H; discriminate.
Qed.

Print Assumptions code_restricted_equivalence.
Print Assumptions outside_code_counterexample.
Print Assumptions physical_representatives_not_equal.
