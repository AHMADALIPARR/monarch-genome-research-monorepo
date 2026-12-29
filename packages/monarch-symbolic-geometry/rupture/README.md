# Recorded rupture symmetry fixture

Source: screen recording dated 2026-12-29, with 428 decoded frames, 282 consecutive-run records, 33 distinct masks, and a 49×49 lattice. The supplied extraction metadata reports exact reference-mask agreement for 428/428 frames. Coordinates are zero-based, x right and y down; green is entry, red is exit. The Scheme files are byte-identical to the extracted source artifacts. The GIF in this directory is a newly encoded native-resolution 49×49 visualization from the signed coordinate records and their recorded delays, not the original cropped screen recording or its 392×392 normalized GIF.

Load in a compatible Scheme implementation:

```scheme
(load "monarch_rupture_data.scm")
(load "monarch_symmetry.scm")
(symmetry-score (car rupture-frames) '(24 24) 'rotate-90 #t)
; Expected: (68 68 1)
```

The fixture preserves inclusive bounds, occupied dimensions, centroids, candidate rule/generation matches, signed entry/exit coordinates, net change, and exact rational planar reflection and rotation scores. The first record has dimensions 17×17, center (24,24), 4 entries and 64 exits. These are synthetic automaton observations, not biological measurements. Scheme execution and toroidal symmetry are not verified here. The original recording GIF is not included.

See [Egyptian unit-fraction encoding](EGYPTIAN.md) for exact rational symmetry signatures.
