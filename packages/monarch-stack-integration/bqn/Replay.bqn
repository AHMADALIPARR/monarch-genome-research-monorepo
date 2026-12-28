# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Sovereign Leviathan node; see repository LICENSES covenant.
# Finite integer fixtures only. Agda remains the proof authority.
# packages/monarch-binary-invariant-demo/BinaryInvariant.agda
# binary XOR cancellation
bitsA ← 1‿0‿1‿0
bitsB ← 0‿1‿1‿0
! (((bitsA≠bitsB)≠bitsB)≡bitsA)
•Out "PASS BinaryInvariant"

# packages/monarch-binary-invariant-demo/correspondence/InstructionCorrespondence.agda
# finite XOR intermediate register-bit witness, not ELF or flags
eax ← 1‿1‿1‿0‿0‿0‿0‿0
esi ← 0‿0‿1‿1‿1‿1‿0‿0
mid ← eax≠esi
! (mid≡1‿1‿0‿1‿1‿1‿0‿0)
! ((mid≠esi)≡eax)
! (¬ (mid≡eax))
•Out "PASS InstructionCorrespondence"

# packages/monarch-comparative-geometry/agda/MatrixProperties.agda
# diagonal spatial-scale determinant fixture
DetScale ← { -(×´ 6⥊𝕩) }
! ((DetScale 2)=¯64)
! ((DetScale 0)=0)
•Out "PASS MatrixProperties"

# packages/monarch-comparative-geometry/agda/SignedEncoding.agda
# signed 16-bit overflow witness
exact ← DetScale 6
word ← 65536|exact
! (exact=¯46656)
! (word=18880)
! (word<32768)
•Out "PASS SignedEncoding"

# packages/monarch-cylindrical-geometry/agda/CylindricalGeometry.agda
# fixed-coordinate area and volume multipliers
scale ← 4
! ((scale×scale)=16)
! ((scale×scale×scale)=64)
•Out "PASS CylindricalGeometry"

# packages/monarch-dird/agda/Invariants.agda
# dimension exponents; not empirical evidence
pressure ← 1‿¯1‿¯2
volume ← 0‿3‿0
! ((pressure+volume)≡1‿2‿¯2)
•Out "PASS Invariants"

# packages/monarch-dird/agda/Inventory.agda
# DIRD page inventory
pages ← 30‿20‿37‿32‿27‿56‿29‿35‿72‿27‿37‿36‿33‿16‿17‿32‿19‿42‿44‿45‿57‿38‿31‿57‿55‿38‿77‿57‿43‿50‿46‿34‿32‿31‿54‿51‿36
! (37=≠pages)
! (1473=+´pages)
•Out "PASS Inventory"

# packages/monarch-gqc-field-theory/agda/CouplingReduction.agda
# doubled structural coupling map under a finite parameter shift
Couple ← { a‿b‿c ← 𝕩 ⋄ (a+b)‿((2×c)-a) }
! ((Couple 3‿4‿5)≡Couple 5‿2‿6)
•Out "PASS CouplingReduction"

# packages/monarch-gqc-field-theory/agda/VariationalIdentifiability.agda
# flat-background Hessian improvement
flatMetric ← ¯1‿1‿1‿1
flatHessian ← 0‿2‿0‿0
boxPhi ← +´flatMetric×flatHessian
! (((boxPhi×flatMetric)-flatHessian)≡¯2‿0‿2‿2)
•Out "PASS VariationalIdentifiability"

