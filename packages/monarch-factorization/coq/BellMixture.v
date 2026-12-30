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
From Coq Require Import List Arith QArith Qring Lia.
Require Import TensorTrace.
Import ListNotations.
Open Scope Q_scope.
Definition ix2 := seq 0 2.
Definition ix4 := seq 0 4.
Definition basis (i j : nat) := (2*i+j)%nat.
Definition same (i j : nat) : Q := if Nat.eqb i j then 1 else 0.
Definition support (i : nat) := orb (Nat.eqb i 0) (Nat.eqb i 3).
Definition rho (c : Q) : mat nat := fun i j =>
  if support i && support j then
    if Nat.eqb i j then 1#2 else c/2 else 0.
Definition bell := rho 1.
Definition mixture := rho 0.
Definition marginalA (r : mat nat) : mat nat :=
  fun i j => qsum ix2 (fun k => r (basis i k) (basis j k)).
Definition marginalB (r : mat nat) : mat nat :=
  fun i j => qsum ix2 (fun k => r (basis k i) (basis k j)).
Definition diagZ (i : nat) : Q := if Nat.eqb i 0 then 1 else -1.
Definition obsZI : mat nat := fun i j => same i j * diagZ (i/2)%nat.
Definition obsIZ : mat nat := fun i j => same i j * diagZ (i mod 2)%nat.
Definition obsZZ : mat nat := fun i j => same i j * diagZ (i/2)%nat * diagZ (i mod 2)%nat.
Definition obsXX : mat nat := fun i j => same i (3-j)%nat.
Definition expectation4 (r o : mat nat) := trace ix4 (mul ix4 r o).
Definition purity4 (r : mat nat) := trace ix4 (mul ix4 r r).

Theorem family_trace_one : forall c, trace ix4 (rho c) == 1.
Proof. intros; reflexivity. Qed.
Theorem marginal_A : forall c i j, (i<2)%nat -> (j<2)%nat ->
  marginalA (rho c) i j == same i j / 2.
Proof.
  intros c [|[|i]] [|[|j]] Hi Hj; try lia; reflexivity.
Qed.
Theorem marginal_B : forall c i j, (i<2)%nat -> (j<2)%nat ->
  marginalB (rho c) i j == same i j / 2.
Proof.
  intros c [|[|i]] [|[|j]] Hi Hj; try lia; reflexivity.
Qed.
Theorem family_ZI : forall c, expectation4 (rho c) obsZI == 0.
Proof. intros; unfold expectation4, trace, mul, ix4, rho, obsZI, obsIZ, obsZZ, support, same, diagZ; cbv beta iota zeta delta [seq qsum Nat.eqb andb orb Nat.div Nat.modulo Nat.divmod Nat.sub Nat.add fst snd]; ring. Qed.
Theorem family_IZ : forall c, expectation4 (rho c) obsIZ == 0.
Proof. intros; unfold expectation4, trace, mul, ix4, rho, obsZI, obsIZ, obsZZ, support, same, diagZ; cbv beta iota zeta delta [seq qsum Nat.eqb andb orb Nat.div Nat.modulo Nat.divmod Nat.sub Nat.add fst snd]; ring. Qed.
Theorem family_ZZ : forall c, expectation4 (rho c) obsZZ == 1.
Proof. intros; unfold expectation4, trace, mul, ix4, rho, obsZI, obsIZ, obsZZ, support, same, diagZ; cbv beta iota zeta delta [seq qsum Nat.eqb andb orb Nat.div Nat.modulo Nat.divmod Nat.sub Nat.add fst snd]; ring. Qed.
Theorem connected_Z : forall c,
  expectation4 (rho c) obsZZ - expectation4 (rho c) obsZI*expectation4 (rho c) obsIZ == 1.
Proof. intros; rewrite family_ZZ, family_ZI, family_IZ; ring. Qed.

(* No product of one-qubit amplitudes can produce the unnormalized
   Bell amplitudes (1,0,0,1): any product has determinant zero. *)
Theorem product_amplitude_determinant : forall a b c d : Q,
  (a*c)*(b*d)-(a*d)*(b*c) == 0.
Proof. intros; ring. Qed.
Theorem bell_amplitude_nonproduct : ~ exists a b c d : Q,
  a*c == 1 /\ a*d == 0 /\ b*c == 0 /\ b*d == 1.
Proof.
  intros [a [b [c [d [H1 [H2 [H3 H4]]]]]]].
  pose proof (product_amplitude_determinant a b c d) as H.
  rewrite H1,H2,H3,H4 in H; vm_compute in H; discriminate.
Qed.
Definition pure0 : mat nat := fun i j => same i 0 * same j 0.
Definition pure1 : mat nat := fun i j => same i 1 * same j 1.
Definition classical00 : mat nat := fun i j => same i 0 * same j 0.
Definition classical11 : mat nat := fun i j => same i 3 * same j 3.
Theorem mixture_separable_witness : forall i j, (i<4)%nat -> (j<4)%nat ->
  mixture i j == (classical00 i j + classical11 i j)/2.
Proof.
  intros [|[|[|[|i]]]] [|[|[|[|j]]]] Hi Hj; try lia; reflexivity.
Qed.
(* A reversible CNOT basis permutation turns the product |+0> into Bell. *)
Definition cnot i := match i with 2%nat=>3%nat | 3%nat=>2%nat | _=>i end.
Definition input_plus0 : mat nat := fun i j =>
  if (Nat.eqb i 0 || Nat.eqb i 2) && (Nat.eqb j 0 || Nat.eqb j 2) then 1#2 else 0.
Theorem cnot_involution : forall i, cnot (cnot i) = i.
Proof. intros [|[|[|[|i]]]]; reflexivity. Qed.
Theorem cnot_bell_preparation : forall i j, (i<4)%nat -> (j<4)%nat ->
  input_plus0 (cnot i) (cnot j) == bell i j.
Proof. intros [|[|[|[|i]]]] [|[|[|[|j]]]] Hi Hj; try lia; reflexivity. Qed.

Theorem cnot_bounded : forall i, (i<4)%nat -> (cnot i<4)%nat.
Proof. intros [|[|[|[|i]]]] H; simpl in *; lia. Qed.
Theorem input_product : forall i j k l, (i<2)%nat -> (j<2)%nat -> (k<2)%nat -> (l<2)%nat ->
  input_plus0 (basis i k) (basis j l) == pure0 k l / 2.
Proof. intros [|[|i]] [|[|j]] [|[|k]] [|[|l]] Hi Hj Hk Hl; try lia; reflexivity. Qed.
Theorem unitary_not_factorizing :
  expectation4 input_plus0 obsZZ == expectation4 input_plus0 obsZI*expectation4 input_plus0 obsIZ /\
  ~ expectation4 bell obsZZ == expectation4 bell obsZI*expectation4 bell obsIZ.
Proof. split; [reflexivity|vm_compute; discriminate]. Qed.

Print Assumptions family_trace_one.
Print Assumptions marginal_A.
Print Assumptions marginal_B.
Print Assumptions family_ZI.
Print Assumptions family_IZ.
Print Assumptions family_ZZ.
Print Assumptions connected_Z.
Print Assumptions product_amplitude_determinant.
Print Assumptions bell_amplitude_nonproduct.
Print Assumptions mixture_separable_witness.
Print Assumptions cnot_involution.
Print Assumptions cnot_bell_preparation.
Print Assumptions cnot_bounded.
Print Assumptions input_product.
Print Assumptions unitary_not_factorizing.
