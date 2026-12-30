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
From Coq Require Import List ZArith QArith Ring.
Require Import JohnsonReduction.
Import ListNotations.
Open Scope Z_scope.

(* Pointwise, dimension-independent Cayley transport. The shift is
   multiplication by i*h/2 in a complex linear space. The solve equations
   and injectivity are explicit hypotheses, not a claim of existence of
   inverses for arbitrary operators. *)
Section Cayley.
  Context {X Y : Type}.
  Variables (HX : X -> X) (HY : Y -> Y) (T : X -> Y).
  Variables (addX subX : X -> X -> X) (addY subY : Y -> Y -> Y).
  Variables (shiftX : X -> X) (shiftY : Y -> Y).
  Hypothesis T_H : forall x, T (HX x) = HY (T x).
  Hypothesis T_add : forall x y, T (addX x y) = addY (T x) (T y).
  Hypothesis T_sub : forall x y, T (subX x y) = subY (T x) (T y).
  Hypothesis T_shift : forall x, T (shiftX x) = shiftY (T x).
  Definition denX x := addX x (shiftX (HX x)).
  Definition denY y := addY y (shiftY (HY y)).
  Definition numX x := subX x (shiftX (HX x)).
  Definition numY y := subY y (shiftY (HY y)).
  Variables (UX : X -> X) (UY : Y -> Y).
  Hypothesis solveX : forall x, denX (UX x) = numX x.
  Hypothesis solveY : forall y, denY (UY y) = numY y.
  Hypothesis denY_injective : forall y z, denY y = denY z -> y = z.

  Lemma denominator_transport : forall x, T (denX x) = denY (T x).
  Proof. intros; unfold denX, denY; rewrite T_add, T_shift, T_H; reflexivity. Qed.
  Lemma numerator_transport : forall x, T (numX x) = numY (T x).
  Proof. intros; unfold numX, numY; rewrite T_sub, T_shift, T_H; reflexivity. Qed.
  Theorem cayley_intertwiner : forall x, T (UX x) = UY (T x).
  Proof.
    intro x. apply denY_injective.
    rewrite <- denominator_transport, solveX, numerator_transport, solveY.
    reflexivity.
  Qed.
End Cayley.

Fixpoint walk_iter {X : Type} (U : X -> X) (n : nat) (x : X) : X :=
  match n with O => x | S k => U (walk_iter U k x) end.

Theorem iterated_walk_equivariance :
  forall (X Y : Type) (U : X -> X) (V : Y -> Y) (E : X -> Y),
    (forall x, E (U x) = V (E x)) ->
    forall n x, E (walk_iter U n x) = walk_iter V n (E x).
Proof.
  intros X Y U V E H n; induction n as [|n IH]; intro x.
  - reflexivity.
  - simpl; rewrite H, IH; reflexivity.
Qed.

Theorem exact_encoded_recovery :
  forall (X Y : Type) (U : X -> X) (V : Y -> Y)
         (E : X -> Y) (D : Y -> X),
    (forall x, E (U x) = V (E x)) ->
    (forall x, D (E x) = x) ->
    forall n x, D (walk_iter V n (E x)) = walk_iter U n x.
Proof.
  intros X Y U V E D H HD n x.
  rewrite <- (iterated_walk_equivariance X Y U V E H n x).
  apply HD.
Qed.

(* Use the actual matrices from the spectral milestone, with its h=2
   convention C=(I+iH)^(-1)(I-iH). No diagonalization or new Hamiltonian. *)
Definition Rplus : matrix := addmat (scale (-51) (ident 3)) (scale (-8) (ones 3)).
Definition Splus : matrix := addmat (scale 68 (ident 3)) (scale (-36) (ones 3)).
Theorem cayley_even_real : mm R4 Vplus = mm Vplus Rplus.
Proof. vm_compute; reflexivity. Qed.
Theorem cayley_even_imag : mm S4 Vplus = mm Vplus Splus.
Proof. vm_compute; reflexivity. Qed.
Theorem reduced_even_real_equation :
  addmat Rplus (scale (-1) (mm Kplus Splus)) = scale 85 (ident 3).