# packages/monarch-hexagonal-bundle/agda/GraphLaplacian.agda
# hexagonal lattice adjacency, flux and energy at three finite shell radii
Adj ← {q‿r←𝕨-𝕩 ⋄ 1=⌈´|q‿r‿(q+r)}
AdjRows ← {ps←𝕩 ⋄ {p←𝕩 ⋄ {p Adj 𝕩}¨ps}¨ps}
Lap ← {a←𝕨 ⋄ x←𝕩 ⋄ {i←𝕩 ⋄ +´((i⊑x)-x)×(i⊑a)}¨↕≠x}
CheckLattice ← {ps‿es←𝕩 ⋄ a←AdjRows ps ⋄ x←↕≠ps ⋄ lx←a Lap x ⋄ ! ((+´+´¨a)=2×≠es) ⋄ ! (∧´{i‿j←𝕩 ⋄ j⊑i⊑a}¨es) ⋄ ! (0=+´lx) ⋄ en←+´{i‿j←𝕩 ⋄ d←(i⊑x)-(j⊑x) ⋄ d×d}¨es ⋄ ! (en=+´x×lx) ⋄ ! ((a Lap (1+0×x))≡0×x) ⋄ 1}
pts1 ← ⟨¯1‿0,¯1‿1,0‿¯1,0‿0,0‿1,1‿¯1,1‿0⟩
edges1 ← ⟨0‿1,0‿2,0‿3,1‿3,1‿4,2‿3,2‿5,3‿4,3‿5,3‿6,4‿6,5‿6⟩
! (CheckLattice pts1‿edges1)
pts2 ← ⟨¯2‿0,¯2‿1,¯2‿2,¯1‿¯1,¯1‿0,¯1‿1,¯1‿2,0‿¯2,0‿¯1,0‿0,0‿1,0‿2,1‿¯2,1‿¯1,1‿0,1‿1,2‿¯2,2‿¯1,2‿0⟩
edges2 ← ⟨0‿1,0‿3,0‿4,1‿2,1‿4,1‿5,2‿5,2‿6,3‿4,3‿7,3‿8,4‿5,4‿8,4‿9,5‿6,5‿9,5‿10,6‿10,6‿11,7‿8,7‿12,8‿9,8‿12,8‿13,9‿10,9‿13,9‿14,10‿11,10‿14,10‿15,11‿15,12‿13,12‿16,13‿14,13‿16,13‿17,14‿15,14‿17,14‿18,15‿18,16‿17,17‿18⟩
! (CheckLattice pts2‿edges2)
pts3 ← ⟨¯3‿0,¯3‿1,¯3‿2,¯3‿3,¯2‿¯1,¯2‿0,¯2‿1,¯2‿2,¯2‿3,¯1‿¯2,¯1‿¯1,¯1‿0,¯1‿1,¯1‿2,¯1‿3,0‿¯3,0‿¯2,0‿¯1,0‿0,0‿1,0‿2,0‿3,1‿¯3,1‿¯2,1‿¯1,1‿0,1‿1,1‿2,2‿¯3,2‿¯2,2‿¯1,2‿0,2‿1,3‿¯3,3‿¯2,3‿¯1,3‿0⟩
edges3 ← ⟨0‿1,0‿4,0‿5,1‿2,1‿5,1‿6,2‿3,2‿6,2‿7,3‿7,3‿8,4‿5,4‿9,4‿10,5‿6,5‿10,5‿11,6‿7,6‿11,6‿12,7‿8,7‿12,7‿13,8‿13,8‿14,9‿10,9‿15,9‿16,10‿11,10‿16,10‿17,11‿12,11‿17,11‿18,12‿13,12‿18,12‿19,13‿14,13‿19,13‿20,14‿20,14‿21,15‿16,15‿22,16‿17,16‿22,16‿23,17‿18,17‿23,17‿24,18‿19,18‿24,18‿25,19‿20,19‿25,19‿26,20‿21,20‿26,20‿27,21‿27,22‿23,22‿28,23‿24,23‿28,23‿29,24‿25,24‿29,24‿30,25‿26,25‿30,25‿31,26‿27,26‿31,26‿32,27‿32,28‿29,28‿33,29‿30,29‿33,29‿34,30‿31,30‿34,30‿35,31‿32,31‿35,31‿36,32‿36,33‿34,34‿35,35‿36⟩
! (CheckLattice pts3‿edges3)

