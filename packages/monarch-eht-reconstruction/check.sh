#!/bin/sh
# =======================================================================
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
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
cbqn=$(command -v "${CBQN:-BQN}")
fc=$(command -v "${FC:-gfortran}")
coqc=$(command -v "${COQC:-coqc}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
"$coqc" --version
cp "$repo/packages/monarch-symbolic-geometry/proofs/RamanujanSums.v" .
cp "$root/coq/CleanResidual.v" .
for module in RamanujanSums CleanResidual; do
    if grep -En '(^|[[:space:]])(Admitted|admit|Axiom|Axioms)([[:space:].]|$)' "$module.v"; then exit 1; fi
    "$coqc" -q "$module.v" > "$module.assumptions"
    cat "$module.assumptions"
    expected=$(grep -c '^Print Assumptions ' "$module.v")
    closed=$(grep -cx 'Closed under the global context' "$module.assumptions")
    test "$expected" -gt 0 && test "$expected" -eq "$closed"
    test "$(wc -l < "$module.assumptions")" -eq "$closed"
    printf 'PASS Coq %s: %s assumption checks\n' "$module" "$closed"
done
"$fc" --version | head -1
"$cbqn" --version
"$fc" -std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all "$root/native/clean.f90" -o clean
for kind in point double ring crescent; do
    awk -v kind="$kind" -f "$root/fixtures/generate.awk" > "$kind.txt"
    ./clean "$work/$kind.txt" 1 > "$kind.out"
    "$cbqn" "$root/array/replay.bqn" "$work/$kind.txt" 1 > "$kind.cbqn"
    cmp "$kind.out" "$kind.cbqn"
    test "$(wc -l < "$kind.out")" -eq 3328
    awk -v kind="$kind" '
        NR<=1024 { d+=$1*$1 }
        NR>2048 && NR<=3072 { r+=$1*$1 }
        END { if (!(r<d)) exit 2; printf "PASS %s: dirty norm² %.0f, residual norm² %.0f\n",kind,d,r }
    ' "$kind.out"
done
grep -v '^#' "$root/fixtures/expected.sha256" | sha256sum -c -
awk -f "$root/fixtures/visualize.awk" crescent.txt crescent.out > crescent.svg
cmp "$root/fixtures/crescent.svg" crescent.svg
# Reject an odd dimension, short fixture and out-of-range brightness.
sed '1s/.*/31/' point.txt > bad-dimension
head -n 100 point.txt > bad-count
sed '3s/.*/129/' point.txt > bad-pixel
for bad in bad-dimension bad-count bad-pixel; do
    if ./clean "$work/$bad" 1 >/dev/null 2>&1; then exit 1; fi
    if "$cbqn" "$root/array/replay.bqn" "$work/$bad" 1 >/dev/null 2>&1; then exit 1; fi
done
printf 'PASS 4 fixtures / 512 iterations / 13312 identical integer records; 6 invalid-input rejections\n'
