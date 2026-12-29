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
