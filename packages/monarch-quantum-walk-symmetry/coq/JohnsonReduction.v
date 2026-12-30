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
From Coq Require Import List Bool Arith Lia ZArith.
Require Import ParityInvolution.
Import ListNotations.
Open Scope nat_scope.

Definition weight (xs : list bool) :=
  fold_right (fun (b : bool) (k : nat) => if b then S k else k) 0 xs.
Fixpoint hamming (xs ys : list bool) : nat :=
  match xs,ys with
  | x::xt,y::yt => (if xorb x y then 1 else 0)+hamming xt yt
  | _,_ => 0
  end.
Definition vertex (k : nat) (xs : list bool) :=
  length xs=2*k /\ weight xs=k.
Definition adjacent (xs ys : list bool) : bool :=
  Nat.eqb (length xs) (length ys) && Nat.eqb (hamming xs ys) 2.

Theorem complement_weight : forall xs,
  weight xs + weight (complement xs) = length xs.
Proof.
  induction xs as [|b xs IH]; [reflexivity|].
  change ((if b then S (weight xs) else weight xs) +
    (if negb b then S (weight (complement xs)) else weight (complement xs)) = S (length xs)).
  destruct b; simpl; lia.
Qed.
Theorem complement_vertex : forall k xs, vertex k xs -> vertex k (complement xs).
Proof.
  intros k xs [Hl Hw]; split.
  - now rewrite complement_length.
  - pose proof (complement_weight xs); lia.
Qed.
Theorem complement_hamming : forall xs ys,
  hamming (complement xs) (complement ys) = hamming xs ys.
Proof.
  induction xs as [|b xs IH]; intros [|c ys]; try reflexivity.
  change ((if xorb (negb b) (negb c) then 1 else 0)+hamming (complement xs) (complement ys) =
    (if xorb b c then 1 else 0)+hamming xs ys).
  rewrite IH; destruct b,c; reflexivity.
Qed.
Theorem complement_automorphism : forall xs ys,
  adjacent (complement xs) (complement ys) = adjacent xs ys.
Proof. intros; unfold adjacent; now rewrite !complement_length, complement_hamming. Qed.

(* Explicit Johnson J(4,2) adjacency, computed from its two-element subsets.
   List order is three representatives followed by their complements. *)
Definition reps4 : list (list bool) :=
  [[false;false;true;true];[false;true;false;true];[false;true;true;false]].
Definition vertices4 := reps4 ++ map complement reps4.
Theorem vertices4_valid : Forall (vertex 2) vertices4.
Proof. repeat constructor; reflexivity. Qed.
Open Scope Z_scope.
Definition matrix := list (list Z).
Definition dot (u v : list Z) : Z := fold_right Z.add 0 (map (fun p => fst p * snd p) (combine u v)).
Definition transpose (a : matrix) : matrix :=
  map (fun j => map (fun r => nth j r 0) a) (seq 0 (length (hd [] a))).
Definition mm (a b : matrix) : matrix :=
  map (fun u => map (dot u) (transpose b)) a.
Definition addmat (a b : matrix) : matrix :=
  map (fun p => map (fun c => fst c + snd c) (combine (fst p) (snd p))) (combine a b).
Definition scale (k : Z) (a : matrix) := map (map (Z.mul k)) a.
Definition ident (n : nat) : matrix :=
  map (fun i => map (fun j => if Nat.eqb i j then 1 else 0) (seq 0 n)) (seq 0 n).
Definition ones (n : nat) : matrix := repeat (repeat 1 n) n.
Definition A4 : matrix :=
  map (fun x => map (fun y => if adjacent x y then 1 else 0) vertices4) vertices4.
Definition J4 : matrix :=
  map (fun x => map (fun y => if list_eq_dec Bool.bool_dec (complement x) y then 1 else 0) vertices4) vertices4.
Definition Vplus : matrix := ident 3 ++ ident 3.
Definition Vminus : matrix := ident 3 ++ scale (-1) (ident 3).
Definition Kplus : matrix := [[0;2;2];[2;0;2];[2;2;0]].
Definition Kminus : matrix := repeat (repeat 0 3) 3.

Theorem graph_complement_involution : mm J4 J4 = ident 6.
Proof. vm_compute; reflexivity. Qed.
Theorem graph_hamiltonian_symmetric : transpose A4 = A4.
Proof. vm_compute; reflexivity. Qed.
Theorem graph_symmetry_commutes : mm A4 J4 = mm J4 A4.
Proof. vm_compute; reflexivity. Qed.
Theorem even_reduction : mm A4 Vplus = mm Vplus Kplus.
Proof. vm_compute; reflexivity. Qed.
Theorem odd_reduction : mm A4 Vminus = mm Vminus Kminus.
Proof. vm_compute; reflexivity. Qed.
Theorem even_basis_gram : mm (transpose Vplus) Vplus = scale 2 (ident 3).
Proof. vm_compute; reflexivity. Qed.
Theorem odd_basis_gram : mm (transpose Vminus) Vminus = scale 2 (ident 3).
Proof. vm_compute; reflexivity. Qed.
Theorem sectors_orthogonal : mm (transpose Vplus) Vminus = Kminus.
Proof. vm_compute; reflexivity. Qed.
Theorem radius_probe_collision :
  mm (transpose Vplus) Vminus = mm (transpose Vplus) (scale (-1) Vminus).
Proof. vm_compute; reflexivity. Qed.
Theorem differential_probe :
  mm (transpose Vminus) Vminus = scale 2 (ident 3).
Proof. exact odd_basis_gram. Qed.

(* Exact unitary Cayley transform C=(I+iA)^(-1)(I-iA),
   not the exponential at time 1. Real and imaginary numerators / 85. *)
Definition R4 := addmat (addmat (scale 17 (ident 6)) (scale (-68) J4)) (scale (-4) (ones 6)).
Definition S4 := addmat (scale 34 (addmat (ident 6) J4)) (scale (-18) (ones 6)).
Theorem cayley_real_equation :
  addmat R4 (scale (-1) (mm A4 S4)) = scale 85 (ident 6).
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_imag_equation :
  addmat S4 (mm A4 R4) = scale (-85) A4.
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_unitary_real :
  addmat (mm (transpose R4) R4) (mm (transpose S4) S4) = scale (85*85) (ident 6).
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_unitary_imag :
  mm (transpose R4) S4 = mm (transpose S4) R4.
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_commutes_real : mm J4 R4 = mm R4 J4.
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_commutes_imag : mm J4 S4 = mm S4 J4.
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_odd_identity :
  mm R4 Vminus = scale 85 Vminus /\ mm S4 Vminus = scale 0 Vminus.
Proof. vm_compute; split; reflexivity. Qed.

Print Assumptions complement_weight.
Print Assumptions complement_vertex.
Print Assumptions complement_hamming.
Print Assumptions complement_automorphism.
Print Assumptions vertices4_valid.
Print Assumptions graph_complement_involution.
Print Assumptions graph_hamiltonian_symmetric.
Print Assumptions graph_symmetry_commutes.
Print Assumptions even_reduction.
Print Assumptions odd_reduction.
Print Assumptions even_basis_gram.
Print Assumptions odd_basis_gram.
Print Assumptions sectors_orthogonal.
Print Assumptions radius_probe_collision.
Print Assumptions differential_probe.
Print Assumptions cayley_real_equation.
Print Assumptions cayley_imag_equation.
Print Assumptions cayley_unitary_real.
Print Assumptions cayley_unitary_imag.
Print Assumptions cayley_commutes_real.
Print Assumptions cayley_commutes_imag.
Print Assumptions cayley_odd_identity.