•Out "PASS GraphLaplacian"

# packages/monarch-nonlinear-solitons/agda/VacuumIdentifiability.agda
# endpoint derivatives and polynomial scaling witness
Dphi ← {p‿b←𝕩 ⋄ gap←(b-1)-(p×p) ⋄ ((p×((p×p)-1))-(2×p×gap))+(p×(b-1)×(b-1))}
DB ← {p‿b←𝕩 ⋄ ((b-1)-(p×p))+(b-1)×p×p}
! ((Dphi 0‿1)=0)
! ((DB 0‿1)=0)
! ((Dphi 1‿2)=1)
! ((DB 1‿2)=1)
hdiag ← (-(1×1×1))‿1
! ((×´hdiag)<0)
Escale ← {3+7×𝕩×𝕩}
! (((Escale 2)-(Escale 0))=28)
! ((((Escale 2)-(Escale 0))÷2)=14)
•Out "PASS VacuumIdentifiability"

# packages/monarch-nonlinear-solitons/agda/ValleyConstraintObstruction.agda
# positive-control zero set and nonzero valley constraint at finite parameters
Pot4 ← {p‿b←𝕩 ⋄ gap←(b-1)-(p×p) ⋄ (p×p×((p×p)-1)×((p×p)-1))+2×gap×gap}
! ((Pot4 0‿1)=0)
! ((Pot4 1‿2)=0)
! ((Pot4 ¯1‿2)=0)
! ((Pot4 1‿1)>0)
# At Phi=1/2, alpha=K_B=1 and gamma=0, the cleared valley constraint is nonzero.
! (((1×1)+(2×0×1))≠0)
•Out "PASS ValleyConstraintObstruction"

# packages/monarch-quantum-invariants/agda/ChannelWitness.agda
# integer numerator dephasing and conditional branch distinction
plus ← 1‿1‿1‿1
minus ← 1‿¯1‿¯1‿1
proj0 ← 2‿0‿0‿0
proj1 ← 0‿0‿0‿2
! ((plus+minus)≡proj0+proj1)
! (¬ (plus≡proj0))
•Out "PASS ChannelWitness"

# packages/monarch-quantum-invariants/agda/ConditionalRecovery.agda
# reversible sign conjugation and projective record collision
ZConj ← {𝕩×1‿¯1‿¯1‿1}
Diag ← { (0⊑𝕩)‿(3⊑𝕩) }
! ((ZConj ZConj plus)≡plus)
! ((Diag plus)≡Diag minus)
! (¬ (plus≡minus))
•Out "PASS ConditionalRecovery"

# packages/monarch-quantum-invariants/agda/PhotonResonance.agda
# frequency populations and phase-sensitive numerator
! ((Diag plus)≡Diag minus)
! (((1⊑plus)+(2⊑plus))=2)
! (((1⊑minus)+(2⊑minus))=¯2)
•Out "PASS PhotonResonance"

# packages/monarch-quantum-invariants/agda/SpectralReconstruction.agda
# missing Y coordinate finite witness
pauliA ← 0‿1‿0
pauliB ← 0‿¯1‿0
XZ ← { (0⊑𝕩)‿(2⊑𝕩) }
! ((XZ pauliA)≡XZ pauliB)
! (¬ (pauliA≡pauliB))
•Out "PASS SpectralReconstruction"

# packages/monarch-quantum-invariants/agda/Teleportation.agda
# Pauli conjugation sum on exact density numerator
XConj ← {⌽𝕩}
Erase ← {𝕩+(ZConj 𝕩)+(XConj 𝕩)+ZConj XConj 𝕩}
! ((Erase plus)≡4‿0‿0‿4)
! ((Erase plus)≡Erase minus)
•Out "PASS Teleportation"

