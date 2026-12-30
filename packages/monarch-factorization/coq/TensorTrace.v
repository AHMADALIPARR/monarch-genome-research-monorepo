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
Import ListNotations.
Open Scope Q_scope.
Fixpoint qsum {A : Type} (xs : list A) (f : A -> Q) : Q :=
  match xs with [] => 0 | x::rest => f x + qsum rest f end.
Lemma qsum_ext : forall A (xs : list A) f g,
  (forall i, f i == g i) -> qsum xs f == qsum xs g.
Proof. intros A xs; induction xs; intros f g H; simpl; [reflexivity|rewrite H, IHxs by exact H; reflexivity]. Qed.
Lemma qsum_add : forall A (xs : list A) f g,
  qsum xs (fun i => f i+g i) == qsum xs f+qsum xs g.
Proof. intros A xs; induction xs; intros; simpl; [ring|rewrite IHxs; ring]. Qed.
Lemma qsum_scale : forall A (xs : list A) c f,
  qsum xs (fun i => c*f i) == c*qsum xs f.
Proof. intros A xs; induction xs; intros; simpl; [ring|rewrite IHxs; ring]. Qed.
Lemma qsum_sub : forall A (xs : list A) f g,
  qsum xs (fun i => f i-g i) == qsum xs f-qsum xs g.
Proof. intros A xs; induction xs; intros; simpl; [ring|rewrite IHxs; ring]. Qed.

Definition mat (A : Type) := A -> A -> Q.
Definition trace {A : Type} (ix : list A) (m : mat A) :=
  qsum ix (fun i => m i i).
Definition mul {A : Type} (ix : list A) (m n : mat A) : mat A :=
  fun i j => qsum ix (fun k => m i k*n k j).
Definition tensor {A B : Type} (m : mat A) (n : mat B) : mat (A*B) :=
  fun ij kl => m (fst ij) (fst kl)*n (snd ij) (snd kl).
Definition tensor_trace {A B : Type} (ix : list A) (iy : list B) (m : mat (A*B)) :=
  qsum ix (fun i => qsum iy (fun j => m (i,j) (i,j))).

Theorem tensor_trace_factorization : forall A B (ix : list A) (iy : list B) m n,
  tensor_trace ix iy (tensor m n) == trace ix m * trace iy n.
Proof.
  intros A B ix iy m n. unfold tensor_trace,tensor,trace; simpl.
  setoid_transitivity (qsum ix (fun i => m i i * qsum iy (fun j => n j j))).
  - apply qsum_ext; intro i; apply qsum_scale.
  - setoid_transitivity (qsum ix (fun i => qsum iy (fun j => n j j)*m i i)).
    + apply qsum_ext; intro; ring.
    + rewrite qsum_scale; ring.
Qed.
Theorem independent_trace_observable : forall A B (ix : list A) (iy : list B)
    (rho : mat A) (sigma : mat B) (a : mat A) (b : mat B),
  tensor_trace ix iy (tensor (mul ix rho a) (mul iy sigma b)) ==
    trace ix (mul ix rho a)*trace iy (mul iy sigma b).
Proof. intros; apply tensor_trace_factorization. Qed.

Definition tensor_mul {A B : Type} (ix : list A) (iy : list B)
    (m n : mat (A*B)) : mat (A*B) :=
  fun ij kl => qsum ix (fun k => qsum iy (fun l => m ij (k,l)*n (k,l) kl)).
Theorem tensor_mul_factorization : forall A B (ix : list A) (iy : list B) (a c : mat A) (b d : mat B) i j k l,
  tensor_mul ix iy (tensor a b) (tensor c d) (i,j) (k,l) == tensor (mul ix a c) (mul iy b d) (i,j) (k,l).
Proof.
  intros. unfold tensor_mul,tensor,mul; simpl.
  setoid_transitivity (qsum ix (fun x => (a i x*c x k)*qsum iy (fun y => b j y*d y l))).
  - apply qsum_ext; intro x. rewrite <- qsum_scale. apply qsum_ext; intro y; ring.
  - setoid_transitivity (qsum ix (fun x => qsum iy (fun y => b j y*d y l)*(a i x*c x k))).
    + apply qsum_ext; intro; ring.
    + rewrite qsum_scale; ring.
Qed.
Theorem product_observable_factorization : forall A B (ix : list A) (iy : list B) (rho a : mat A) (sigma b : mat B),
  tensor_trace ix iy (tensor_mul ix iy (tensor rho sigma) (tensor a b)) == trace ix (mul ix rho a)*trace iy (mul iy sigma b).
Proof.
  intros. setoid_transitivity (tensor_trace ix iy (tensor (mul ix rho a) (mul iy sigma b))).
  - unfold tensor_trace; apply qsum_ext; intro; apply qsum_ext; intro; apply tensor_mul_factorization.
  - apply tensor_trace_factorization.
Qed.

Print Assumptions qsum_ext.
Print Assumptions qsum_add.
Print Assumptions qsum_scale.
Print Assumptions qsum_sub.
Print Assumptions tensor_trace_factorization.
Print Assumptions independent_trace_observable.
Print Assumptions tensor_mul_factorization.
Print Assumptions product_observable_factorization.
