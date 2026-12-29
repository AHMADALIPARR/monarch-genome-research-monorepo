# Finite factor weights: Ramanujan 1918, section 3

Source: [R1918, PDF page 5, printed page 233](https://ramanujan.sirinudi.org/Volumes/published/ram21.pdf#page=5), equations (3.3) and (3.4). For divisor pairs uv=n, write D(n)=sum F(u,v). The factor weights F(u,v) log(u) and F(u,v) log(v) sum to F(u,v) log(n). The symmetric reduction requires F(u,v)=F(v,u) and the divisor-pair multiset to be closed under swapping.

This module models the finite algebra in integers with an explicit additive
weight L; it does not define the analytic natural logarithm. For example,
L can be a prime valuation on positive integers. No claim is made that the
integer weight is numerically equal to ln.

For n=9 and divisor-supported weights a,b,c at d=1,3,9 respectively,
clearing the denominator yields

    9(a+b+c) = c1(9)(9a+3b+c) + c3(9)(3b+c) + c9(9)c

with c1(9)=1, c3(9)=2, c9(9)=6. This is a restricted finite version of the
coefficient regrouping in (3.3). General cutoffs, off-divisor terms,
real logarithms, and (5.3)/(5.7) are not formalized here.

The asymmetric negative control F(u,v)=u, L=v3 on the three factor pairs
gives left weight 21, right weight 5. Their sum is 26, but neither is
half of 26. Do not infer (3.4) without its hypotheses.

## Verification boundary

Run from the repository root:

    sh packages/monarch-symbolic-geometry/proofs/check-log-weights.sh

The script uses native coqc, stages files in a temporary directory and
requires every printed assumption report to be closed. It is deliberately
separate from the existing checked gate until this candidate is compiled
on the pinned Coq 8.20.1 runtime.

Independent integer arithmetic checks in the authoring environment:
13122 identities over F(1,9), F(3,3), F(9,1), L(3) in [-4,4];
729 symmetric fixtures; 5184 asymmetric fixtures with unequal weights.
These are arithmetic checks, not Coq compilation or proof credit.

The six printed theorem candidates remain pending native compilation.
