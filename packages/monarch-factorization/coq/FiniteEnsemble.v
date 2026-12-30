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
From Coq Require Import List QArith Qring Psatz.
Require Import TensorTrace AlphaEnsemble BellMixture CoherenceFamily ReplicaSwap SharedAlpha.
Open Scope Q_scope.
Lemma qsum_zero : forall A (xs : list A), qsum xs (fun _ => 0) == 0.
Proof. intros A xs; induction xs; simpl; [reflexivity|rewrite IHxs; ring]. Qed.
Lemma qsum_exchange : forall A B (xs : list A) (ys : list B) (f : A -> B -> Q),
  qsum xs (fun i => qsum ys (f i)) == qsum ys (fun j => qsum xs (fun i => f i j)).
Proof.
  intros A B xs; induction xs as [|x xs IH]; intros ys f; simpl.
  - symmetry; apply qsum_zero.
  - rewrite IH, qsum_add; reflexivity.
Qed.
Lemma qsum_exchange4 : forall A B (xs : list A) (ys : list B) (f : A -> A -> B -> B -> Q),
  qsum xs (fun i => qsum xs (fun j => qsum ys (fun k => qsum ys (fun l => f i j k l)))) ==
  qsum ys (fun k => qsum ys (fun l => qsum xs (fun i => qsum xs (fun j => f i j k l)))).
Proof.
  intros.
  setoid_transitivity (qsum xs (fun i => qsum ys (fun k => qsum xs (fun j => qsum ys (fun l => f i j k l))))).
  - apply qsum_ext; intro; apply qsum_exchange.
  - rewrite qsum_exchange. apply qsum_ext; intro k.
    setoid_transitivity (qsum xs (fun i => qsum ys (fun l => qsum xs (fun j => f i j k l)))).
    + apply qsum_ext; intro; apply qsum_exchange.
    + apply qsum_exchange.
Qed.

Definition mean {A : Type} (xs : list A) p f := expectation xs p f.
Definition second {A : Type} (xs : list A) p f := expectation xs p (fun i => f i*f i).
Definition pair_variance {A : Type} (xs : list A) p f :=
  qsum xs (fun i => qsum xs (fun j => p i*p j*(f i-f j)*(f i-f j))).
Lemma pair_inner : forall A (xs : list A) p f i, qsum xs p == 1 ->
  qsum xs (fun j => p i*p j*(f i-f j)*(f i-f j)) ==
  p i*(f i*f i-2*f i*mean xs p f+second xs p f).
Proof.
  intros A xs p f i H; unfold mean,second,expectation.
  setoid_transitivity (p i*qsum xs (fun j => (f i*f i)*p j - (2*f i)*(p j*f j) + p j*(f j*f j))).
  - rewrite <- qsum_scale; apply qsum_ext; intro; ring.
  - rewrite qsum_add,qsum_sub,!qsum_scale,H; ring.
