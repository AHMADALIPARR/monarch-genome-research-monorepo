# Toroidal cognition: grid-cell replay

Biological benchmark: rat R, module 1, day 2, open field, 10,617–13,004 s in the [Gardner et al. public release, v6](https://doi.org/10.6084/m9.figshare.16764508.v6). This uses all 189 cells in the archived module, not the original paper's pure-grid filter. No recordings or upstream code are vendored. The archive's SHA-256 is verified before accessing upstream pickled spike arrays.

## Run

```sh
curl --fail --location 'https://ndownloader.figshare.com/files/35078602?download=1' -o grid-cell-v6.zip
python3.12 -m venv .venv-torus
.venv-torus/bin/pip install -r packages/monarch-toroidal-cognition/requirements.txt
TORUS_ARCHIVE="$PWD/grid-cell-v6.zip" TORUS_PYTHON="$PWD/.venv-torus/bin/python" CBQN=bqn make -s check-toroidal-cognition
```

The target requires a C++17 compiler and CBQN. It does not fetch data or change the standard release gate. [Recorded output](replay-results.json) is from G++ 14.2, Python 3.12, Ripser 0.7.1 and CBQN `c7604dc`.

## Method

1. C++ bins spike events into 50 ms rows; all native counts are checked elementwise with a separate NumPy histogram.
2. Learn the PCA projection and landmark coordinates on the first 70% of the session from spikes only. Run Ripser on 400 landmarks with cosine dissimilarities over F47. Use the same H2 filtration cap of 0.45 on the recording and one fixed independent-per-cell circular-shift control. A null H2 death means right-censored.
3. Integrate the two longest H1 cocycles into circular coordinates, extend them by weighted nearest neighbors, and unwrap phase increments with CBQN. Compare the increments elementwise with the numerical reference. The lift can alias when motion in the phase chart exceeds half a turn between bins.
4. Fit a linear map from lifted increments to physical displacement on the training block only. Report its Gram matrix in the chosen cocycle basis. On the final 30% score relative displacements against zero motion in each window. This is **position-calibrated**, not a position-free replication. The chart basis is not canonical.

## Observed outcome

- **47,740 bins, 189 cells, 936,749 spikes.** Native counts match the independent histogram.
- The longest three H1 lifetimes are **0.399, 0.377, 0.359** in the recording versus **0.138, 0.134, 0.127** in the shift control. At filtration 0.43 the recording has three H1 classes and one H2 class, not the expected two H1 and one H2. This pilot does not recover a clean torus signature.
- The fitted chart angle is **111.7°** (68.3° after reversing one axis). This is not evidence for a 60° lattice basis or a validated biological metric.

| Window | Held-out windows | Lifted path RMSE | Zero-motion RMSE |
| --- | ---: | ---: | ---: |
| 1 s | 716 | 10.8 cm | 7.1 cm |
| 2 s | 358 | 15.0 cm | 12.3 cm |
| 5 s | 143 | 24.7 cm | 23.4 cm |

The lift did **not** outperform the baseline. The next comparison is a pinned reproduction of the published preprocessing and path-lifting method, including the original cell mask, before using a learned metric as a prior for LLM activations.

Sources: [Gardner et al., Nature](https://www.nature.com/articles/s41586-021-04268-7) · [Original code](https://github.com/erikher/GridCellTorus) · [Topological decoding via path lifting](https://doi.org/10.1371/journal.pcbi.1014943). No LLM activations or Alice–Bob experiment are included.
