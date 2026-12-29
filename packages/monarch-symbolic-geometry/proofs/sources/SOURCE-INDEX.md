# Ramanujan source index

## Original sources

- **R1918**: S. Ramanujan, [On Certain Trigonometrical Sums and Their
  Applications in the Theory of Numbers](https://ramanujan.sirinudi.org/Volumes/published/ram21.pdf),
  *Transactions of the Cambridge Philosophical Society* 22 (1918), 259–276.
  Linked reprint: Collected Papers, paper 21, pp. 229–244.
  [PDF p. 5](https://ramanujan.sirinudi.org/Volumes/published/ram21.pdf#page=5)
  contains (3.3) and (3.4); (3.4) imposes symmetric `F(u,v)=F(v,u)`.
  [PDF pp. 6](https://ramanujan.sirinudi.org/Volumes/published/ram21.pdf#page=6)
  and [7](https://ramanujan.sirinudi.org/Volumes/published/ram21.pdf#page=7)
  contain (5.3) and (5.7), respectively. The §3 factor weights use
  `F(u,v) log u` and `F(u,v) log v`; their sum weights by `log(uv)`.
- **TRIN-a94-15**: Trinity College Library, [MS a/94/15, The so-called
  Lost Notebook](https://archives.trin.cam.ac.uk/index.php/the-so-called-lost-notebook-2).
  Archival lead; no identity from this item is credited in Coq.
- **TRIN-b101**: Trinity College Library, [MS b/101 catalogue entry in
  the second-notebook copy series](https://archives.trin.cam.ac.uk/index.php/informationobject/browse?collection=155181&query=Srinivasa+Ramanujan&sort=identifier&sortDir=asc).
  It is a copy, not an attribution of the handwriting to Ramanujan.

## Reference and scope

[NIST DLMF §27.10.5](https://dlmf.nist.gov/27.10.E5) is the modern reference
for the Möbius divisor formula. The modulus-nine integer table instantiates
its nonzero coefficients. The weighted toroidal pair score is a Monarch
construction, not a transcription of a Ramanujan theorem.

The [theorem ledger](THEOREM-LEDGER.tsv) distinguishes checked Coq statements
from sourced but unformalized research.

## Finite factor-weight candidate

[LogarithmicWeights.v](../LogarithmicWeights.v) and [scope and verification](../LOG-WEIGHTS.md) encode the finite additive-factor step of (3.3), the symmetry requirement of (3.4), and a divisor-supported n=9 expansion. These are integer-valued analogues pending native Coq compilation, not formalizations of the general real-logarithmic expansions.
