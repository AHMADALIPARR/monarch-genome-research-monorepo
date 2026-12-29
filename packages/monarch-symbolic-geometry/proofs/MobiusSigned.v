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
From Coq Require Import ZArith Lia List Bool Arith.
Require Import ToroidalCorrelation SymbolicGeometry.
Import ListNotations.
Open Scope Z_scope.

(* Exponents encode a factorization over distinct primes, including zero
   exponents for unused primes. No primality or factorization algorithm is
   assumed here. *)
Definition prime_mu (e : nat) : Z :=
  match e with O => 1 | S O => -1 | _ => 0 end.
Fixpoint mobius_exponents (es : list nat) : Z :=
  match es with [] => 1 | e :: rest => prime_mu e * mobius_exponents rest end.
Definition squarefree_bit (es : list nat) := forallb (fun e => Nat.leb e 1) es.
Definition odd_support (es : list nat) :=
  fold_right (fun e b => xorb (Nat.eqb e 1) b) false es.
Definition negative_bit (es : list nat) := andb (squarefree_bit es) (odd_support es).

Definition encode_signed (z : Z) : bool * bool :=
  (negb (Z.eqb z 0), Z.ltb z 0).
Definition bit_int := indicator.
Definition decode_signed (bits : bool * bool) : Z :=
  bit_int (fst bits) * (1 - 2 * bit_int (snd bits)).
Definition ternary (z : Z) := z = -1 \/ z = 0 \/ z = 1.

Theorem mobius_signed_roundtrip : forall z, ternary z ->
  decode_signed (encode_signed z) = z.
Proof. intros z [-> | [-> | ->]]; reflexivity. Qed.

Theorem mobius_integer_lift : forall z w, ternary z -> ternary w ->
  encode_signed z = encode_signed w -> z = w.
Proof.
  intros z w Hz Hw H.
  rewrite <- (mobius_signed_roundtrip z Hz), <- (mobius_signed_roundtrip w Hw).
  now rewrite H.
Qed.

Theorem mobius_exponents_ternary : forall es, ternary (mobius_exponents es).
Proof.
  induction es as [|e es IH]; [right; right; reflexivity|].
  destruct e as [|[|e]]; destruct IH as [H|[H|H]];
    cbn [mobius_exponents prime_mu]; rewrite H; unfold ternary; lia.
Qed.

Theorem mobius_signed_encode : forall es,
  encode_signed (mobius_exponents es) = (squarefree_bit es, negative_bit es).
Proof.
  induction es as [|e es IH]; [reflexivity|].
  pose proof (mobius_exponents_ternary es) as [H|[H|H]];
  destruct e as [|[|e]];
    unfold encode_signed in IH; rewrite H in IH;
    unfold negative_bit, squarefree_bit, odd_support in *;
    cbn [mobius_exponents prime_mu forallb fold_right Nat.leb Nat.eqb];
    rewrite H;
    destruct (forallb (fun e => Nat.leb e 1) es),
             (fold_right (fun e b => xorb (Nat.eqb e 1) b) false es);
    try discriminate; reflexivity.
Qed.

Theorem mobius_f2_projection : forall es,
  Z.odd (mobius_exponents es) = squarefree_bit es.
Proof.
  intro es. pose proof (mobius_signed_encode es) as H.
  destruct (mobius_exponents_ternary es) as [E|[E|E]];
    rewrite E in H |- *; apply (f_equal fst) in H; exact H.
Qed.

Theorem mobius_sign_collision :
  mobius_exponents [1%nat] <> mobius_exponents [1%nat;1%nat] /\
  Z.odd (mobius_exponents [1%nat]) = Z.odd (mobius_exponents [1%nat;1%nat]).
Proof. split; discriminate || reflexivity. Qed.

Theorem magnitude_collision :
  (1 : Z) <> 3 /\ encode_signed 1 = encode_signed 3.
Proof. split; discriminate || reflexivity. Qed.

(* Actual divisor zeta transform on positive integer indices.
   Index zero is an independent coordinate, not an arithmetic divisor.
   F2 addition is XOR; no integer division or sign is needed for inversion. *)
Definition proper_divisors (n : nat) :=
  filter (fun d => Nat.eqb (n mod d) 0) (seq 1 (Nat.pred n)).
Definition proper_sum (f : nat -> bool) (n : nat) :=
  fold_right (fun d acc => xorb (f d) acc) false (proper_divisors n).
