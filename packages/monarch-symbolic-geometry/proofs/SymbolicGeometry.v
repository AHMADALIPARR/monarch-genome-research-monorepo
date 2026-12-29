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
From Coq Require Import ZArith Lia List Bool.
Import ListNotations.
Open Scope Z_scope.

Definition point := (Z * Z)%type.

Record symbol := {
  canonical_id : nat;
  glyph_position : point
}.

Definition map_glyph (f : point -> point) (s : symbol) : symbol :=
  {| canonical_id := canonical_id s; glyph_position := f (glyph_position s) |}.

Theorem symbol_identity_preservation : forall f s,
  canonical_id (map_glyph f s) = canonical_id s.
Proof. reflexivity. Qed.

Theorem transformation_composition : forall f g s,
  map_glyph g (map_glyph f s) = map_glyph (fun p => g (f p)) s.
Proof. reflexivity. Qed.

Definition squared_distance (p q : point) : Z :=
  (fst p - fst q)^2 + (snd p - snd q)^2.

Definition integer_linear (a b c d : Z) (p : point) : point :=
  (a * fst p + b * snd p, c * fst p + d * snd p).

Theorem integer_orthogonal_distance : forall a b c d p q,
  a*a + c*c = 1 -> b*b + d*d = 1 -> a*b + c*d = 0 ->
  squared_distance (integer_linear a b c d p) (integer_linear a b c d q) =
  squared_distance p q.
Proof.
  intros a b c d [px py] [qx qy] Hx Hy Hxy.
  change ((a * px + b * py - (a * qx + b * qy)) ^ 2 +
          (c * px + d * py - (c * qx + d * qy)) ^ 2 =
          (px-qx)^2 + (py-qy)^2).
  replace
    ((a * px + b * py - (a * qx + b * qy)) ^ 2 +
     (c * px + d * py - (c * qx + d * qy)) ^ 2)
    with ((a*a + c*c) * (px-qx)^2 + (b*b + d*d) * (py-qy)^2 +
          2 * (a*b + c*d) * (px-qx) * (py-qy)) by ring.
  rewrite Hx, Hy, Hxy; ring.
Qed.

Theorem quarter_turn_distance : forall p q,
  squared_distance (integer_linear 0 (-1) 1 0 p)
                   (integer_linear 0 (-1) 1 0 q) = squared_distance p q.
Proof. intros; apply integer_orthogonal_distance; reflexivity. Qed.

Theorem axis_reflection_distance : forall p q,
  squared_distance (integer_linear 1 0 0 (-1) p)
                   (integer_linear 1 0 0 (-1) q) = squared_distance p q.
Proof. intros; apply integer_orthogonal_distance; reflexivity. Qed.

Definition coactivity_count (samples : list (bool * bool)) : nat :=
  length (filter (fun xy => fst xy && snd xy) samples).

(* Unit-duration sample windows; the exact ratio is count / length.
   An empty sample has no ratio and is not interpreted as zero resonance. *)
Definition resonance_ratio (samples : list (bool * bool)) : option (nat * nat) :=
  match samples with
  | [] => None
  | _ :: _ => Some (coactivity_count samples, length samples)
  end.

Theorem sampled_resonance_bounds : forall samples numerator denominator,
  resonance_ratio samples = Some (numerator, denominator) ->
  (0 < denominator /\ numerator <= denominator)%nat.
Proof.
  intros [|p samples] n d H; cbn [resonance_ratio] in H.
  - discriminate.
  - injection H as <- <-. split; [simpl; lia |].
    assert (B : forall xs, (coactivity_count xs <= length xs)%nat).
    { unfold coactivity_count.
      induction xs as [|[x y] xs IH]; [reflexivity |].
      destruct x, y; simpl in *; lia. }
    exact (B (p :: samples)).
Qed.

Definition wrap_point (width height : Z) (p : point) : point :=
  (fst p mod width, snd p mod height).

Theorem wrap_period : forall period x k,
  period <> 0 -> (x+k*period) mod period = x mod period.
Proof.
  intros. rewrite Z.add_mod by assumption.
  now rewrite Z.mod_mul, Z.add_0_r, Z.mod_mod by assumption.
Qed.

Theorem toroidal_periodicity : forall w h x y k l,
  0 < w -> 0 < h ->
  wrap_point w h (x+k*w, y+l*h) = wrap_point w h (x,y).
Proof.
  intros. unfold wrap_point; cbn.
  rewrite !wrap_period by lia. reflexivity.
Qed.

Definition periodic_step (w h : Z) (p delta : point) : point :=
  wrap_point w h (fst p + fst delta, snd p + snd delta).

Theorem periodic_step_representation_independent : forall w h x y dx dy k l,
  0 < w -> 0 < h ->
  periodic_step w h (x+k*w, y+l*h) (dx,dy) = periodic_step w h (x,y) (dx,dy).
Proof.
  intros. unfold periodic_step; cbn [fst snd].
  replace (x+k*w+dx) with (x+dx+k*w) by ring.
  replace (y+l*h+dy) with (y+dy+l*h) by ring.
  now apply toroidal_periodicity.
Qed.

Theorem periodic_step_within_board : forall w h p delta,
  0 < w -> 0 < h ->
  0 <= fst (periodic_step w h p delta) < w /\
  0 <= snd (periodic_step w h p delta) < h.
