# ========================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
#
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
#
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
#
# Ignorantia juris non excusat.
# ========================================================================

"""One-session pilot: train on spikes, calibrate physical units, score later bins."""
import argparse
import hashlib
import io
import json
import subprocess
import tempfile
from pathlib import Path
import zipfile

import numpy as np
from ripser import ripser
from scipy.ndimage import gaussian_filter1d
from scipy.sparse import coo_matrix
from scipy.sparse.linalg import lsmr
from scipy.spatial.distance import cdist

DATA_SHA = "56842a7ae8e8f9144e390c9cdd72494d8ea2c48f2ce89cdee4780a49ed495372"
MEMBER = "Toroidal_topology_grid_cell_data/rat_r_day2_grid_modules_1_2_3.npz"
START, STOP, HZ, FIELD = 10617, 13004, 20, 47
H2_LIMIT = 0.45


def load(path, binner):
    with open(path, "rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != DATA_SHA:
            raise ValueError("not the pinned Figshare v6 archive")
        stream.seek(0)
        with zipfile.ZipFile(stream) as archive:
            member = archive.read(MEMBER)
    # The pinned upstream NPZ stores the spikes as a pickled NumPy object.
    with np.load(io.BytesIO(member), allow_pickle=True) as recording:
        spikes = recording["spikes_mod1"].item()
        seconds = START + (np.arange((STOP - START) * HZ) + 0.5) / HZ
        track = np.column_stack([
            np.interp(seconds, recording["t"], recording[axis]) for axis in ("x", "y")
        ])
    events = []
    reference = np.zeros((len(seconds), len(spikes)), dtype=np.uint16)
    for i, series in enumerate(spikes.values()):
        rows = np.floor((series[(series >= START) & (series < STOP)] - START) * HZ).astype(int)
        np.add.at(reference[:, i], rows, 1)
        events.extend(f"{j} {i}\n" for j in rows)
    data = f"{len(seconds)} {len(spikes)}\n" + "".join(events)
    native = subprocess.run([binner], input=data.encode(), capture_output=True, check=True)
    counts = np.frombuffer(native.stdout, dtype="<u2").reshape(reference.shape)
    np.testing.assert_array_equal(counts, reference)
    return counts, track


def landmarks(features, count):
    chosen = [0]
    nearest = np.full(len(features), np.inf)
    for _ in range(count - 1):
        nearest = np.minimum(nearest, 1 - features @ features[chosen[-1]])
        nearest[chosen] = -np.inf
        chosen.append(int(np.argmax(nearest)))
    return chosen


def lifetime_order(diagram):
    life = np.diff(diagram, axis=1).ravel()
    return np.argsort(life)[::-1]


def phases(d, fit, count=2):
    bars = fit["dgms"][1]
    order = lifetime_order(bars)[:count]
    lower, upper = bars[order, 0].max(), bars[order, 1].min()
    if not lower < upper < np.inf:
        raise ValueError("no common finite persistence interval")
    i, j = np.where(np.triu(d < (lower + 0.85 * (upper - lower)), 1))
    n = len(d)
    row = np.arange(len(i))
    incidence = coo_matrix(
        (np.tile([-1., 1.], len(i)), (np.repeat(row, 2), np.column_stack([i, j]).ravel())),
        shape=(len(i), n)).tocsr()
    indices = np.full((n, n), -1, dtype=int)
    indices[i, j] = row
    angles = []
    for k in order:
        u, v, weight = fit["cocycles"][1][k].T
        values = np.zeros(len(i))
        signed = (weight + FIELD // 2) % FIELD - FIELD // 2
        loc = indices[np.minimum(u, v), np.maximum(u, v)]
        mask = loc >= 0
        values[loc[mask]] = np.where(u < v, signed, -signed)[mask]
        solution = lsmr(incidence, values, atol=1e-10, btol=1e-10)[0]
        angles.append(solution % 1)
    return np.column_stack(angles)


def fit_topology(counts, cut, samples, decode):
    # Smooth partitions separately to prevent crossing the chronological split.
    train, test = [gaussian_filter1d(x.astype(float), 2, axis=0)
                   for x in (counts[:cut], counts[cut:])]
    active = np.argsort(train.sum(axis=1), kind="stable")[-10000:]
    center, scale = train[active].mean(axis=0), train[active].std(axis=0)
    scale[scale == 0] = 1
    normalized = (train[active] - center) / scale
    basis = np.linalg.eigh(normalized.T @ normalized)[1][:, -6:]

    def embed(rate):
        x = ((rate - center) / scale) @ basis
        return x / np.maximum(np.linalg.norm(x, axis=1, keepdims=True), 1e-12)

    candidates = embed(train[active])
    # Density prefilter limits isolated outliers before farthest-point sampling.
    comparison = candidates[::8]
    dist = cdist(candidates, comparison, "sqeuclidean")
    radii = np.partition(dist, 12, axis=1)[:, 12]
    candidates = candidates[np.argsort(radii, kind="stable")[:7000]]
    z = candidates[landmarks(candidates, samples)]
    d = cdist(z, z, "cosine")
    np.fill_diagonal(d, 0)
    prelim = ripser(d, maxdim=1, coeff=FIELD, distance_matrix=True, do_cocycles=decode)
    # Use the same H2 filtration cap for the recording and the null.
    fit = ripser(d, maxdim=2, coeff=FIELD, distance_matrix=True, thresh=H2_LIMIT)
    summary = {}
    for k, diagram in ((1, prelim["dgms"][1]), (2, fit["dgms"][2])):
        summary[f"H{k}"] = [[float(b), None if not np.isfinite(e) else float(e)]
                              for b, e in diagram[lifetime_order(diagram)[:3]]]
    summary["betti_1_2_at_0.43"] = [
        int(np.count_nonzero((diagram[:, 0] <= 0.43) & (diagram[:, 1] > 0.43)))
        for diagram in fit["dgms"][1:]]
    if not decode:
        return summary, None

    theta = phases(d, prelim)
    signal = np.exp(2j * np.pi * theta)

    def encode(rate):
        output = []
        for start in range(0, len(rate), 2048):
            dst = cdist(embed(rate[start:start + 2048]), z, "sqeuclidean")
            j = np.argpartition(dst, 7, axis=1)[:, :8]
            w = np.exp(-np.take_along_axis(dst, j, axis=1) / 0.03)
            output.append(np.angle((w[:, :, None] * signal[j]).sum(axis=1)) / (2 * np.pi))
        return np.concatenate(output)

    return summary, (encode(train), encode(test))


def wrap_native(delta, cbqn):
    with tempfile.TemporaryDirectory() as directory:
        path = Path(directory) / "delta.txt"
        np.savetxt(path, delta.ravel(), fmt="%.17g")
        output = subprocess.run(
            [cbqn, str(Path(__file__).with_name("Lift.bqn")), str(path)],
            check=True, capture_output=True, text=True).stdout
    observed = np.array([float(x.replace("¯", "-")) for x in output.splitlines()])
    return observed.reshape(delta.shape)


def segments(theta, track, seconds, cbqn):
    size = HZ * seconds
    n = len(theta) // size
    phase = theta[:n * size].reshape(n, size, 2)
    position = track[:n * size].reshape(n, size, 2)
    diff = np.diff(phase, axis=1)
    wrapped = wrap_native(diff, cbqn)
    np.testing.assert_allclose(wrapped, diff - np.floor(diff + 0.5), atol=2e-15, rtol=0)
    lifted = np.concatenate([np.zeros_like(phase[:, :1]), wrapped.cumsum(axis=1)], axis=1)
    return lifted, position - position[:, :1]


def metrics(cal, test, track, cut, cbqn):
    u, q = segments(cal, track[:cut], 5, cbqn)
    matrix, _, rank, _ = np.linalg.lstsq(u.reshape(-1, 2), q.reshape(-1, 2), rcond=None)
    if rank != 2:
        raise ValueError("calibration rank is not two")
    gram = matrix @ matrix.T
    # The principal cocycle basis is not a canonical lattice basis.
    angle = np.degrees(np.arccos(np.clip(gram[0, 1] / np.sqrt(gram[0, 0] * gram[1, 1]), -1, 1)))
    scores = {}
    for seconds in (1, 2, 5):
        u, q = segments(test, track[cut:], seconds, cbqn)

        def rmse(displacement):
            return float(np.sqrt(np.mean(np.sum((displacement - q)**2, axis=-1))))

        scores[str(seconds)] = {
            "windows": len(q), "lifted_rmse_m": rmse(u @ matrix),
            "zero_motion_rmse_m": rmse(np.zeros_like(q))}
    return {"gram_m2_per_turn2": gram.tolist(), "basis_angle_degrees": float(angle),
            "scores_by_window_seconds": scores}


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("archive")
    cli.add_argument("binner")
    cli.add_argument("cbqn")
    cli.add_argument("--landmarks", default=400, type=int, choices=(300, 400, 500, 600))
    args = cli.parse_args()
    counts, track = load(args.archive, args.binner)
    cut = 7 * len(counts) // 10
    preserved, theta = fit_topology(counts, cut, args.landmarks, True)
    rng = np.random.default_rng(202212)
    null = np.column_stack([
        np.concatenate([np.roll(series[:cut], rng.integers(cut)),
                        np.roll(series[cut:], rng.integers(len(series) - cut))])
        for series in counts.T])
    shuffled, _ = fit_topology(null, cut, args.landmarks, False)
    print(json.dumps({"session": "rat R, day 2, module 1, open field",
                      "bins": len(counts), "cells": counts.shape[1], "total_spikes": int(counts.sum()),
                      "training_bins": cut, "landmarks": args.landmarks, "native_bin_parity": True,
                      "h2_filtration_limit": H2_LIMIT, "field": FIELD, "archive_sha256": DATA_SHA,
                      "recording_bars": preserved, "independent_cell_shift_bars": shuffled,
                      "held_out_path": metrics(*theta, track, cut, args.cbqn)}, indent=2, allow_nan=False))


if __name__ == "__main__":
    main()
