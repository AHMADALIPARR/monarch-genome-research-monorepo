g ← •Import "geometry.bqn"

# Each line is one rectangular table row emitted as space-separated integers.
Emit ← { •Out ∾(•Fmt¨𝕩)∾¨' ' ⋄ 0 }
Emit˘ g.Cartesian (↕511)-255
Emit g.Signed16 (↕11)-5

# Full small grids plus exact-arithmetic endpoints. L, A_r, B, C.
m ← >⥊↕5‿5‿5‿5
Emit˘ g.Cylindrical m∾>⟨32‿32‿32‿32,32‿32‿32‿0⟩

# L, B, rho. Includes rho=0 and the largest supported triple.
n ← >⥊↕9‿9‿9
Emit˘ g.ConformalCylindrical n∾>⟨16‿16‿16,16‿16‿0⟩

! 0‿9 ≡ ≢g.Cartesian ⟨⟩
! 0‿8 ≡ ≢g.Cylindrical 0‿4⥊0
! 0‿8 ≡ ≢g.ConformalCylindrical 0‿3⥊0
