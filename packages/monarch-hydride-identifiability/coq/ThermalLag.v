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
From Coq Require Import QArith Qreduction Qring Qfield Lqa.
Open Scope Q_scope.

Definition ramp (t0 slope t : Q) := t0 + slope*t.
Definition steady_sample (t0 slope tau t : Q) := ramp t0 slope t - tau*slope.
Definition warming (tc tau r : Q) := tc + tau*r.
Definition cooling (tc tau r : Q) := tc - tau*r.
Definition gap (h tau r : Q) := h + 2*tau*r.

(* The affine candidate has slope s and satisfies tau*s = sensor - sample. *)
Theorem steady_affine_balance : forall t0 s tau t,
  ramp t0 s t - steady_sample t0 s tau t == tau*s.
Proof. intros; unfold steady_sample; ring. Qed.

Theorem steady_affine_increment : forall t0 s tau t dt,
  steady_sample t0 s tau (t+dt) - steady_sample t0 s tau t == s*dt.
Proof. intros; unfold steady_sample, ramp; ring. Qed.

Theorem affine_offset_unique : forall t0 s tau t k,
  ramp t0 s t - (ramp t0 s t + k) == tau*s -> k == -tau*s.
Proof. intros; nra. Qed.

Theorem warming_crossing : forall tc tau r, steady_sample (warming tc tau r) r tau 0 == tc.
Proof. intros; unfold steady_sample, warming, ramp; ring. Qed.

Theorem cooling_crossing : forall tc tau r, steady_sample (cooling tc tau r) (-r) tau 0 == tc.
Proof. intros; unfold steady_sample, cooling, ramp; ring. Qed.

Theorem warming_cooling_sign : forall tc tau r,
  0 <= tau -> 0 <= r -> cooling tc tau r <= tc /\ tc <= warming tc tau r.
Proof. intros; unfold cooling, warming; split; nra. Qed.

Theorem symmetric_identifies_midpoint_product : forall tc tau r w c,
  w == warming tc tau r -> c == cooling tc tau r ->
  (w+c)/2 == tc /\ (w-c)/2 == tau*r.
Proof. intros tc tau r w c Hw Hc; setoid_rewrite Hw; setoid_rewrite Hc; unfold warming, cooling; split; field. Qed.

