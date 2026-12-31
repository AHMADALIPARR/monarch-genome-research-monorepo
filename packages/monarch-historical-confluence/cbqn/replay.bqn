# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Independent finite graph checks on all ordered acyclic four-node graphs.
Edge ← {e←𝕨 ⋄ q←𝕩 ⋄ ∨´{q≡𝕩}¨e}
Reach ← {e←𝕨 ⋄ x‿y←𝕩
  one←e Edge (x‿y)
  two←∨´{(e Edge (x‿𝕩))∧(e Edge (𝕩‿y))}¨↕4
  three←∨´{i←𝕩 ⋄ (e Edge (x‿i))∧∨´{(e Edge (i‿𝕩))∧(e Edge (𝕩‿y))}¨↕4}¨↕4
  (x=y)∨one∨two∨three
}
Join ← {e←𝕨 ⋄ y‿z←𝕩 ⋄ ∨´{(e Reach (y‿𝕩))∧(e Reach (z‿𝕩))}¨↕4}
Confluent ← {e←𝕩 ⋄ ∧´{x←𝕩 ⋄ ∧´{y←𝕩 ⋄ ∧´{z←𝕩 ⋄ (¬((e Reach (x‿y))∧(e Reach (x‿z))))∨e Join (y‿z)}¨↕4}¨↕4}¨↕4}
Local ← {e←𝕩 ⋄ ∧´{x←𝕩 ⋄ ∧´{y←𝕩 ⋄ ∧´{z←𝕩 ⋄ (¬((e Edge (x‿y))∧(e Edge (x‿z))))∨e Join (y‿z)}¨↕4}¨↕4}¨↕4}
diamond ← ⟨0‿1,0‿2,1‿3,2‿3⟩
fork ← ⟨0‿1,0‿2⟩
chain ← ⟨0‿1,1‿2,2‿3⟩
! (Confluent diamond)
! (¬ Confluent fork)
! (chain Reach (0‿3))
! (diamond Reach (1‿3))
! (diamond Reach (2‿3))
! (¬ fork Reach (1‿2))
! (¬ fork Reach (2‿1))
edges ← ⟨0‿1,0‿2,0‿3,1‿2,1‿3,2‿3⟩
graphs ← {(2|⌊𝕩÷2⋆↕6)/edges}¨↕64
locResults ← Local¨graphs
globResults ← Confluent¨graphs
! (64=≠graphs)
! (locResults≡globResults)
! (43=+´locResults)
! (43=+´globResults)
•Out "PASS HistoricalConfluence"
