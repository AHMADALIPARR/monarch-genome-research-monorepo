# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Independent finite numeral and rewrite fixtures; not extracted Agda.
UnitIndex ← {((𝕩>0)∧𝕩<𝕨) ? 𝕩-1 ; ¯1}
! (¯1‿0‿8‿¯1‿¯1 ≡ 10 UnitIndex¨0‿1‿9‿10‿11)
! (0‿10‿¯1 ≡ 12 UnitIndex¨1‿11‿12)
! (0‿58‿¯1 ≡ 60 UnitIndex¨1‿59‿60)
! (1‿2‿7‿9 ≡ 1+10 UnitIndex¨1‿2‿7‿9)
•Out "PASS HistoricalNumeralGrammar"

# (spelling, source-kind); 0 reconstruction, 1 spelling, 2 transliteration, 3 gloss.
pieTwo ← ⟨"*dwōh₁",0⟩
latinTwo ← ⟨"duo",1⟩
sumerianTwo ← ⟨"min",2⟩
oeTwelve ← ⟨"twelve",3⟩
! (⟨0,1,2,3⟩ ≡ 1⊑¨⟨pieTwo,latinTwo,sumerianTwo,oeTwelve⟩)
! (¬ pieTwo≡⟨"*dwōh₁",1⟩)
•Out "PASS HistoricalLexicalLabel"

pieUnits ← ⟨"*h₁oynos","*dwōh₁","*treyes","*kʷetwōr","*penkʷe","*sweḱs","*septḿ̥","*oḱtō","*h₁newn̥"⟩
! (9=≠pieUnits)
! ("*dwōh₁" ≡ 1⊑pieUnits)
! (11‿12‿20‿30‿40‿50‿100 ≡ (1+10)‿(2+10)‿(2×10)‿(3×10)‿(4×10)‿(5×10)‿(10×10))
pgmc ← ⟨11‿12,⟨"*ainlif","*twalif"⟩⟩
! (11‿12≡0⊑pgmc)
! ("*twalif"≡1⊑1⊑pgmc)
•Out "PASS HistoricalNumeralIE"

sumerianKnown ← 1‿2‿3‿60
Known ← {∨´𝕩=sumerianKnown}
! (1‿1‿1‿1≡Known¨1‿2‿3‿60)
! (0‿0≡Known¨4‿59)
sumerianLabels ← ⟨"aš","min","eš","geš"⟩
! ("geš"≡3⊑sumerianLabels)
! ("eš"≡2⊑sumerianLabels)
•Out "PASS HistoricalNumeralSumerian"

! (1=2-1)
! (8=2⋆3)
! (¬ "*dwōh₁" ≡ "*h₁oynos")
! (¬ 20=21)
! (¬ 2≤1)
! (¯1=10 UnitIndex 0)
! (¯1=10 UnitIndex 10)
•Out "PASS HistoricalNumeralTests"

# Token IDs: P F T Theta K X Beta Eth Gamma AU AS I E R LongT PF TS KX.
# The input index and original token are checked before substitution.
Replace ← {pos‿old‿new←𝕨 ⋄ ! (pos≥0)∧pos<≠𝕩 ⋄ ! old=pos⊑𝕩 ⋄ 𝕩+(new-old)×pos=↕≠𝕩}
Verner ← {pos‿old‿new←𝕨 ⋄ ! pos>0 ⋄ ! 9=(pos-1)⊑𝕩 ⋄ ! (old‿new≡1‿6)∨(old‿new≡3‿7)∨old‿new≡5‿8 ⋄ 𝕨 Replace 𝕩}
! (5≡≠0‿9‿2‿12‿13)
! (1‿9‿2‿12‿13 ≡ 0‿0‿1 Replace 0‿9‿2‿12‿13)
! (1‿9‿3‿12‿13 ≡ 2‿2‿3 Replace 1‿9‿2‿12‿13)
! (1‿9‿7‿12‿13 ≡ 2‿3‿7 Verner 1‿9‿3‿12‿13)
! (9‿6 ≡ 1‿1‿6 Verner 9‿1)
! (9‿8 ≡ 1‿5‿8 Verner 9‿5)
! (⟨5⟩ ≡ 0‿4‿5 Replace ⟨4⟩)
! (11‿14‿9 ≡ 1‿2‿14 Replace 11‿2‿9)
! (⟨15⟩ ≡ 0‿0‿15 Replace ⟨0⟩)
! (⟨16⟩ ≡ 0‿2‿16 Replace ⟨2⟩)
! (⟨17⟩ ≡ 0‿4‿17 Replace ⟨4⟩)
•Out "PASS HistoricalSoundLaw"

father0 ← 0‿9‿2‿12‿13
father1 ← 0‿0‿1 Replace father0
father2 ← 2‿2‿3 Replace father1
father3 ← 2‿3‿7 Verner father2
! (father3≡1‿9‿7‿12‿13)
! ((≠father0)=≠father3)
# Rule IDs are enumerated in declaration order.
trace ← 0‿1‿4
! (trace≡(0‿1)∾⟨4⟩)
! (15≠0)
! (14≠2)
! (10≠9)
•Out "PASS HistoricalSoundLawTests"
