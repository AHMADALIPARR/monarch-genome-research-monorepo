# =======================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
#
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
#
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
#
# Ignorantia juris non excusat.
# Fixtures use integer time/rate units and doubled physical temperatures.
Gap ← {h‿tau‿r ← 𝕩 ⋄ h+2×tau×r}
Bounds ← {r1‿r2‿e1‿e2 ← 𝕩 ⋄ (e1+e2)‿((r2×e1)+r1×e2)}
Pair ← {tc2‿lag2 ← 𝕩 ⋄ (tc2+lag2)‿(tc2-lag2)}
Asym ← {w‿c‿rw‿rc ← 𝕩 ⋄ (w-c)‿((rc×w)+rw×c)‿(rw+rc)}
Recover ← {
  d1‿d2‿r1‿r2 ← 𝕩
  ds ← r2-r1
  (d2-d1)‿(2×ds)‿((r2×d1)-r1×d2)‿ds
}
a ← Pair 549‿25
b ← Pair 549‿((2×25)÷2)
c ← Pair 549‿((2×50)÷4)
d ← Asym 289‿269‿3‿1
p ← Gap 3‿5‿2
q ← Gap 3‿5‿6
e ← Recover p‿q‿2‿6
f ← Recover p‿p‿2‿2
g ← Bounds 2‿6‿3‿4
h ← (Gap 3‿5‿2)‿(Gap (3-2×2×2)‿(5+2)‿2)
! a ≡ 574‿524
! a≡b
! a≡c
! d ≡ 20‿1096‿4
! e ≡ 40‿8‿12‿4
! f ≡ 0‿0‿0‿0
! g ≡ 7‿26
! h ≡ 23‿23
# Scalar output avoids array display format dependence.
•Show¨ a∾b∾c∾d∾e∾f∾g∾h
# Exhaust rho=1..9 in both orders, h=0..3, tau=0..8, and four noise corners.
Dec ← {𝕩<0 ? "-"∾•Fmt(-𝕩) ; •Fmt 𝕩}
Grid ← {
  i ← 𝕩
  h0 ← ⌊i÷2916
  tau ← 9|⌊i÷324
  r1 ← 1+9|⌊i÷36
  r2 ← 1+9|⌊i÷4
  e1 ← 3×¯1+2×2|⌊i÷2
  e2 ← 4×¯1+2×2|i
  p0 ← Gap h0‿tau‿r1
  q0 ← Gap h0‿tau‿r2
  rec ← Recover p0‿q0‿r1‿r2
  nTau‿dTau‿nH‿dH ← rec
  ! nTau = tau×dTau
  ! nH = h0×dH
  ! (r1=r2) = dTau=0
  tErr ← ((q0+e2)-(p0+e1))-nTau
  hErr ← ((r2×p0+e1)-(r1×q0+e2))-nH
  ! (|tErr)≤7
  ! (|hErr)≤(3×r2)+4×r1
  •Out¨ Dec¨ rec∾tErr‿hErr
  (1+i)×+´(1‿3‿5‿7×|rec)∾11‿13×|tErr‿hErr
}
•Show 11664
•Show +´Grid¨↕11664
