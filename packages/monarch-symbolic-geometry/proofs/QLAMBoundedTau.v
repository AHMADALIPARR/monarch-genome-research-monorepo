(* SPDX-License-Identifier: AGPL-3.0-only *)
(* Bounded kernel and finite proofs from QLAM local-code/coq/kronos/DebtLoop.v.
   Source commit: 0b14d7a21e854ea69c26de4bb82145be1da995b1.
   Source blob: 78e5e4a19dfb06d360b19eca3b4c189e11214e25.
   The unrestricted wrapper and its misleading global claim are not imported. *)
Require Import Arith Lia ZArith List.
Import ListNotations.
Open Scope Z_scope.

(* --------------------------------------------------------------- *)
(* Polynomials: sparse list of (exponent, coefficient), sorted by exp *)
(* --------------------------------------------------------------- *)

Definition poly := list (nat * Z).

Fixpoint poly_coeff (p : poly) (k : nat) : Z :=
  match p with
  | [] => 0
  | (e, c) :: rest =>
      if Nat.eqb e k then c else poly_coeff rest k
  end.

Fixpoint poly_add_fuel (fuel : nat) (p q : poly) : poly :=
  match fuel, p, q with
  | O, _, _ => []
  | S _, [], _ => q
  | S _, _, [] => p
  | S fuel', (e1, c1) :: p', (e2, c2) :: q' =>
      match Nat.compare e1 e2 with
      | Lt => (e1, c1) :: poly_add_fuel fuel' p' q
      | Gt => (e2, c2) :: poly_add_fuel fuel' p q'
      | Eq =>
          let c := c1 + c2 in
          if c =? 0 then poly_add_fuel fuel' p' q'
          else (e1, c) :: poly_add_fuel fuel' p' q'
      end
  end.

Definition poly_add (p q : poly) : poly :=
  poly_add_fuel (length p + length q)%nat p q.

Definition poly_scale (a : Z) (p : poly) : poly :=
  if a =? 0 then []
  else map (fun '(e, c) => (e, a * c)) p.

Definition poly_shift (n : nat) (p : poly) : poly :=
  map (fun '(e, c) => ((e + n)%nat, c)) p.

Fixpoint poly_mul (p q : poly) : poly :=
  match p with
  | [] => []
  | (e, c) :: p' =>
      poly_add (poly_shift e (poly_scale c q)) (poly_mul p' q)
  end.

Fixpoint poly_pow (p : poly) (n : nat) : poly :=
  match n with
  | O => [(0%nat, 1)]
  | S n' => poly_mul p (poly_pow p n')
  end.

(** Truncate to degrees < bound (keep only e < bound). *)
Definition poly_trunc (bound : nat) (p : poly) : poly :=
  filter (fun '(e, _) => Nat.ltb e bound) p.

(* --------------------------------------------------------------- *)
(* Δ = q * Π_{m=1}^{M} (1 - q^m)^24  →  coefficients τ(n) for n < bound *)
(* --------------------------------------------------------------- *)

(** (1 - X^m) *)
Definition factor_one_minus (m : nat) : poly :=
  [(0%nat, 1); (m, -1)].

(** Π_{m=1}^{M} (1 - X^m)^24, truncated to degree < bound *)
Fixpoint euler_product (M bound : nat) : poly :=
  match M with
  | O => [(0%nat, 1)]
  | S M' =>
      poly_trunc bound
        (poly_mul (poly_pow (factor_one_minus (S M')) 24%nat)
                  (euler_product M' bound))
  end.

(** Δ truncated: X * Π → coefficient of X^n is τ(n) for 1 ≤ n < bound.
    Need M large enough: for exact τ(n) with n < bound, take M >= bound-1. *)
Definition delta_trunc (bound : nat) : poly :=
  poly_trunc bound (poly_shift 1%nat (euler_product (bound - 1)%nat bound)).

(** Ramanujan tau on 0..bound-1 from the truncated product.
    Outside that range this definition returns 0 as a sentinel (not a math claim). *)
Definition tau_bounded (bound : nat) (n : nat) : Z :=
  if Nat.ltb n bound then poly_coeff (delta_trunc bound) n else 0.

(** Convenient default window for machine checking. *)
Definition TAU_BOUND : nat := 32%nat.

Definition RamanujanTau (n : nat) : Z := tau_bounded TAU_BOUND n.

Lemma tau_1 : RamanujanTau 1%nat = 1.
Proof. vm_compute. reflexivity. Qed.

Lemma tau_2 : RamanujanTau 2%nat = -24.
Proof. vm_compute. reflexivity. Qed.

Lemma tau_3 : RamanujanTau 3%nat = 252.
Proof. vm_compute. reflexivity. Qed.

Lemma tau_4 : RamanujanTau 4%nat = -1472.
Proof. vm_compute. reflexivity. Qed.

Lemma tau_5 : RamanujanTau 5%nat = 4830.
Proof. vm_compute. reflexivity. Qed.

Lemma tau_6 : RamanujanTau 6%nat = -6048.
Proof. vm_compute. reflexivity. Qed.

(** Finite Lehmer: no zero in 1 .. TAU_BOUND-1 for this definition. *)
Lemma tau_nonzero_below_bound :
  forall n, (0 < n < TAU_BOUND)%nat -> RamanujanTau n <> 0%Z.
Proof.
  intros n [H0 H1].
  (* Unfold and compute case-by-case for n = 1 .. 31; bound fixed. *)
  unfold RamanujanTau, tau_bounded, TAU_BOUND in *.
  destruct n as [|n]; [lia|].
  do 31 (destruct n as [|n]; [vm_compute; discriminate|]).
  lia.
Qed.

(** Same shape as PR body: finite check ≠ global quantification. *)
Theorem finite_check_not_global :
  ~ (forall P : nat -> Prop, (forall n, (n <= 1000)%nat -> P n) -> forall n, P n).
Proof.
  intro H.
  assert (Hle : (1001 <= 1000)%nat).
  { apply (H (fun n => (n <= 1000)%nat)). intros n Hn. exact Hn. }
  lia.
Qed.

Print Assumptions tau_1.
Print Assumptions tau_nonzero_below_bound.
Print Assumptions finite_check_not_global.
