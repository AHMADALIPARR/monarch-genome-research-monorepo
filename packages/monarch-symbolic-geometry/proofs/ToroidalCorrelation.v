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
From Coq Require Import ZArith Lia List.
Require Import RamanujanSums.
Import ListNotations.
Open Scope Z_scope.

Record signed_site := Site { sx : Z; sy : Z; weight : Z }.
Definition translate (dx dy : Z) (p : signed_site) :=
  Site (sx p + dx) (sy p + dy) (weight p).
Definition wrap (p : signed_site) :=
  Site (sx p mod 9) (sy p mod 9) (weight p).
Definition reverse_polarity (p : signed_site) :=
  Site (sx p) (sy p) (-weight p).

Definition pair_score (p q : signed_site) : Z :=
  (weight p * weight q) *
    (ramanujan9 (sx p - sx q) * ramanujan9 (sy p - sy q)).

(* Sum over ordered pairs, including diagonal terms in the autocorrelation. *)
Definition pair_total {A} (f : A -> A -> Z) (xs ys : list A) : Z :=
  fold_right
    (fun p total => fold_right (fun q row => f p q + row) 0 ys + total)
    0 xs.

Lemma pair_total_map : forall A (f : A -> A -> Z) (g : A -> A),
  (forall p q, f (g p) (g q) = f p q) ->
  forall xs ys, pair_total f (map g xs) (map g ys) = pair_total f xs ys.
Proof.
  intros A f g H xs ys. unfold pair_total.
  induction xs as [|p xs IH]; [reflexivity|].
  cbn [map fold_right]. rewrite IH. clear IH.
  assert (E : fold_right (fun q row => f (g p) q + row) 0 (map g ys)
            = fold_right (fun q row => f p q + row) 0 ys).
  { induction ys as [|q ys IHy]; [reflexivity|].
    cbn [map fold_right]. now rewrite H, IHy. }
  now rewrite E.
Qed.

Definition correlation9 := pair_total pair_score.

Theorem correlation9_translation : forall dx dy xs ys,
  correlation9 (map (translate dx dy) xs) (map (translate dx dy) ys)
  = correlation9 xs ys.
Proof.
  intros dx dy. unfold correlation9. apply pair_total_map.
  intros p q. unfold pair_score, translate. cbn [sx sy weight].
  replace (sx p + dx - (sx q + dx)) with (sx p - sx q) by ring.
  replace (sy p + dy - (sy q + dy)) with (sy p - sy q) by ring.
  reflexivity.
Qed.

Lemma wrapped_difference : forall a b,
  ramanujan9 (a mod 9 - b mod 9) = ramanujan9 (a-b).
Proof.
  intros a b.
  pose proof (Z.div_mod a 9 ltac:(discriminate)).
  pose proof (Z.div_mod b 9 ltac:(discriminate)).
  replace (a mod 9 - b mod 9) with (a-b+(b/9-a/9)*9) by lia.
  apply ramanujan9_period.
Qed.

Theorem correlation9_wrap : forall xs ys,
  correlation9 (map wrap xs) (map wrap ys) = correlation9 xs ys.
Proof.
  unfold correlation9. apply pair_total_map.
  intros p q. unfold pair_score, wrap. cbn [sx sy weight].
  now repeat rewrite wrapped_difference.
Qed.

Theorem correlation9_toroidal_translation : forall dx dy xs ys,
  correlation9 (map (fun p => wrap (translate dx dy p)) xs)
               (map (fun p => wrap (translate dx dy p)) ys)
  = correlation9 xs ys.
Proof.
  intros dx dy xs ys.
  rewrite <- (@map_map _ _ _ (translate dx dy) wrap xs).
  rewrite <- (@map_map _ _ _ (translate dx dy) wrap ys).
  now rewrite correlation9_wrap, correlation9_translation.
Qed.

Theorem correlation9_global_polarity_collision : forall xs ys,
  correlation9 (map reverse_polarity xs) (map reverse_polarity ys)
  = correlation9 xs ys.
Proof.
  unfold correlation9. apply pair_total_map.
  intros p q. unfold pair_score, reverse_polarity. cbn [weight sx sy].
  ring.
Qed.

Definition corner_sites := [Site 0 0 1; Site 8 0 1; Site 0 8 1; Site 8 8 1].
Definition center_sites := map (fun p => wrap (translate 4 4 p)) corner_sites.

Theorem correlation9_fixture :
  center_sites = [Site 4 4 1; Site 3 4 1; Site 4 3 1; Site 3 3 1]
  /\ correlation9 corner_sites corner_sites = 144
  /\ correlation9 center_sites center_sites = 144.
Proof. repeat split; reflexivity. Qed.

Print Assumptions correlation9_translation.
Print Assumptions correlation9_wrap.
Print Assumptions correlation9_toroidal_translation.
Print Assumptions correlation9_global_polarity_collision.
Print Assumptions correlation9_fixture.
