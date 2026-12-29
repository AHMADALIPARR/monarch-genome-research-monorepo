# Monarch toroidal cognition — lattice calibration and persistent homology

Two independent research tools. Geometry fitting uses Julia's standard library;
topology uses native C++ Ripser over activity-derived PCA coordinates. Neither
tool asserts that biological recordings or LLM states are toroidal.

## Run

Dependencies: Julia 1.10+ and native [Ripser](https://github.com/Ripser/ripser)
(default coefficient field F2, persistence pair printing enabled). Set
`RIPSER` to an executable path if not on PATH. No Python or external Julia
packages are required.

From this directory:

```sh
julia --startup-file=no runtests.jl
julia --startup-file=no lattice.jl phase.csv
julia --startup-file=no topology.jl activity.csv output/session 6 256 10
```

Create the output directory beforehand. Missing executables or malformed
input fail rather than skip. The test file contains synthetic fixtures;
it is not evidence that the Gardner data have been replicated.

## Input contract and data provenance

Start with [Gardner et al. (2022), public recording release](https://figshare.com/articles/dataset/Toroidal_topology_of_population_activity_in_grid_cells/16764508),
rat R, module 1, day 2, open field. The [original code](https://github.com/erikher/GridCellTorus)
is an independent reference. This package does not vendor the dataset or the
original GPL implementation. Export aligned, quality-filtered observations
using the original data/coordinate extraction pipeline, recording the release
version, file SHA-256, cell IDs, time bin, smoothing, filtering and coordinate
basis. No raw NPZ reader or cohomological coordinate extractor is included.

| File | Format |
| --- | --- |
| phase.csv | Header `t,x,y,theta1,theta2`; strictly increasing time, physical position in meters, phase in radians |
| activity.csv | Headerless finite matrix; rows are consecutive equally spaced time bins, columns are cells; no position or imposed torus coordinates |

Use activity-only topology **before** fitting a position-based lattice. Keep
other modules, sessions and animals untouched. For a position-independent
phase encoder fit on training data only, freeze it before evaluating held-out
blocks; the lattice code itself does not train that encoder.

## Julia calibration

The first 70% of the samples fit a linear local phase-gradient map from
adjacent physical displacement and wrapped phase increments. Inversion gives
the two physical period vectors. Integer Gauss reduction tracks a unimodular
basis change. Report includes reduced basis, metric B'B, period lengths,
angle, orientation, fundamental cell area, and train/test circular RMSE.
Square and hexagonal alternatives use training-derived scaled orthogonal
basis approximations; they are diagnostic baselines, not optimized
likelihood models.

Assumptions: local true phase increments are smaller than pi; phase coordinates
are approximately affine in physical displacement and span the lattice.
Observed large increments and rank-deficient fits fail; hidden aliasing cannot
be ruled out from wrapped samples. Reduced bases need not be unique; align
integer basis, symmetry and offset before comparing sessions. The score is
phase RMSE, not held-out spike-count Poisson likelihood. Neuron tuning and
flat-plane likelihood comparisons remain separate experiments.

## Ripser topology

Standardize each nonconstant cell, perform PCA by SVD, sample up to 256
evenly spaced rows, and compute Vietoris–Rips persistence through H2.
Persist the native output and numerical birth/death intervals for every
dimension. Ten seeded independent circular neuron shifts are the default
control. Controls repeat preprocessing and do not assume toroidal topology.

A torus has Betti numbers (1,2,1) over F2, but a match at one scale is not
sufficient: examine persistence across scales, sampling/PCA sensitivity and
null controls. A torus projection is never supplied as biological evidence.
Even sampling is a reproducible baseline, not density-aware landmark
selection; the original study's preprocessing may differ. The raw interval
files are intentionally provided instead of automatically declaring a
biological result. Choose statistical criteria before inspecting held-out
sessions.

## Verification boundary

Synthetic tests cover known hexagonal geometry, integer basis changes,
held-out separation, malformed input, control reproducibility, barcode parsing,
and actual native Ripser for a product torus and planar grid. Run them with
both dependencies installed; no successful run or real-data calibration is
claimed here.

## Relationship to the real-data pilot

The parent package's replay.py and replay-results.json remain the reference for the recorded pilot. This independent native Ripser path uses F2 and Euclidean distances, rather than the pilot's F47 cosine-distance filtration. Its barcodes are not a parity check of that run. The pilot did not recover a clean torus and its trajectory RMSE exceeded zero motion; no metric is approved as a biological LLM prior. Exporting aligned counts and phase CSV from the pilot is a separate integration step.