Definition zeta_f2 (f : nat -> bool) (n : nat) :=
  xorb (f n) (proper_sum f n).

Lemma proper_divisor_lt : forall n d,
  In d (proper_divisors n) -> (d < n)%nat.
Proof.
  intros n d H. unfold proper_divisors in H.
  apply filter_In in H as [H _]. apply in_seq in H. lia.
Qed.

Lemma proper_sum_ext : forall f g n,
  (forall d, (d < n)%nat -> f d = g d) -> proper_sum f n = proper_sum g n.
Proof.
  intros f g n H. unfold proper_sum.
  assert (L : forall ds, (forall d, In d ds -> (d < n)%nat) ->
    fold_right (fun d acc => xorb (f d) acc) false ds =
    fold_right (fun d acc => xorb (g d) acc) false ds).
  { induction ds as [|d ds IH]; intro D; [reflexivity|].
    cbn. rewrite H by (apply D; now left).
    rewrite IH; [reflexivity|]. intros k K. apply D. now right. }
  apply L. apply proper_divisor_lt.
Qed.

Fixpoint inverse_fuel (g : nat -> bool) (fuel n : nat) : bool :=
  match fuel with
  | O => false
  | S k => xorb (g n) (proper_sum (inverse_fuel g k) n)
  end.
Definition mobius_f2 (g : nat -> bool) (n : nat) :=
  inverse_fuel g (S n) n.

Lemma inverse_fuel_agrees : forall n g fuel,
  (n < fuel)%nat -> inverse_fuel g fuel n = mobius_f2 g n.
Proof.
  induction n using lt_wf_ind. intros g [|fuel] Hfuel; [lia|].
  unfold mobius_f2 at 1. cbn [inverse_fuel].
  f_equal. apply proper_sum_ext. intros d Hd.
  rewrite (H d Hd g fuel) by lia.
  rewrite (H d Hd g n) by lia. reflexivity.
Qed.

Lemma mobius_f2_equation : forall g n,
  mobius_f2 g n = xorb (g n) (proper_sum (mobius_f2 g) n).
Proof.
  intros g n. unfold mobius_f2 at 1. cbn [inverse_fuel].
  f_equal. apply proper_sum_ext. intros d Hd.
  now apply inverse_fuel_agrees.
Qed.

Theorem mobius_f2_inversion : forall f n, mobius_f2 (zeta_f2 f) n = f n.
Proof.
  intros f n. induction n using lt_wf_ind.
  rewrite mobius_f2_equation.
  rewrite (proper_sum_ext (mobius_f2 (zeta_f2 f)) f n H).
  unfold zeta_f2. destruct (f n), (proper_sum f n); reflexivity.
Qed.

Theorem mobius_f2_right_inverse : forall g n, zeta_f2 (mobius_f2 g) n = g n.
Proof.
  intros g n. unfold zeta_f2. rewrite mobius_f2_equation at 1.
  destruct (g n), (proper_sum (mobius_f2 g) n); reflexivity.
Qed.

Theorem mobius_f2_fixture :
  map (mobius_f2 (fun n => Nat.eqb n 1)) [1;2;3;4;5;6;7;8;9;10;11;12]%nat
  = [true;true;true;false;true;true;true;false;false;true;true;false].
Proof. vm_compute. reflexivity. Qed.

(* Reuse the signed sites and toroidal map from ToroidalCorrelation. *)
Definition site_channels (p : signed_site) := encode_signed (weight p).
Theorem signed_geometry_preservation : forall dx dy p,
  site_channels (wrap (translate dx dy p)) = site_channels p.
Proof. reflexivity. Qed.

Theorem signed_geometry_roundtrip : forall dx dy p, ternary (weight p) ->
  decode_signed (site_channels (wrap (translate dx dy p))) = weight p.
Proof.
  intros dx dy p H. rewrite signed_geometry_preservation.
  now apply mobius_signed_roundtrip.
Qed.

(* Reduction commutes with the integer divisor transform.  Thus inversion
   recovers the projected function, not its original signed magnitudes. *)
Definition zeta_Z (f : nat -> Z) (n : nat) :=
  f n + fold_right (fun d acc => f d + acc) 0 (proper_divisors n).

Lemma fold_sum_parity : forall (f : nat -> Z) (ds : list nat),
  Z.odd (fold_right (fun d acc => f d + acc) 0 ds) =
  fold_right (fun d acc => xorb (Z.odd (f d)) acc) false ds.