Proof. vm_compute; reflexivity. Qed.
Theorem reduced_even_imag_equation :
  addmat Splus (mm Kplus Rplus) = scale (-85) Kplus.
Proof. vm_compute; reflexivity. Qed.
Theorem reduced_even_unitary_real :
  addmat (mm (transpose Rplus) Rplus) (mm (transpose Splus) Splus) =
  scale (85*85) (ident 3).
Proof. vm_compute; reflexivity. Qed.
Theorem reduced_even_unitary_imag :
  mm (transpose Rplus) Splus = mm (transpose Splus) Rplus.
Proof. vm_compute; reflexivity. Qed.
Theorem reduced_even_not_identity : Rplus <> scale 85 (ident 3).
Proof. vm_compute; discriminate. Qed.

(* Integer numerators of rational complex amplitudes. The common positive
   denominator is multiplied by 85 at each step. This representation
   avoids square roots, floating point, and approximate eigensolvers. *)
Record triple := mk3 { c0 : Z; c1 : Z; c2 : Z }.
Definition six := (triple * triple)%type.
Definition small := (triple * triple)%type. (* real, imaginary *)
Definition large := (six * six)%type. (* real, imaginary *)
Definition add3 (a b : triple) :=
  mk3 (c0 a+c0 b) (c1 a+c1 b) (c2 a+c2 b).
Definition scale3 (k : Z) (a : triple) :=
  mk3 (k*c0 a) (k*c1 a) (k*c2 a).
Definition total3 (a : triple) := c0 a+c1 a+c2 a.
Definition broadcast (k : Z) := mk3 k k k.
Definition add6 (a b : six) : six :=
  (add3 (fst a) (fst b), add3 (snd a) (snd b)).
Definition scale6 (k : Z) (a : six) : six :=
  (scale3 k (fst a), scale3 k (snd a)).
Definition scale_complex (k : Z) (a : small) : small :=
  (scale3 k (fst a), scale3 k (snd a)).

Definition r4_apply (v : six) : six :=
  let '(a,b) := v in
  let t := broadcast (-4*(total3 a+total3 b)) in
  (add3 (add3 (scale3 17 a) (scale3 (-68) b)) t,
   add3 (add3 (scale3 17 b) (scale3 (-68) a)) t).
Definition s4_apply (v : six) : six :=
  let '(a,b) := v in
  let t := broadcast (-18*(total3 a+total3 b)) in
  let u := add3 (scale3 34 (add3 a b)) t in (u,u).
Definition rplus_apply (a : triple) :=
  add3 (scale3 (-51) a) (broadcast (-8*total3 a)).
Definition splus_apply (a : triple) :=
  add3 (scale3 68 a) (broadcast (-36*total3 a)).

(* Explicit matrices also checked against the imported constructions. *)
Definition R_explicit : matrix :=
  [[13;-4;-4;-72;-4;-4];[-4;13;-4;-4;-72;-4];[-4;-4;13;-4;-4;-72];
   [-72;-4;-4;13;-4;-4];[-4;-72;-4;-4;13;-4];[-4;-4;-72;-4;-4;13]].
Definition S_explicit : matrix :=
  [[16;-18;-18;16;-18;-18];[-18;16;-18;-18;16;-18];[-18;-18;16;-18;-18;16];
   [16;-18;-18;16;-18;-18];[-18;16;-18;-18;16;-18];[-18;-18;16;-18;-18;16]].
