# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Synthetic fixtures only; neither graph has paths longer than two steps.
Edge ← {e←𝕨 ⋄ q←𝕩 ⋄ ∨´{q≡𝕩}¨e}
Reach ← {e←𝕨 ⋄ x‿y←𝕩 ⋄ (x=y)∨(e Edge (x‿y))∨(∨´{(e Edge (x‿𝕩))∧(e Edge (𝕩‿y))}¨↕4)}
Confluent ← {e←𝕩 ⋄ ∧´{x←𝕩 ⋄ ∧´{y←𝕩 ⋄ ∧´{z←𝕩 ⋄ (¬((e Reach (x‿y))∧(e Reach (x‿z))))∨(∨´{(e Reach (y‿𝕩))∧(e Reach (z‿𝕩))}¨↕4)}¨↕4}¨↕4}¨↕4}
diamond ← ⟨0‿1,0‿2,1‿3,2‿3⟩
fork ← ⟨0‿1,0‿2⟩
! (Confluent diamond)
! (¬ Confluent fork)
! (diamond Reach (1‿3))
! (diamond Reach (2‿3))
! (¬ fork Reach (1‿2))
! (¬ fork Reach (2‿1))
•Out "PASS HistoricalConfluence"
