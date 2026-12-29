# Recorded rupture symmetry fixture

Source: screen recording dated 2026-12-29, with 428 decoded frames, 282 consecutive-run records, 33 distinct masks, and a 49×49 lattice. The supplied extraction metadata reports exact reference-mask agreement for 428/428 frames. Coordinates are zero-based, x right and y down; green is entry, red is exit. The Scheme files are byte-identical to the extracted source artifacts. The GIF in this directory is a newly encoded native-resolution 49×49 visualization from the signed coordinate records and their recorded delays, not the original cropped screen recording or its 392×392 normalized GIF.

Load in a compatible Scheme implementation:

```scheme
(load "monarch_rupture_data.scm")
(load "monarch_symmetry.scm")
(symmetry-score (car rupture-frames) '(24 24) 'rotate-90 #t)
; Expected: (68 68 1)
```

The fixture preserves inclusive bounds, occupied dimensions, centroids, candidate rule/generation matches, signed entry/exit coordinates, net change, and exact rational planar reflection and rotation scores. The first record has dimensions 17×17, center (24,24), 4 entries and 64 exits. These are synthetic automaton observations, not biological measurements. The Scheme regression below exercises exact encoding and a planar symmetry witness. The recorded frames were not checked for toroidal symmetry. The original recording GIF is not included.

See [Egyptian unit-fraction encoding](EGYPTIAN.md) for exact rational symmetry signatures.

## Equal tally, different layout

`make check-symbolic-rupture-scheme` runs the exact Egyptian-fraction tests
and the 9×9 Scheme regression. The synthetic corner and central patterns each
have 77 red and 4 green sites, with green density
`4/81 = 1/21 + 1/567`. The denominator list is a modern greedy expansion,
not a historical table entry for 4/81. Radix 10 describes the separate tally
notation, not the fraction algorithm or the coordinate encoding.

| Green layout | Ordinary coordinate bounds | Bounded components / edges | Toroidal components / edges |
| --- | --- | --- | --- |
| Four corners | 9×9 | 4 / 0 | 1 / 4 |
| Central block | 2×2 | 1 / 4 | 1 / 4 |

Edges are undirected and use four-neighbor adjacency. The ordinary coordinate
bounds do not change when the topology changes: it is the neighbor relation
that makes the corners a wrapped 2×2 block. Neither the fraction nor the
topology assigns executable meaning; the fixture retains `unassigned`.

## Geometric equivalence

`canonicalize.scm` provides the Scheme implementations of
`SYMBOL_CANONICALIZE` and `SYMBOL_EQUIVALENCE`. A geometric key is tagged
with its board dimensions, topology, and policy:

- `absolute` retains the original coordinates.
- `translation` normalizes the minimum coordinates on a bounded board.
  On a torus it computes the lexicographically least ordered site list
  among translations that move an occupied site to the origin.
- `dihedral` also compares the four rotations and four reflections of
  a square. Rectangular boards reject this policy rather than folding
  cells under an invalid quarter turn.

The operators accept `(x y tag)` triples with distinct in-domain sites and
tags +1 and −1 for entry and exit. They never erase polarity. Load
`monarch_symmetry.scm` before `canonicalize.scm`. These are geometric
keys, not canonical registry IDs or semantic instructions. The original
coordinates and exact arithmetic signature remain separate records.

On a 9×9 torus the four corners become the central fixture under the shift
`(+4,+4)` modulo 9. On a bounded board the two configurations remain
distinct even under the dihedral policy. Equal component and edge counts
alone do not imply geometric equivalence: two isolated sites two steps
apart have the same graph summary as two isolated sites three steps apart.

## Recorded alphabet discovery

`make analyze-symbolic-alphabet` groups the recorded signed masks with the
existing canonicalizer. `make check-symbolic-alphabet` compares the output
to [the reference report](alphabet.expected.sexp). For full output, run
`guile -s discover-alphabet.scm --registry` from this directory. It emits
the observation-to-class map, tagged canonical coordinates, exact occupied
density and its Egyptian encoding (including any retained remainder), and
weighted directed transition edges. Class numbers are assigned by first
occurrence within each policy; the canonical key, not the local number,
identifies geometry. The source frame range points back to the original
signed coordinates. Semantics remains `unassigned`.

All five measured policies retained **33 classes**. In this corpus there
were no merges from allowing translations, rotations and reflections, even
with wraparound. The direct toroidal orbit check independently compares
every pair with equal entry and exit tallies; unequal tallies cannot match
under these sign-preserving transformations.

Recurrence counts source frames, not compressed runs or GIF delays. The
428 source frames occupy 282 consecutive runs and yield 427 adjacent-frame
transitions, including 146 self-steps. These are observed transitions,
not inferred instructions or a transformation composition law.