Proof.
  intros. unfold periodic_step, wrap_point; cbn [fst snd].
  split; now apply Z.mod_pos_bound.
Qed.

Section Boundary.
  Context {Vertex : Type}.
  Variable inside : Vertex -> bool.
  Variable edges : list (Vertex * Vertex).

  Definition edge_boundary : list (Vertex * Vertex) :=
    filter (fun e => inside (fst e) && negb (inside (snd e))) edges.
  Definition internal_boundary : list Vertex := map fst edge_boundary.
  Definition external_boundary : list Vertex := map snd edge_boundary.

  Theorem boundary_edge_consistency : forall u v,
    In (u,v) edge_boundary <-> In (u,v) edges /\ inside u = true /\ inside v = false.
  Proof.
    intros. unfold edge_boundary. rewrite filter_In, andb_true_iff, negb_true_iff.
    reflexivity.
  Qed.

  Theorem boundary_endpoint_separation : forall u v,
    In u internal_boundary -> In v external_boundary ->
    inside u = true /\ inside v = false.
  Proof.
    intros u v Hu Hv. unfold internal_boundary in Hu. unfold external_boundary in Hv.
    apply in_map_iff in Hu as [[a b] [Eu Hu]].
    apply in_map_iff in Hv as [[c d] [Ev Hv]].
    cbn in Eu, Ev. subst a d.
    apply boundary_edge_consistency in Hu as [_ [Hu _]].
    apply boundary_edge_consistency in Hv as [_ [_ Hv]].
    split; assumption.
  Qed.
End Boundary.

Section Trace.
  Context {State : Type}.
  Variable step : State -> option State.

  (* All state changes are recorded, including the initial state.
     The function models an explicit step budget and halting at None. *)
  Fixpoint run_trace (fuel : nat) (s : State) : list State :=
    match fuel with
    | O => [s]
    | S remaining =>
        match step s with
        | None => [s]
        | Some next => s :: run_trace remaining next
        end
    end.

  Inductive bounded_trace : nat -> State -> list State -> Prop :=
  | trace_empty_budget : forall s, bounded_trace O s [s]
  | trace_halt : forall n s, step s = None -> bounded_trace (S n) s [s]
  | trace_step : forall n s next suffix,
      step s = Some next -> bounded_trace n next suffix ->
      bounded_trace (S n) s (s :: suffix).

  Theorem run_trace_consistency : forall n s,
    bounded_trace n s (run_trace n s).
  Proof.
    induction n as [|n IH]; intros s; cbn.
    - constructor.
    - destruct (step s) eqn:E.
      + econstructor; [exact E | apply IH].
      + constructor; exact E.
  Qed.

  Theorem trace_is_functional : forall n s history,
    bounded_trace n s history -> history = run_trace n s.
  Proof.
    intros n s history H.
    induction H; cbn; try rewrite H; congruence.
  Qed.

  Theorem bounded_trace_deterministic : forall n s a b,
    bounded_trace n s a -> bounded_trace n s b -> a = b.
  Proof.
    intros n s a b Ha Hb.
    now rewrite (trace_is_functional _ _ _ Ha), (trace_is_functional _ _ _ Hb).
  Qed.
End Trace.

Print Assumptions symbol_identity_preservation.
Print Assumptions transformation_composition.
Print Assumptions integer_orthogonal_distance.
Print Assumptions quarter_turn_distance.
Print Assumptions axis_reflection_distance.
Print Assumptions sampled_resonance_bounds.
Print Assumptions wrap_period.
Print Assumptions toroidal_periodicity.
Print Assumptions periodic_step_representation_independent.
Print Assumptions periodic_step_within_board.
Print Assumptions boundary_edge_consistency.
Print Assumptions boundary_endpoint_separation.
Print Assumptions run_trace_consistency.
Print Assumptions trace_is_functional.
Print Assumptions bounded_trace_deterministic.

(* Each observation is (before, after); the list enumerates a fixed lattice. *)
Definition entered (before after : bool) := andb (negb before) after.
Definition exited (before after : bool) := andb before (negb after).

Theorem rupture_partition : forall a b,
  xorb a b = orb (entered a b) (exited a b).
Proof. now destruct a, b. Qed.

Theorem rupture_disjoint : forall a b,
  andb (entered a b) (exited a b) = false.
Proof. now destruct a, b. Qed.

Definition indicator (b : bool) : Z := if b then 1 else 0.
Definition pop (p : bool * bool -> bool) (xs : list (bool * bool)) :=
  fold_right (fun x z => indicator (p x) + z) 0 xs.

Theorem rupture_population_balance : forall xs,
  pop snd xs - pop fst xs =
    pop (fun x => entered (fst x) (snd x)) xs -
    pop (fun x => exited (fst x) (snd x)) xs.
Proof.
  intros xs; induction xs as [|[a b] xs IH]; [reflexivity|].
  unfold pop in *; cbn [fold_right fst snd].
  destruct a, b; cbn [entered exited indicator andb negb]; lia.
Qed.

Print Assumptions rupture_partition.
Print Assumptions rupture_disjoint.
Print Assumptions rupture_population_balance.