Qed.
Theorem finite_scalar_variance : forall A (xs : list A) p f, qsum xs p == 1 ->
  second xs p f-mean xs p f*mean xs p f == (1#2)*pair_variance xs p f.
Proof.
  intros A xs p f H; unfold pair_variance.
  setoid_replace (qsum xs (fun i => qsum xs (fun j => p i*p j*(f i-f j)*(f i-f j))))
    with (qsum xs (fun i => p i*(f i*f i-2*f i*mean xs p f+second xs p f))).
  2:{ apply qsum_ext; intro; apply pair_inner; exact H. }
  unfold mean,second,expectation.
  set (mu:=qsum xs (fun i => p i*f i)).
  set (s:=qsum xs (fun i => p i*(f i*f i))).
  setoid_replace (qsum xs (fun i => p i*(f i*f i-2*f i*mu+s)))
    with (qsum xs (fun i => p i*(f i*f i)-(2*mu)*(p i*f i)+s*p i)).
  2:{ apply qsum_ext; intro; ring. }
  rewrite qsum_add,qsum_sub,!qsum_scale,H; fold mu s; ring.
Qed.

Definition average_matrix {A I : Type} (xs : list A) p (rho : A -> mat I) : mat I :=
  fun i j => mean xs p (fun a => rho a i j).
Definition shared_ensemble {A I : Type} (xs : list A) (ix : list I) p (rho : A -> mat I) :=
  expectation xs p (fun a => replica_swap ix (rho a) (rho a)).
Definition independent_ensemble {A I : Type} (xs : list A) (ix : list I) p (rho : A -> mat I) :=
  replica_swap ix (average_matrix xs p rho) (average_matrix xs p rho).
Lemma shared_entrywise : forall A I (xs : list A) (ix : list I) p (rho : A -> mat I),
  (forall a, symmetric (rho a)) ->
  shared_ensemble xs ix p rho ==
  qsum ix (fun i => qsum ix (fun j => second xs p (fun a => rho a i j))).
Proof.
  intros A I xs ix p rho H.
  unfold shared_ensemble,second,expectation,replica_swap,tensor_trace,swap_right,tensor; simpl.
  setoid_transitivity (qsum xs (fun a => qsum ix (fun i => qsum ix (fun j => p a*(rho a i j*rho a i j))))).
  - apply qsum_ext; intro a; rewrite <- qsum_scale; apply qsum_ext; intro i.
    rewrite <- qsum_scale; apply qsum_ext; intro j; rewrite (H a j i); reflexivity.
  - rewrite qsum_exchange; apply qsum_ext; intro; apply qsum_exchange.
Qed.
Lemma independent_entrywise : forall A I (xs : list A) (ix : list I) p (rho : A -> mat I),
  (forall a, symmetric (rho a)) ->
  independent_ensemble xs ix p rho ==
  qsum ix (fun i => qsum ix (fun j => mean xs p (fun a => rho a i j)*mean xs p (fun a => rho a i j))).
Proof.
  intros A I xs ix p rho H.
  unfold independent_ensemble,replica_swap,tensor_trace,swap_right,tensor,average_matrix,mean,expectation; simpl.
  apply qsum_ext; intro i; apply qsum_ext; intro j.
  setoid_replace (qsum xs (fun a => p a*rho a j i)) with (qsum xs (fun a => p a*rho a i j)).
  - reflexivity.
  - apply qsum_ext; intro a; now rewrite (H a j i).
Qed.
Theorem finite_ensemble_replica_variance : forall A I (xs : list A) (ix : list I) p (rho : A -> mat I),
  qsum xs p == 1 -> (forall a, symmetric (rho a)) ->
  shared_ensemble xs ix p rho - independent_ensemble xs ix p rho ==
  (1#2)*qsum xs (fun a => qsum xs (fun b => p a*p b*hs_distance2 ix (rho a) (rho b))).
Proof.
  intros A I xs ix p rho Hp Hs.
  rewrite shared_entrywise, independent_entrywise by exact Hs.
  rewrite <- qsum_sub.
  setoid_transitivity (qsum ix (fun i => qsum ix (fun j => (1#2)*pair_variance xs p (fun a => rho a i j)))).
  - apply qsum_ext; intro i. rewrite <- qsum_sub. apply qsum_ext; intro j. apply finite_scalar_variance; exact Hp.
  - setoid_transitivity ((1#2)*qsum ix (fun i => qsum ix (fun j => pair_variance xs p (fun a => rho a i j)))).
    + setoid_transitivity (qsum ix (fun i => (1#2)*qsum ix (fun j => pair_variance xs p (fun a => rho a i j)))).
      * apply qsum_ext; intro; apply qsum_scale.
      * apply qsum_scale.
    + unfold pair_variance; rewrite qsum_exchange4. unfold hs_distance2.
      apply Qmult_comp; [reflexivity|].
      apply qsum_ext; intro a; apply qsum_ext; intro b.
      rewrite <- qsum_scale; apply qsum_ext; intro i.
      rewrite <- qsum_scale; apply qsum_ext; intro j; ring.
Qed.
Theorem finite_shared_ge_independent : forall A I (xs : list A) (ix : list I) p (rho : A -> mat I),
  qsum xs p == 1 -> (forall a, symmetric (rho a)) -> (forall a, 0<=p a) ->
  0 <= shared_ensemble xs ix p rho - independent_ensemble xs ix p rho.
Proof.
  intros A I xs ix p rho H Hs Hpos.
  rewrite finite_ensemble_replica_variance by assumption.
  apply Qmult_le_0_compat; [lra|].
  apply qsum_nonnegative; intro a; apply qsum_nonnegative; intro b.
  apply Qmult_le_0_compat; [apply Qmult_le_0_compat; apply Hpos|apply hs_distance_nonnegative].
Qed.
Lemma nonnegative_sum_zero_member : forall A (xs : list A) f,
  (forall i, 0<=f i) -> qsum xs f == 0 -> forall i, In i xs -> f i == 0.
Proof.
  intros A xs; induction xs as [|x xs IH]; intros f Hpos Hsum i Hin; [contradiction|].
  simpl in Hsum,Hin. pose proof (qsum_nonnegative A xs f Hpos) as Hrest.
  pose proof (Hpos x) as Hx.
  assert (Hx0 : f x==0) by lra. assert (Hr0 : qsum xs f==0) by lra.
  destruct Hin as [<-|Hin]; [exact Hx0|eapply IH; eauto].
Qed.
Theorem finite_zero_gap_support_equal : forall A I (xs : list A) (ix : list I) p (rho : A -> mat I),
  qsum xs p == 1 -> (forall a, symmetric (rho a)) -> (forall a, 0<=p a) ->
  shared_ensemble xs ix p rho - independent_ensemble xs ix p rho == 0 ->
  forall a b i j, In a xs -> In b xs -> 0<p a -> 0<p b -> In i ix -> In j ix -> rho a i j == rho b i j.
Proof.
  intros A I xs ix p rho Hp Hs Hpos Hz a b i j Ha Hb Hpa Hpb Hi Hj.
  pose proof (finite_ensemble_replica_variance A I xs ix p rho Hp Hs) as E.
  rewrite Hz in E.
  assert (Hsum : qsum xs (fun a => qsum xs (fun b => p a*p b*hs_distance2 ix (rho a) (rho b))) == 0) by lra.
  assert (Hnn : forall s t, 0<=p s*p t*hs_distance2 ix (rho s) (rho t)).
  { intros; apply Qmult_le_0_compat; [apply Qmult_le_0_compat; apply Hpos|apply hs_distance_nonnegative]. }
  assert (Hrow : forall s, 0<=qsum xs (fun t => p s*p t*hs_distance2 ix (rho s) (rho t))).
  { intro; apply qsum_nonnegative; intro; apply Hnn. }
  pose proof (nonnegative_sum_zero_member A xs _ Hrow Hsum a Ha) as Hrow0.
  pose proof (nonnegative_sum_zero_member A xs _ (Hnn a) Hrow0 b Hb) as Hentry0.
  apply Qmult_integral in Hentry0. destruct Hentry0 as [Hbad|Hdist].
  - assert (Hmul : 0<p a*p b) by now apply Qmult_lt_0_compat. lra.
  - unfold hs_distance2 in Hdist.
    assert (Hrows : forall x, 0<=qsum ix (fun y => (rho a x y-rho b x y)*(rho a x y-rho b x y))).
    { intro; apply qsum_nonnegative; intro; apply square_nonneg_q. }
    pose proof (nonnegative_sum_zero_member I ix _ Hrows Hdist i Hi) as Hr.
    pose proof (nonnegative_sum_zero_member I ix _ (fun y => square_nonneg_q (rho a i y-rho b i y)) Hr j Hj) as Hsq.
    apply Qmult_integral in Hsq; destruct Hsq; lra.
Qed.

Lemma sum_zero_on_members : forall A (xs : list A) f,
  (forall i, In i xs -> f i==0) -> qsum xs f==0.
Proof.
  intros A xs; induction xs as [|x xs IH]; intros f H; simpl; [reflexivity|].
  rewrite (H x) by (left; reflexivity). rewrite IH; [ring|intros; apply H; right; assumption].
Qed.
Theorem finite_zero_gap_iff_support_equal : forall A I (xs : list A) (ix : list I) p (rho : A -> mat I),
  qsum xs p == 1 -> (forall a, symmetric (rho a)) -> (forall a, 0<=p a) ->
  (shared_ensemble xs ix p rho - independent_ensemble xs ix p rho == 0 <->
  forall a b i j, In a xs -> In b xs -> 0<p a -> 0<p b -> In i ix -> In j ix -> rho a i j == rho b i j).
Proof.
  intros A I xs ix p rho Hp Hs Hpos; split.
  - now apply finite_zero_gap_support_equal.
  - intros H. rewrite finite_ensemble_replica_variance by assumption.
    assert (G : qsum xs (fun a => qsum xs (fun b => p a*p b*hs_distance2 ix (rho a) (rho b))) == 0).
    { apply sum_zero_on_members; intros a Ha; apply sum_zero_on_members; intros b Hb.
      destruct (Qlt_le_dec 0 (p a)) as [Pa|Pa].
      - destruct (Qlt_le_dec 0 (p b)) as [Pb|Pb].
        + assert (D : hs_distance2 ix (rho a) (rho b)==0).
          { unfold hs_distance2; apply sum_zero_on_members; intros i Hi; apply sum_zero_on_members; intros j Hj.
            rewrite (H a b i j Ha Hb Pa Pb Hi Hj); ring. }
          rewrite D; ring.
        + assert (B0 : p b==0) by (pose proof (Hpos b); lra). rewrite B0; ring.
      - assert (A0 : p a==0) by (pose proof (Hpos a); lra). rewrite A0; ring. }
    rewrite G; ring.
Qed.

Print Assumptions qsum_exchange.
Print Assumptions qsum_exchange4.
Print Assumptions pair_inner.
Print Assumptions finite_scalar_variance.
Print Assumptions shared_entrywise.
Print Assumptions independent_entrywise.
Print Assumptions finite_ensemble_replica_variance.
Print Assumptions finite_shared_ge_independent.
Print Assumptions nonnegative_sum_zero_member.
Print Assumptions finite_zero_gap_support_equal.
Print Assumptions finite_zero_gap_iff_support_equal.
