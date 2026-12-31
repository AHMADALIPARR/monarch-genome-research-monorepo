(*
 * ========================================================================
 * SOVEREIGN LEVIATHAN NODE LICENSE
 * License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
 * SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
 * Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
 * ========================================================================
 * This file is a covered work under the GNU Affero General Public License,
 * version 3, together with the Sovereign Leviathan additional terms.
 * Hark, though this node be but a spark,
 * Its covenant endureth through the dark.
 * Ignorantia juris non excusat.
 * ========================================================================
 *)
From Coq Require Import ZArith Bool List Lia.
Import ListNotations.
Open Scope Z_scope.

Definition admitted (z : Z) := -1073741824 <= z <= 1073741823.
Definition int32 (z : Z) := -2147483648 <= z <= 2147483647.
Definition midpoint_num (w c : Z) := w+c.
Definition lag_num (w c : Z) := w-c.

Theorem midpoint_fits : forall w c, admitted w -> admitted c ->
  int32 (midpoint_num w c).
Proof. unfold admitted, int32, midpoint_num; lia. Qed.
Theorem lag_fits : forall w c, admitted w -> admitted c ->
  int32 (lag_num w c).
Proof. unfold admitted, int32, lag_num; lia. Qed.
Theorem doubled_recovery : forall w c,
  midpoint_num w c + lag_num w c = 2*w /\
  midpoint_num w c - lag_num w c = 2*c.
Proof. unfold midpoint_num, lag_num; lia. Qed.
Theorem exact_injective : forall w c w' c',
  midpoint_num w c = midpoint_num w' c' ->
  lag_num w c = lag_num w' c' -> w=w' /\ c=c'.
Proof. unfold midpoint_num, lag_num; lia. Qed.
Theorem thermal_example :
  midpoint_num 287 262 = 549 /\ lag_num 287 262 = 25.
Proof. split; reflexivity. Qed.
Theorem half_not_integer : ~ exists z, 2*z = midpoint_num 287 262.
Proof. unfold midpoint_num; intros [z E]; lia. Qed.
Theorem width_guard_needed :
  ~ int32 (midpoint_num 1073741824 1073741824).
Proof. unfold int32, midpoint_num; lia. Qed.

Definition bit (b : bool) : Z := if b then 1 else 0.
Definition sum_bit a b c := xorb (xorb a b) c.
Definition carry_bit a b c := orb (andb a b) (andb (xorb a b) c).
Definition diff_bit a b c := xorb (xorb a b) c.
Definition borrow_bit a b c := orb (andb (negb a) b)
                                      (andb (negb (xorb a b)) c).
Theorem full_adder : forall a b c,
  bit a + bit b + bit c = bit (sum_bit a b c) + 2*bit (carry_bit a b c).
Proof. intros [] [] []; reflexivity. Qed.
Theorem full_subtractor : forall a b c,
  bit a - bit b - bit c = bit (diff_bit a b c) - 2*bit (borrow_bit a b c).
Proof. intros [] [] []; reflexivity. Qed.
Theorem xor_is_not_integer_addition :
  bit (xorb true true) <> bit true + bit true.
Proof. discriminate. Qed.

(* Least-significant bit first. The final carry/borrow is explicit. *)
Fixpoint value (xs : list bool) : Z :=
  match xs with [] => 0 | b::bs => bit b + 2*value bs end.
Fixpoint add_bits (xs ys : list bool) (c : bool) : list bool * bool :=
  match xs, ys with
  | a::as',b::bs' =>
    let '(zs,d) := add_bits as' bs' (carry_bit a b c) in
    (sum_bit a b c::zs,d)
  | _,_ => ([],c)
  end.
Fixpoint sub_bits (xs ys : list bool) (c : bool) : list bool * bool :=
  match xs, ys with
  | a::as',b::bs' =>
    let '(zs,d) := sub_bits as' bs' (borrow_bit a b c) in
    (diff_bit a b c::zs,d)
  | _,_ => ([],c)
  end.
Fixpoint radix (n : nat) : Z :=
  match n with O => 1 | S k => 2*radix k end.

Theorem carry_chain : forall xs ys c,
  length xs=length ys ->
  let '(zs,d) := add_bits xs ys c in
  value xs + value ys + bit c = value zs + radix (length xs)*bit d.
Proof.
  induction xs as [|a xs IH]; destruct ys as [|b ys]; intros c E;
    try discriminate; simpl.
  - destruct c; reflexivity.
  - destruct (add_bits xs ys (carry_bit a b c)) as [zs d] eqn:H.
    specialize (IH ys (carry_bit a b c) ltac:(injection E; trivial)).
    rewrite H in IH.
    change (value xs + value ys + bit (carry_bit a b c) =
      value zs + radix (length xs)*bit d) in IH.
    change ((bit a+2*value xs)+(bit b+2*value ys)+bit c =
      (bit (sum_bit a b c)+2*value zs)+(2*radix (length xs))*bit d).
    pose proof (full_adder a b c).
    nia.
Qed.
Theorem borrow_chain : forall xs ys c,
  length xs=length ys ->
  let '(zs,d) := sub_bits xs ys c in
  value xs - value ys - bit c = value zs - radix (length xs)*bit d.
Proof.
  induction xs as [|a xs IH]; destruct ys as [|b ys]; intros c E;
    try discriminate; simpl.
  - destruct c; reflexivity.
  - destruct (sub_bits xs ys (borrow_bit a b c)) as [zs d] eqn:H.
    specialize (IH ys (borrow_bit a b c) ltac:(injection E; trivial)).
    rewrite H in IH.
    change (value xs - value ys - bit (borrow_bit a b c) =
      value zs - radix (length xs)*bit d) in IH.
    change ((bit a+2*value xs)-(bit b+2*value ys)-bit c =
      (bit (diff_bit a b c)+2*value zs)-(2*radix (length xs))*bit d).
    pose proof (full_subtractor a b c).
    nia.
Qed.

Definition congruent32 (x y : Z) := exists k, x-y=4294967296*k.
Theorem signed_residue_unique : forall x y,
  int32 x -> int32 y -> congruent32 x y -> x=y.
Proof. unfold int32, congruent32; intros x y Hx Hy [k E]; lia. Qed.
Theorem modular_midpoint_unique : forall w c m,
  admitted w -> admitted c -> int32 m ->
  congruent32 m (midpoint_num w c) -> m=midpoint_num w c.
Proof. intros; apply signed_residue_unique; try assumption;
  now apply midpoint_fits. Qed.
Theorem modular_lag_unique : forall w c l,
  admitted w -> admitted c -> int32 l ->
  congruent32 l (lag_num w c) -> l=lag_num w c.
Proof. intros; apply signed_residue_unique; try assumption;
  now apply lag_fits. Qed.

Print Assumptions signed_residue_unique.
Print Assumptions modular_midpoint_unique.
Print Assumptions modular_lag_unique.
Print Assumptions midpoint_fits.
Print Assumptions lag_fits.
Print Assumptions doubled_recovery.
Print Assumptions exact_injective.
Print Assumptions thermal_example.
Print Assumptions half_not_integer.
Print Assumptions width_guard_needed.
Print Assumptions full_adder.
Print Assumptions full_subtractor.
Print Assumptions xor_is_not_integer_addition.
Print Assumptions carry_chain.
Print Assumptions borrow_chain.