Theorem symmetric_product_collision :
  warming (549#2) 25 (1#2) == warming (549#2) 50 (1#4) /\
  cooling (549#2) 25 (1#2) == cooling (549#2) 50 (1#4) /\
  ~ (25 == 50) /\ ~ ((1#2) == (1#4)).
Proof. unfold warming, cooling; repeat split; try ring; discriminate. Qed.

Theorem reported_pair_exact_conditional_example :
  warming (549#2) 25 (1#2) == 287 /\ cooling (549#2) 25 (1#2) == 262.
Proof. unfold warming, cooling; split; ring. Qed.

Theorem asymmetric_cross_products : forall tc tau rc rw w c,
  w == warming tc tau rw -> c == cooling tc tau rc ->
  w-c == (rc+rw)*tau /\ rc*w + rw*c == (rc+rw)*tc.
Proof. intros tc tau rc rw w c Hw Hc; setoid_rewrite Hw; setoid_rewrite Hc; unfold warming, cooling; split; ring. Qed.

Theorem asymmetric_recovery : forall tc tau rc rw w c,
  ~ (rc+rw == 0) ->
  w == warming tc tau rw -> c == cooling tc tau rc ->
  (w-c)/(rc+rw) == tau /\ (rc*w + rw*c)/(rc+rw) == tc.
Proof.
  intros tc tau rc rw w c Hn Hw Hc.
  destruct (asymmetric_cross_products tc tau rc rw w c Hw Hc) as [Hp Hm].
  split; [setoid_rewrite Hp|setoid_rewrite Hm]; field; exact Hn.
Qed.

Theorem two_rate_cross_products : forall h tau r1 r2 d1 d2,
  d1 == gap h tau r1 -> d2 == gap h tau r2 ->
  d2-d1 == 2*(r2-r1)*tau /\ r2*d1-r1*d2 == (r2-r1)*h.
Proof. intros h tau r1 r2 d1 d2 Hd1 Hd2; setoid_rewrite Hd1; setoid_rewrite Hd2; unfold gap; split; ring. Qed.

Theorem two_rate_recovery : forall h tau r1 r2 d1 d2,
  ~ (r2-r1 == 0) ->
  d1 == gap h tau r1 -> d2 == gap h tau r2 ->
  (d2-d1)/(2*(r2-r1)) == tau /\ (r2*d1-r1*d2)/(r2-r1) == h.
Proof.
  intros h tau r1 r2 d1 d2 Hn Hd1 Hd2.
  destruct (two_rate_cross_products h tau r1 r2 d1 d2 Hd1 Hd2) as [Ht Hh].
  split; [setoid_rewrite Ht|setoid_rewrite Hh]; field; exact Hn.
Qed.

Theorem equal_rate_collision : forall h tau r u,
  gap h tau r == gap (h - 2*u*r) (tau+u) r.
Proof. intros; unfold gap; ring. Qed.

Theorem same_rate_with_noisy_gap : forall h tau r e1 e2,
  (gap h tau r + e2) - (gap h tau r + e1) == e2-e1.
Proof. intros; ring. Qed.

Theorem two_rate_tau_error_scaled : forall h tau r1 r2 e1 e2 eps1 eps2,
  -eps1 <= e1 <= eps1 -> -eps2 <= e2 <= eps2 ->
  let err := (gap h tau r2 + e2) - (gap h tau r1 + e1) - 2*(r2-r1)*tau in
  -(eps1+eps2) <= err <= eps1+eps2.
Proof. intros h tau r1 r2 e1 e2 eps1 eps2 [H11 H12] [H21 H22]; cbv zeta; unfold gap; split; nra. Qed.

Theorem two_rate_intercept_error_scaled : forall h tau r1 r2 e1 e2 eps1 eps2,
  0 <= r1 -> 0 <= r2 ->
  -eps1 <= e1 <= eps1 -> -eps2 <= e2 <= eps2 ->
  let err := r2*(gap h tau r1 + e1)-r1*(gap h tau r2 + e2)-(r2-r1)*h in
  -(r2*eps1+r1*eps2) <= err <= r2*eps1+r1*eps2.
Proof. intros h tau r1 r2 e1 e2 eps1 eps2 Hr1 Hr2 [H11 H12] [H21 H22]; cbv zeta; unfold gap; split; nra. Qed.

Definition observation (tc tau r : Q) : Q * Q :=
  (Qred (warming tc tau r), Qred (cooling tc tau r)).

Theorem no_universal_positive_lag_decoder :
  ~ exists decode : Q * Q -> Q, forall tc tau r,
      0 < tau -> 0 < r -> decode (observation tc tau r) == tau.
Proof.
  intros [decode HD].
  destruct symmetric_product_collision as [Hw [Hc [Htau _]]].
  assert (Hsame : observation (549#2) 25 (1#2) =
                  observation (549#2) 50 (1#4)).
  { unfold observation. rewrite (Qred_complete _ _ Hw), (Qred_complete _ _ Hc).
    reflexivity. }
  assert (H1 : decode (observation (549#2) 25 (1#2)) == 25) by (apply HD; lra).
  assert (H2 : decode (observation (549#2) 50 (1#4)) == 50) by (apply HD; lra).
  rewrite Hsame in H1; apply Htau; etransitivity; [symmetry; exact H1|exact H2].
Qed.

Theorem thermal_vs_intrinsic_gap_collision :
  gap 25 0 (1#2) == 25 /\ gap 0 25 (1#2) == 25.
Proof. unfold gap; split; ring. Qed.

(* Conditional bound: 1/4 K gap, both rate magnitudes in [1/10,1/5]
   K/min, no intrinsic hysteresis. The exact inputs idealize reported
   approximate values and do not establish any measured relaxation time. *)
Theorem conditional_quarter_kelvin_bound : forall tau rw rc,
  (1#10) <= rw <= (1#5) ->
  (1#10) <= rc <= (1#5) ->
  0 <= tau -> (rw+rc)*tau == 1#4 ->
  (5#8) <= tau <= (5#4).
Proof.
  intros tau rw rc [Hw1 Hw2] [Hc1 Hc2] Htau Hgap.
  split; nra.
Qed.
