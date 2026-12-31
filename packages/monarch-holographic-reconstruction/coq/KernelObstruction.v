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
From Coq Require Import ZArith.
Open Scope Z_scope.

Section Descent.
  Context {X Y : Type}.
  Variables (V : X -> Y) (L : X -> X).
  Variables (zeroX : X) (zeroY : Y).
  Variables (subX : X -> X -> X) (subY : Y -> Y -> Y).
  Hypothesis subX_zero : forall x y, subX x y = zeroX <-> x = y.
  Hypothesis subY_zero : forall x y, subY x y = zeroY <-> x = y.
  Hypothesis V_zero : V zeroX = zeroY.
  Hypothesis L_zero : L zeroX = zeroX.
  Hypothesis V_sub : forall x y, V (subX x y) = subY (V x) (V y).
  Hypothesis L_sub : forall x y, L (subX x y) = subX (L x) (L y).

  Definition kernel_invariant := forall x, V x = zeroY -> V (L x) = zeroY.
  Definition fiber_compatible := forall x y, V x = V y -> V (L x) = V (L y).
  Definition descends := exists D : Y -> Y, forall x, D (V x) = V (L x).

  Theorem kernel_invariance_iff_fiber : kernel_invariant <-> fiber_compatible.
  Proof.
    split.
    - intros H x y E. apply subY_zero.
      rewrite <- V_sub, <- L_sub. apply H.
      rewrite V_sub. now apply subY_zero.
    - intros H x E. assert (F : V x = V zeroX) by (rewrite V_zero; exact E).
      specialize (H x zeroX F). now rewrite L_zero,V_zero in H.
  Qed.

  Theorem descent_preserves_image_difference : forall D : Y -> Y,
    (forall x, D (V x) = V (L x)) -> forall x y,
    D (subY (V x) (V y)) = subY (D (V x)) (D (V y)).
  Proof. intros D HD x y. rewrite <- V_sub, HD, L_sub, V_sub, !HD. reflexivity. Qed.

  Theorem descent_preserves_zero : forall D : Y -> Y,
    (forall x, D (V x) = V (L x)) -> D zeroY = zeroY.
  Proof. intros D HD. rewrite <- V_zero at 1. now rewrite HD,L_zero,V_zero. Qed.

  Section Scalars.
    Context {S : Type}.
    Variables (scaleX : S -> X -> X) (scaleY : S -> Y -> Y).
    Hypothesis V_scale : forall a x, V (scaleX a x) = scaleY a (V x).
    Hypothesis L_scale : forall a x, L (scaleX a x) = scaleX a (L x).
    Theorem descent_preserves_image_scaling : forall D : Y -> Y,
      (forall x, D (V x) = V (L x)) -> forall a x,
      D (scaleY a (V x)) = scaleY a (D (V x)).
    Proof. intros D HD a x. rewrite <- V_scale, HD, L_scale, V_scale, HD. reflexivity. Qed.
  End Scalars.

  Theorem descent_requires_kernel_invariance : descends -> kernel_invariant.
  Proof.
    intros [D HD]. apply kernel_invariance_iff_fiber.
    intros x y E. now rewrite <- !HD, E.
  Qed.

  (* An explicit representative of each inhabited fiber avoids a choice
     axiom. Outside the image, D is an arbitrary extension. If the supplied
     representative is linear then D=V L representative is linear as well. *)
  Variable representative : Y -> X.
  Hypothesis representative_image : forall x, V (representative (V x)) = V x.

  Theorem kernel_invariance_iff_descent : kernel_invariant <-> descends.
  Proof.
    split.
    - intros H. apply kernel_invariance_iff_fiber in H.
      exists (fun y => V (L (representative y))). intro x.
      apply H, representative_image.
    - apply descent_requires_kernel_invariance.
  Qed.
End Descent.

Definition projection (x : Z*Z) := fst x.
Definition pauliZ (x : Z*Z) := (fst x,-snd x).
Definition pauliX (x : Z*Z) := (snd x,fst x).

Theorem identity_descends : exists D : Z -> Z, forall x, D (projection x) = projection x.
Proof. exists (fun z => z); reflexivity. Qed.
Theorem z_descends : exists D : Z -> Z, forall x, D (projection x) = projection (pauliZ x).
Proof. exists (fun z => z); reflexivity. Qed.
Theorem x_kernel_obstruction : projection (0,1) = 0 /\ projection (pauliX (0,1)) <> 0.
Proof. split; discriminate || reflexivity. Qed.
Theorem x_does_not_descend : ~ exists D : Z -> Z, forall x, D (projection x) = projection (pauliX x).
Proof.
  intros [D HD]. specialize (HD (0,0)) as H0.
  specialize (HD (0,1)) as H1. cbn in H0,H1. congruence.
Qed.
Theorem nonisometric_no_decoder : ~ exists D : Z -> Z*Z, forall x, D (projection x) = x.
Proof.
  intros [D HD]. specialize (HD (0,0)) as H0.
  specialize (HD (0,1)) as H1. cbn in H0,H1. congruence.
Qed.

Print Assumptions kernel_invariance_iff_fiber.
Print Assumptions descent_requires_kernel_invariance.
Print Assumptions descent_preserves_image_difference.
Print Assumptions descent_preserves_zero.
Print Assumptions descent_preserves_image_scaling.
Print Assumptions kernel_invariance_iff_descent.
Print Assumptions identity_descends.
Print Assumptions z_descends.
Print Assumptions x_kernel_obstruction.
Print Assumptions x_does_not_descend.
Print Assumptions nonisometric_no_decoder.
