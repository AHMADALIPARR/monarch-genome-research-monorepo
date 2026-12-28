# Exact bounded integer kernels. See README.md for the table layouts.
Check ← {
  "expected numeric entries" ! ∧´ 1=•Type¨⥊𝕩
  "input outside exact integer envelope" ! ∧´ (|⥊𝕩)≤𝕨
  "expected integer entries" ! ∧´ (⥊𝕩)=⌊⥊𝕩
  𝕩
}

Cartesian ⇐ {
  "expected scale vector" ! 1=≠≢𝕩
  b ← 255 Check 𝕩
  s ← b×b
  t ← ¯1+0×b
  d ← -s×s×s
  p ← 3×b≠0
  z ← 3-p
  ⍉>⟨t,s,s,s,d,p,0-t,z,1+p⟩
}

# Exact determinant encoding. Without the guard the low word may flip sign.
Signed16 ⇐ {
  "expected scale vector" ! 1=≠≢𝕩
  b ← 5 Check 𝕩
  s ← b×b
  65536|-s×s×s
}

Columns ← {
  "expected rank-two metric table" ! 2=≠≢𝕩
  "unexpected metric column count" ! 𝕨=1⊑≢𝕩
  "expected nonnegative metric scales" ! ∧´ 0≤⥊𝕩
  ⍉𝕩
}

CylCore ← {
  l‿a‿b‿c ← <˘𝕩
  t ← -l×l
  r ← a×a
  z ← b×b
  p ← c×c
  area ← b×c
  ((≠l)‿8)⥊⍉>⟨t,r,z,p,t×r×z×p,a×area,area,c⟩
}

Cylindrical ⇐ { CylCore 4 Columns (32 Check 𝕩) }

ConformalCylindrical ⇐ {
  l‿b‿r ← <˘3 Columns (16 Check 𝕩)
  CylCore >⟨l,b,b,b×r⟩
}
