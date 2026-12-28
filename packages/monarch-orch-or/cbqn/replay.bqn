dp ← •Import "collapse.bqn"
Close ← { (|𝕨-𝕩)≤1e¯8×|𝕨 }
m ← 110000
At ← { 1‿4⥊m‿0‿0‿𝕩 }

! 0=1 dp.PairEnergy m‿0
e1 ← 1 dp.PairEnergy m‿1
e2 ← 1 dp.PairEnergy m‿2
! 9.729004621961574e¯47 Close e1
! 3.1808021772172805e¯46 Close e2
! (e1<e2)∧e1>0

a ← At 0
b ← At 1
! 0=1 dp.BundleEnergy ⟨a,a⟩
! e1 Close 1 dp.BundleEnergy ⟨a,b⟩
! e1 Close 1 dp.BundleEnergy ⟨b,a⟩
! (4×e1) Close 1 dp.BundleEnergy ⟨a∾a,b∾b⟩
! e1 Close 1 dp.BundleEnergy ⟨At 8,At 9⟩

# Center and one full hexagonal ring. Both branches displace every site by 1 nm.
h ← 12.5×√3
ring ← >⟨0‿0,25‿0,12.5‿h,¯12.5‿h,¯25‿0,¯12.5‿(-h),12.5‿(-h)⟩
x‿y ← <˘⍉ring
a7 ← ⍉>⟨7⥊m,x,y,7⥊0⟩
b7 ← ⍉>⟨7⥊m,x,y,7⥊1⟩
r1 ← (1 dp.BundleEnergy ⟨a7,b7⟩)÷e1
r10 ← (10 dp.BundleEnergy ⟨a7,b7⟩)÷10 dp.PairEnergy m‿1
! 7.01979742601124 Close r1
! 19.288791703112587 Close r10
! (r1<r10)∧r10<49
! (0.025 dp.Contrast 2‿3) ≡ 0.025 dp.Contrast 0‿5

•Out "Pair lifetimes (years), at separations 1 nm and 2 nm:"
•Show (dp.hbar÷31557600)÷e1‿e2
•Out "Seven-site / one-site energy at Gaussian widths 1 nm and 10 nm:"
•Show r1‿r10
•Out "PASS Orch-OR fixtures"

# Deterministic parameter sweep. Compare 1, 2 and all 7 lattice sites.
widths ← 0.5‿1‿2‿10
ds ← 0‿0.1‿1‿2
•Out "Pair energy (J): rows sigma 0.5, 1, 2, 10 nm; columns d 0, 0.1, 1, 2 nm."
•Show widths { 𝕨 dp.PairEnergy m‿𝕩 }⌜ ds
•Out "Bundle energy (J), d=1 nm: same sigma rows; columns N=1, 2, 7."
•Show widths { 𝕨 dp.BundleEnergy ⟨𝕩↑a7,𝕩↑b7⟩ }⌜ 1‿2‿7
