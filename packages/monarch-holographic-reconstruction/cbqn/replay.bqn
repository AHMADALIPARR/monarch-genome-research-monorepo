# ========================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
f←•Import "../../monarch-factorization/cbqn/factorization.bqn"
Fmt←{𝕩<0 ? "-"∾•Fmt -𝕩 ; •Fmt 𝕩}
Emit←{(•Out∘Fmt)¨⥊𝕩}
coords←{3|⌊𝕩÷9‿3‿1}¨↕27
paircoords←{3|⌊𝕩÷3‿1}¨↕9
Index←{+´𝕩×9‿3‿1}
Bentry←{a‿b‿c←𝕨 ⋄ (b=3|a+𝕩)∧c=3|b+𝕩}
b←coords Bentry⌜↕3
eye←=⌜˜↕3
gram←(⍉b) f.MM b
! gram≡3×eye
# For each cyclic pair, enumerate raw coordinates in retained-first order.
Cyclic←{p←𝕩 ⋄ {Index (-p)⌽𝕩}¨coords}
Packed←{p←𝕩 ⋄ {s‿w‿z←𝕩 ⋄ Index (-p)⌽(3|w+s)‿(3|w+2×s)‿z}¨coords}
cyclics←Cyclic¨↕3
packeds←Packed¨↕3
{! (↕27)≡∧𝕩}¨cyclics
{! (↕27)≡∧𝕩}¨packeds
Permute←{m←𝕩 ⋄ p←𝕨 ⋄ ⍉p⊏⍉p⊏m}

# Check one matrix numerator plane. The encoded denominator is 3*d.
CheckPlane←{
  rho←𝕩 ⋄ ! 3‿3≡≢rho
  m←b f.MM rho f.MM ⍉b
  {
    p←𝕩 ⋄ cy←(p⊑cyclics) Permute m ⋄ pk←(p⊑packeds) Permute m
    single←{
      u←𝕨 ⋄ up←𝕩 ⋄ +´{
        v‿w←𝕩 ⋄ ((Index u‿v‿w)‿(Index up‿v‿w))⊑cy
      }¨paircoords
    }⌜˜↕3
    ! single≡(f.Trace rho)×eye
    pair←{
      s‿w←𝕨 ⋄ sp‿wp←𝕩 ⋄ +´{
        z←𝕩 ⋄ ((Index s‿w‿z)‿(Index sp‿wp‿z))⊑pk
      }¨↕3
    }⌜˜paircoords
    expected←{s‿w←𝕨 ⋄ sp‿wp←𝕩 ⋄ (s‿sp⊑rho)×w=wp}⌜˜paircoords
    ! pair≡expected
    rec←{
      s←𝕨 ⋄ sp←𝕩 ⋄ +´{w←𝕩 ⋄ ((3×s)+w)‿((3×sp)+w)⊑pair}¨↕3
    }⌜˜↕3
    ! rec≡3×rho
    Emit single∾rec
  }¨↕3
}
# All 9 real matrix units are an independent linear-basis replay.
Basis←{3‿3⥊𝕩=↕9}

# For arbitrary complex pure-state integer numerators, verify both matrix
# planes separately. The common density denominator is the squared norm.
State←{
  q←𝕩 ⋄ ! 6=≠q ⋄ ! ∧´(q=⌊q)∧(|q)≤1
  re←3↑q ⋄ im←3↓q
  d←+´q×q ⋄ ! d>0
  real←(re×⌜re)+im×⌜im
  imag←(im×⌜re)-re×⌜im
  Emit d
  CheckPlane real
  CheckPlane imag
}

# Each physical representative acts on two decoded coordinates and leaves
# the third untouched. Verify every logical matrix unit intertwines B.
Phys←{
  l←𝕨 ⋄ p←𝕩
  inv←⍋p⊑packeds ⋄ packedcoords←inv⊏coords
  {s‿w‿z←𝕨 ⋄ sp‿wp‿zp←𝕩 ⋄ (s‿sp⊑l)×(w=wp)∧z=zp}⌜˜packedcoords
}
Operator←{
  l←𝕩 ⋄ logical←b f.MM l
  {
    p←𝕩
    phys←l Phys p
    act←phys f.MM b
    ! act≡logical
    Emit act
  }¨↕3
}

{
  "startup"≡⊑𝕩 ? ! 1=≠𝕩 ⋄ •Out "ready";
  "state"≡⊑𝕩 ? State •ParseFloat¨1↓𝕩;
  "all"≡⊑𝕩 ?
    ! 1=≠𝕩
    Emit gram
    CheckPlane¨Basis¨↕9
    words←{(3|⌊𝕩÷3⋆⌽↕6)-1}¨↕729
    {0<+´|𝕩 ? State 𝕩 ; @}¨words
    Operator¨Basis¨↕9
    diag←eye×↕3
    ! (1‿1⊑diag Phys 0)=0
    ! (1‿1⊑diag Phys 1)=1
    ! (0‿0‿0≡1⊏b)
    ! (⊑0‿0)=⊑0‿1
    ! (⊑⌽0‿0)≠⊑⌽0‿1;
  ! 0
} •args