Definition RP_explicit : matrix := [[-59;-8;-8];[-8;-59;-8];[-8;-8;-59]].
Definition SP_explicit : matrix := [[32;-36;-36];[-36;32;-36];[-36;-36;32]].
Lemma R_expansion : R4 = R_explicit. Proof. vm_compute; reflexivity. Qed.
Lemma S_expansion : S4 = S_explicit. Proof. vm_compute; reflexivity. Qed.
Lemma RP_expansion : Rplus = RP_explicit. Proof. vm_compute; reflexivity. Qed.
Lemma SP_expansion : Splus = SP_explicit. Proof. vm_compute; reflexivity. Qed.
Definition col3 (v : triple) : matrix := [[c0 v];[c1 v];[c2 v]].
Definition col6 (v : six) : matrix := col3 (fst v) ++ col3 (snd v).

Ltac coordinate_ring :=
  repeat first [ reflexivity | solve [ring] | progress f_equal ].

Theorem full_real_action : forall v,
  col6 (r4_apply v) = mm R4 (col6 v).
Proof.
  intros [[a b c] [d e f]]; rewrite R_expansion.
  cbv beta iota zeta delta [col6 col3 r4_apply add3 scale3 broadcast total3 c0 c1 c2
       fst snd app R_explicit mm transpose dot map combine fold_right seq nth hd length].
  coordinate_ring.
Qed.
Theorem full_imag_action : forall v,
  col6 (s4_apply v) = mm S4 (col6 v).
Proof.
  intros [[a b c] [d e f]]; rewrite S_expansion.
  cbv beta iota zeta delta [col6 col3 s4_apply add3 scale3 broadcast total3 c0 c1 c2
       fst snd app S_explicit mm transpose dot map combine fold_right seq nth hd length].
  coordinate_ring.
Qed.
Theorem reduced_real_action : forall v,
  col3 (rplus_apply v) = mm Rplus (col3 v).
Proof.
  intros [a b c]; rewrite RP_expansion.
  cbv beta iota zeta delta [col3 rplus_apply add3 scale3 broadcast total3 c0 c1 c2
       fst snd RP_explicit mm transpose dot map combine fold_right seq nth hd length].
  coordinate_ring.
Qed.
Theorem reduced_imag_action : forall v,
  col3 (splus_apply v) = mm Splus (col3 v).
Proof.
  intros [a b c]; rewrite SP_expansion.
  cbv beta iota zeta delta [col3 splus_apply add3 scale3 broadcast total3 c0 c1 c2
       fst snd SP_explicit mm transpose dot map combine fold_right seq nth hd length].
  coordinate_ring.
Qed.

Definition encode_even3 (a : triple) : six := (a,a).
Definition encode_odd3 (a : triple) : six := (a,scale3 (-1) a).
Definition encode_even (v : small) : large :=
  (encode_even3 (fst v), encode_even3 (snd v)).
Definition encode_odd (v : small) : large :=
  (encode_odd3 (fst v), encode_odd3 (snd v)).
Definition full_num_step (v : large) : large :=
  (add6 (r4_apply (fst v)) (scale6 (-1) (s4_apply (snd v))),
   add6 (s4_apply (fst v)) (r4_apply (snd v))).
Definition plus_num_step (v : small) : small :=
  (add3 (rplus_apply (fst v)) (scale3 (-1) (splus_apply (snd v))),
   add3 (splus_apply (fst v)) (rplus_apply (snd v))).
Definition odd_num_step : small -> small := scale_complex 85.

Theorem even_num_intertwiner : forall v,
  encode_even (plus_num_step v) = full_num_step (encode_even v).
Proof.
  intros [[a b c] [d e f]].
  cbv beta iota zeta delta [encode_even encode_even3 full_num_step plus_num_step
       r4_apply s4_apply rplus_apply splus_apply add6 scale6
       add3 scale3 broadcast total3 fst snd c0 c1 c2].
  coordinate_ring.
Qed.
Theorem odd_num_intertwiner : forall v,
  encode_odd (odd_num_step v) = full_num_step (encode_odd v).