Proof.
  intros f ds. induction ds as [|d ds IH]; [reflexivity|].
  cbn [fold_right]. now rewrite Z.odd_add, IH.
Qed.

Theorem zeta_projection_commutes : forall f n,
  Z.odd (zeta_Z f n) = zeta_f2 (fun d => Z.odd (f d)) n.
Proof.
  intros f n. unfold zeta_Z, zeta_f2, proper_sum.
  now rewrite Z.odd_add, fold_sum_parity.
Qed.

Theorem projected_integer_inversion : forall f n,
  mobius_f2 (fun d => Z.odd (zeta_Z f d)) n = Z.odd (f n).
Proof.
  intros f n.
  assert (E : forall g h k fuel, (forall d, g d = h d) ->
    inverse_fuel g fuel k = inverse_fuel h fuel k).
  { intros g h k fuel. revert k.
    induction fuel as [|fuel IH]; intros k H; [reflexivity|].
    cbn [inverse_fuel]. rewrite H. f_equal.
    apply proper_sum_ext. intros d _. now apply IH. }
  unfold mobius_f2 at 1.
  rewrite (E _ (zeta_f2 (fun d => Z.odd (f d))) n (S n))
    by apply zeta_projection_commutes.
  apply mobius_f2_inversion.
Qed.

(* Same ternary state represented by the existing disjoint entry/exit masks.
   The first signed channel is their union and the second is exit polarity. *)
Theorem rupture_signed_channels : forall before after,
  encode_signed (bit_int (entered before after) - bit_int (exited before after)) =
    (xorb before after, exited before after).
Proof. intros [] []; reflexivity. Qed.

Theorem rupture_signed_decode : forall before after,
  decode_signed (xorb before after, exited before after) =
    bit_int (entered before after) - bit_int (exited before after).
Proof. intros [] []; reflexivity. Qed.

Theorem mobius_channel_decode : forall es,
  decode_signed (squarefree_bit es, negative_bit es) = mobius_exponents es.
Proof.
  intro es. rewrite <- mobius_signed_encode.
  apply mobius_signed_roundtrip. apply mobius_exponents_ternary.
Qed.

(* Factorizations of 1, 2, 3, 4, 6, 12, 30 respectively. *)
Theorem mobius_factorization_fixtures :
  map mobius_exponents [[]; [1]; [1]; [2]; [1;1]; [2;1]; [1;1;1]]%nat =
    [1;-1;-1;0;1;0;-1] /\
  map (fun es => (squarefree_bit es, negative_bit es))
      [[]; [1]; [1]; [2]; [1;1]; [2;1]; [1;1;1]]%nat =
    [(true,false);(true,true);(true,true);(false,false);
     (true,false);(false,false);(true,true)].
Proof. split; reflexivity. Qed.

Theorem proper_divisor_membership : forall n d,
  In d (proper_divisors n) <-> (1 <= d < n)%nat /\ Nat.divide d n.
Proof.
  intros n d. unfold proper_divisors.
  rewrite filter_In, in_seq, Nat.eqb_eq.
  split.
  - intros [[Hlow Hup] Hmod]. split; [lia|].
    now apply Nat.Lcm0.mod_divide.
  - intros [[Hlow Hup] Hdiv]. split; [lia|].
    now apply Nat.Lcm0.mod_divide.
Qed.

Print Assumptions mobius_signed_roundtrip.
Print Assumptions mobius_integer_lift.
Print Assumptions mobius_exponents_ternary.
Print Assumptions mobius_signed_encode.
Print Assumptions mobius_f2_projection.
Print Assumptions mobius_sign_collision.
Print Assumptions magnitude_collision.
Print Assumptions proper_divisor_lt.
Print Assumptions proper_sum_ext.
Print Assumptions inverse_fuel_agrees.
Print Assumptions mobius_f2_equation.
Print Assumptions mobius_f2_inversion.
Print Assumptions mobius_f2_right_inverse.
Print Assumptions mobius_f2_fixture.
Print Assumptions signed_geometry_preservation.
Print Assumptions signed_geometry_roundtrip.
Print Assumptions fold_sum_parity.
Print Assumptions zeta_projection_commutes.
Print Assumptions projected_integer_inversion.
Print Assumptions rupture_signed_channels.
Print Assumptions rupture_signed_decode.
Print Assumptions mobius_channel_decode.
Print Assumptions mobius_factorization_fixtures.
Print Assumptions proper_divisor_membership.
