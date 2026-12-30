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
From Coq Require Import List QArith Qring Psatz.
Require Import TensorTrace BellMixture.
Import ListNotations.
Open Scope Q_scope.
Theorem family_XX : forall c, expectation4 (rho c) obsXX == c.
Proof. intros c; unfold expectation4, trace, mul, ix4, rho, obsXX, support, same.
  cbv beta iota zeta delta [seq qsum Nat.eqb Nat.sub andb orb]. unfold Qdiv; change (/2) with (1#2); ring.
Qed.
Theorem family_purity : forall c, purity4 (rho c) == (1+c*c)/2.
Proof. intros c; unfold purity4, trace, mul, ix4, rho, support.
  cbv beta iota zeta delta [seq qsum Nat.eqb andb orb]. unfold Qdiv; change (/2) with (1#2); ring.
Qed.
Theorem bell_classical_purities : purity4 bell == 1 /\ purity4 mixture == 1#2.
Proof. split; reflexivity. Qed.
Theorem purity_sign_collision : forall c, purity4 (rho c) == purity4 (rho (-c)).
Proof. intros; rewrite !family_purity; unfold Qdiv; change (/2) with (1#2); ring. Qed.
Definition quad (c a d : Q) := (a*a+d*d+2*c*a*d)/2.
Theorem quadratic_completion : forall c a d,
  quad c a d == ((1+c)*(a+d)*(a+d)+(1-c)*(a-d)*(a-d))/4.
Proof. intros; unfold quad, Qdiv; change (/2) with (1#2); change (/4) with (1#4); ring. Qed.
Lemma square_nonneg_q : forall a : Q, 0 <= a*a.
Proof.
  intro a; destruct (Qlt_le_dec a 0) as [H|H].
  - setoid_replace (a*a) with ((-a)*(-a)) by ring; apply Qmult_le_0_compat; lra.
  - now apply Qmult_le_0_compat.
Qed.
Theorem coherence_positive : forall c a d, -1 <= c <= 1 -> 0 <= quad c a d.
Proof.
  intros c a d H; rewrite quadratic_completion.
  setoid_replace (((1+c)*(a+d)*(a+d)+(1-c)*(a-d)*(a-d))/4)
    with (((1+c)*((a+d)*(a+d))+(1-c)*((a-d)*(a-d)))/4) by (unfold Qdiv; change (/4) with (1#4); ring).
  assert (Hp : 0 <= (1+c)*((a+d)*(a+d))) by (apply Qmult_le_0_compat; [lra|apply square_nonneg_q]).
  assert (Hm : 0 <= (1-c)*((a-d)*(a-d))) by (apply Qmult_le_0_compat; [lra|apply square_nonneg_q]).
  apply Qle_shift_div_l; lra.
Qed.
(* Partial transpose on B moves the (00,11) coherence to (01,10).
   The unnormalized antisymmetric vector (0,1,-1,0) has expectation -c. *)
Definition partialB (r : mat nat) : mat nat := fun i j =>
  r (basis (i/2)%nat (j mod 2)%nat) (basis (j/2)%nat (i mod 2)%nat).
Definition pt_quadratic (c : Q) :=
  partialB (rho c) 1%nat 1%nat - partialB (rho c) 1%nat 2%nat - partialB (rho c) 2%nat 1%nat + partialB (rho c) 2%nat 2%nat.

Definition pt_antisymmetric (c : Q) := -(c/2)-(c/2).
Theorem partial_transpose_witness : forall c, pt_quadratic c == pt_antisymmetric c.
Proof. intros; unfold pt_quadratic,pt_antisymmetric,partialB,rho,basis,support; cbv beta iota zeta delta [Nat.div Nat.modulo Nat.divmod Nat.eqb Nat.add Nat.mul Nat.sub andb orb fst snd]; unfold Qdiv; change (/2) with (1#2); ring. Qed.

Theorem partial_transpose_negative : forall c, 0 < c -> pt_quadratic c < 0.
Proof. intros; rewrite partial_transpose_witness; unfold pt_antisymmetric, Qdiv; change (/2) with (1#2); lra. Qed.

Definition vector4 (a b c d : Q) (i : nat) :=
  match i with 0%nat=>a | 1%nat=>b | 2%nat=>c | 3%nat=>d | _=>0 end.
Definition full_quad (c a b d e : Q) :=
  let v := vector4 a b d e in qsum ix4 (fun i => qsum ix4 (fun j => v i*rho c i j*v j)).
Theorem full_quadratic_identity : forall c a b d e, full_quad c a b d e == quad c a e.
Proof. intros; unfold full_quad,vector4,ix4,rho,support,quad; cbv beta iota zeta delta [qsum seq Nat.eqb andb orb]; unfold Qdiv; change (/2) with (1#2); ring. Qed.
Theorem full_family_positive : forall c a b d e, -1<=c<=1 -> 0<=full_quad c a b d e.
Proof. intros; rewrite full_quadratic_identity; now apply coherence_positive. Qed.

Definition pt_symmetric (c : Q) :=
  partialB (rho c) 1%nat 1%nat + partialB (rho c) 1%nat 2%nat + partialB (rho c) 2%nat 1%nat + partialB (rho c) 2%nat 2%nat.
Theorem partial_transpose_other_sign : forall c, pt_symmetric c == c.
Proof. intros; unfold pt_symmetric,partialB,rho,basis,support; cbv beta iota zeta delta [Nat.div Nat.modulo Nat.divmod Nat.eqb Nat.add Nat.mul Nat.sub andb orb fst snd]; unfold Qdiv; change (/2) with (1#2); ring. Qed.
Theorem partial_transpose_negative_other : forall c, c < 0 -> pt_symmetric c < 0.
Proof. intros; now rewrite partial_transpose_other_sign. Qed.

Print Assumptions family_XX.
Print Assumptions family_purity.
Print Assumptions bell_classical_purities.
Print Assumptions purity_sign_collision.
Print Assumptions quadratic_completion.
Print Assumptions coherence_positive.
Print Assumptions partial_transpose_witness.
Print Assumptions partial_transpose_negative.
Print Assumptions full_quadratic_identity.
Print Assumptions full_family_positive.
Print Assumptions partial_transpose_other_sign.
Print Assumptions partial_transpose_negative_other.