Proof.
  intros [[a b c] [d e f]].
  cbv beta iota zeta delta [encode_odd encode_odd3 full_num_step odd_num_step scale_complex
       r4_apply s4_apply add6 scale6 add3 scale3 broadcast total3 fst snd c0 c1 c2].
  coordinate_ring.
Qed.
Theorem even_num_steps : forall n v,
  walk_iter full_num_step n (encode_even v) =
  encode_even (walk_iter plus_num_step n v).
Proof.
  intros n v; symmetry.
  apply (iterated_walk_equivariance small large plus_num_step
           full_num_step encode_even even_num_intertwiner).
Qed.
Theorem odd_num_steps : forall n v,
  walk_iter full_num_step n (encode_odd v) =
  encode_odd (walk_iter odd_num_step n v).
Proof.
  intros n v; symmetry.
  apply (iterated_walk_equivariance small large odd_num_step
           full_num_step encode_odd odd_num_intertwiner).
Qed.

(* V^T V=2I, so the normalized left inverse is V^T/2.
   V itself is not the orthonormal embedding V/sqrt(2). *)
Definition decode_even3 (v : six) := add3 (fst v) (snd v).
Definition decode_odd3 (v : six) := add3 (fst v) (scale3 (-1) (snd v)).
Definition decode_even_num (v : large) : small :=
  (decode_even3 (fst v), decode_even3 (snd v)).
Definition decode_odd_num (v : large) : small :=
  (decode_odd3 (fst v), decode_odd3 (snd v)).
Lemma even_decode_num : forall v, decode_even_num (encode_even v) = scale_complex 2 v.
Proof.
  intros [[a b c] [d e f]].
  cbv beta iota zeta delta [decode_even_num decode_even3 encode_even encode_even3
       scale_complex add3 scale3 fst snd c0 c1 c2].
  coordinate_ring.
Qed.
Lemma odd_decode_num : forall v, decode_odd_num (encode_odd v) = scale_complex 2 v.
Proof.
  intros [[a b c] [d e f]].
  cbv beta iota zeta delta [decode_odd_num decode_odd3 encode_odd encode_odd3
       scale_complex add3 scale3 fst snd c0 c1 c2].
  coordinate_ring.
Qed.

Fixpoint step_den (n : nat) : positive :=
  match n with O => 1%positive | S k => Pos.mul 85 (step_den k) end.
Definition qtriple_eq (a : triple) (d : positive) (b : triple) (e : positive) : Prop :=
  Qeq (Qmake (c0 a) d) (Qmake (c0 b) e) /\
  Qeq (Qmake (c1 a) d) (Qmake (c1 b) e) /\
  Qeq (Qmake (c2 a) d) (Qmake (c2 b) e).
Definition qstate_eq (a : small) (d : positive) (b : small) (e : positive) : Prop :=
  qtriple_eq (fst a) d (fst b) e /\ qtriple_eq (snd a) d (snd b) e.

Lemma normalized_scalar : forall (a : Z) (d : positive),
  Qeq (Qmake (2*a) (Pos.mul 2 d)) (Qmake a d).
Proof.
  intros a d; unfold Qeq; change ((2*a)*Z.pos d = a*Z.pos (Pos.mul 2 d))%Z.
  rewrite Pos2Z.inj_mul.
  change ((2*a)*Z.pos d = a*(2*Z.pos d))%Z; ring.
Qed.
Lemma normalized_scale2 : forall v d,
  qstate_eq (scale_complex 2 v) (Pos.mul 2 d) v d.
Proof.
  intros [[a b c] [e f g]] d.
  unfold qstate_eq, qtriple_eq.
  cbv beta iota zeta delta [scale_complex scale3 fst snd c0 c1 c2].
  repeat split; apply normalized_scalar.
Qed.
Theorem normalized_even_recovery : forall n v,
  qstate_eq (decode_even_num (walk_iter full_num_step n (encode_even v)))
    (Pos.mul 2 (step_den n)) (walk_iter plus_num_step n v) (step_den n).