# packages/monarch-topological-vortex/agda/CalibrationIndependentReconstruction.agda
# finite calibration collision and division-free direct reconstruction
Measure ← { e←𝕨 ⋄ x‿y‿z←𝕩 ⋄ x‿((6×x)+y+z+e×(y-z))‿(y-z) }
Direct ← {x‿y‿z←𝕩 ⋄ x‿(y+z)‿(y-z)}
Direct2 ← {x‿s‿d←𝕩 ⋄ (2×x)‿(s+d)‿(s-d)}
! ((0 Measure 0‿1‿¯1)≡1 Measure 0‿0‿¯2)
! ((Direct2 Direct 3‿4‿5)≡6‿8‿10)
•Out "PASS CalibrationIndependentReconstruction"

# packages/monarch-topological-vortex/agda/ConformalElimination.agda
# frozen and relaxed quadratic directions
Quad ← {u‿v←𝕩 ⋄ (u×u)+(4×u×v)+2×v×v}
! ((Quad 1‿0)=1)
! ((Quad 1‿¯1)=¯1)
•Out "PASS ConformalElimination"

# packages/monarch-topological-vortex/agda/DynamicResonanceRecord.agda
# exact cleared polynomial signs
Pencil ← {m←𝕨 ⋄ n‿d←𝕩 ⋄ ((d-n)×((2×d)-m×n))-4×d×d}
! ((1 Pencil ¯1‿1)=2)
! ((1 Pencil ¯1‿2)=¯1)
! ((2 Pencil ¯1‿2)=2)
! ((2 Pencil 0‿1)=¯2)
•Out "PASS DynamicResonanceRecord"

# packages/monarch-topological-vortex/agda/NoiseBoundedReconstruction.agda
# finite signed noise gain and exact doubled decoder
Decode2 ← {e←𝕨 ⋄ x‿y‿z←𝕩 ⋄ t←y-6×x ⋄ (2×x)‿(t+(1-e)×z)‿(t-(1+e)×z)}
! ((1 Decode2 (1 Measure 3‿4‿5))≡6‿8‿10)
! ((⌈´|1 Decode2 ¯1‿1‿¯1)=9)
•Out "PASS NoiseBoundedReconstruction"

# packages/monarch-topological-vortex/agda/SymmetryObservability.agda
# connected dark eigenvector and differential probe
MatVec ← {v←𝕩 ⋄ {+´𝕩×v}¨𝕨}
ha ← ⟨6‿1‿1,1‿4‿3,1‿3‿4⟩
hb ← ⟨6‿1‿1,1‿5‿2,1‿2‿5⟩
anti ← 0‿1‿¯1
! ((ha MatVec anti)≡anti)
! ((hb MatVec anti)≡3×anti)
! (2=+´anti×anti)
krylov ← ⟨1‿0‿0,6‿1‿1,38‿13‿13⟩
! ((krylov MatVec anti)≡0‿0‿0)
•Out "PASS SymmetryObservability"

# packages/monarch-topological-vortex/agda/TopologicalIdentifiability.agda
# reflection-related exact eigendirections
hp ← ⟨2‿1,1‿2⟩
hm ← ⟨2‿¯1,¯1‿2⟩
! ((hp MatVec 1‿¯1)≡1‿¯1)
! ((hm MatVec 1‿1)≡1‿1)
! ((hp MatVec 1‿1)≡3‿3)
! ((hm MatVec 1‿¯1)≡3‿¯3)
•Out "PASS TopologicalIdentifiability"

# packages/monarch-topological-vortex/agda/TopologicalReconstruction.agda
# signed magnitude roundtrip and oriented current
Encode ← { (|𝕩)‿(×𝕩) }
Decode ← {×´𝕩}
charges ← ¯3‿¯2‿¯1‿0‿1‿2‿3
! ((Decode¨ (Encode¨ charges))≡charges)
Current ← {x‿y‿dx‿dy←𝕩 ⋄ (x×dy)-y×dx}
! ((Current 2‿¯1‿3‿¯4)=-(Current 2‿1‿3‿4))
•Out "PASS TopologicalReconstruction"
