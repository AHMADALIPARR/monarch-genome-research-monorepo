# SI output; geometry inputs are nm and masses are daltons.
gravity ← 6.67430e¯11
dalton ← 1.66053906892e¯27
hbar ⇐ 1.054571817e¯34
rootPi ← √3.141592653589793
si ← gravity×dalton×dalton×1e9
steps ← 256
i ← ↕1+steps
u2 ← (i÷steps)⋆2
weights ← 1+((i≠0)∧i≠steps)×1+2×2|i
Mean ← { (+´weights×𝕩)÷3×steps }

Sigma ← {
  "sigma must be in [0.001, 1000000] nm" ! (0.001≤𝕩)∧𝕩≤1e6
  𝕩
}

# exp(-z) subtracted from 1; use its series when subtraction loses digits.
Loss ← {
  𝕩<1e¯4 ? 𝕩×1-𝕩×0.5-𝕩÷6 ;
  1-⋆-𝕩
}

Kernel ← {
  r ← 𝕩
  s ← 𝕨
  { 𝕩≥8 ? ÷r ; (Mean ⋆-(𝕩×𝕩)×u2)÷rootPi×s } r÷2×s
}

# Equal Gaussian branches. Inputs: sigma PairEnergy mass‿distance.
PairEnergy ⇐ {
  m‿r ← 𝕩
  s ← Sigma 𝕨
  "mass or separation outside envelope" ! (∧´0≤𝕩)∧(m≤1e12)∧r≤4e6
  t ← r÷2×s
  factor ← { 𝕩≥8 ? (÷rootPi×s)-÷r ; (Mean Loss¨(𝕩×𝕩)×u2)÷rootPi×s } t
  si×m×m×factor
}

Distance ← { √+´(𝕨-𝕩)⋆2 }

Branch ← {
  "expected nonempty n×4 branch table (n≤127)" ! (2=≠≢𝕩)∧(1≤≠𝕩)∧127≥≠𝕩
  "expected four columns" ! 4=1⊑≢𝕩
  "expected finite numeric entries" ! (∧´1=•Type¨⥊𝕩)∧∧´(|⥊𝕩)≤1e12
  m‿x‿y‿z ← <˘⍉𝕩
  "expected nonnegative masses and bounded coordinates" ! (∧´0≤m)∧∧´(|x∾y∾z)≤1e6
  m‿(⍉>⟨x,y,z⟩)
}

# Each row is [mass, x, y, z]. Branches must use the same ordered masses.
# Separately sum the self/cross contributions, retaining all cross terms.
BundleEnergy ⇐ {
  "expected exactly two branch tables" ! (⟨2⟩)≡≢𝕩
  s ← Sigma 𝕨
  ma‿a ← Branch 0⊑𝕩
  mb‿b ← Branch 1⊑𝕩
  "branch mass lists differ" ! ma≡mb
  Distances ← { (<˘𝕨) Distance⌜ <˘𝕩 }
  aa ← s Kernel¨ a Distances a
  bb ← s Kernel¨ b Distances b
  ab ← s Kernel¨ a Distances b
  ba ← s Kernel¨ b Distances a
  (si÷2)×+´⥊ (ma×⌜ma)×(aa-ab)+(bb-ba)
}

DpRate ⇐ { 𝕩÷hbar }

# Independent exponential rates, an explicit modeling assumption.
Contrast ⇐ { ⋆-𝕨×+´𝕩 }