Proof.
  intros; rewrite even_num_steps, even_decode_num; apply normalized_scale2.
Qed.
Theorem normalized_odd_recovery : forall n v,
  qstate_eq (decode_odd_num (walk_iter full_num_step n (encode_odd v)))
    (Pos.mul 2 (step_den n)) (walk_iter odd_num_step n v) (step_den n).
Proof.
  intros; rewrite odd_num_steps, odd_decode_num; apply normalized_scale2.
Qed.

Lemma scale_complex_one : forall v, scale_complex 1 v = v.
Proof.
  intros [[a b c] [d e f]].
  cbv beta iota zeta delta [scale_complex scale3 fst snd c0 c1 c2]; coordinate_ring.
Qed.
Lemma scale_complex_assoc : forall k l v,
  scale_complex k (scale_complex l v) = scale_complex (k*l) v.
Proof.
  intros k l [[a b c] [d e f]].
  cbv beta iota zeta delta [scale_complex scale3 fst snd c0 c1 c2]; coordinate_ring.
Qed.
Theorem odd_numerator_stationary : forall n v,
  walk_iter odd_num_step n v = scale_complex (Z.pos (step_den n)) v.
Proof.
  induction n as [|n IH]; intro v.
  - change (v = scale_complex 1 v); symmetry; apply scale_complex_one.
  - change (scale_complex 85 (walk_iter odd_num_step n v) =
            scale_complex (Z.pos (Pos.mul 85 (step_den n))) v).
    rewrite IH, scale_complex_assoc, Pos2Z.inj_mul; reflexivity.
Qed.
Lemma stationary_scalar : forall (a : Z) (d : positive),
  Qeq (Qmake (Z.pos d*a) d) (Qmake a 1).
Proof.
  intros a d; unfold Qeq; change ((Z.pos d*a)*1 = a*Z.pos d)%Z; ring.
Qed.
Theorem odd_sector_stationary : forall n v,
  qstate_eq (walk_iter odd_num_step n v) (step_den n) v 1%positive.
Proof.
  intros n [[a b c] [d e f]]; rewrite odd_numerator_stationary.
  unfold qstate_eq, qtriple_eq.
  cbv beta iota zeta delta [scale_complex scale3 fst snd c0 c1 c2].
  repeat split; apply stationary_scalar.
Qed.

Print Assumptions denominator_transport.
Print Assumptions numerator_transport.
Print Assumptions cayley_intertwiner.
Print Assumptions iterated_walk_equivariance.
Print Assumptions exact_encoded_recovery.
Print Assumptions cayley_even_real.
Print Assumptions cayley_even_imag.
Print Assumptions reduced_even_real_equation.
Print Assumptions reduced_even_imag_equation.
Print Assumptions reduced_even_unitary_real.
Print Assumptions reduced_even_unitary_imag.
Print Assumptions reduced_even_not_identity.
Print Assumptions R_expansion.
Print Assumptions S_expansion.
Print Assumptions RP_expansion.
Print Assumptions SP_expansion.
Print Assumptions full_real_action.
Print Assumptions full_imag_action.
Print Assumptions reduced_real_action.
Print Assumptions reduced_imag_action.
Print Assumptions even_num_intertwiner.
Print Assumptions odd_num_intertwiner.
Print Assumptions even_num_steps.
Print Assumptions odd_num_steps.
Print Assumptions even_decode_num.
Print Assumptions odd_decode_num.
Print Assumptions normalized_scalar.
Print Assumptions normalized_scale2.
Print Assumptions normalized_even_recovery.
Print Assumptions normalized_odd_recovery.
Print Assumptions scale_complex_one.
Print Assumptions scale_complex_assoc.
Print Assumptions odd_numerator_stationary.
Print Assumptions stationary_scalar.
Print Assumptions odd_sector_stationary.
