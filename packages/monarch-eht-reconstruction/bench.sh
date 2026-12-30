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
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
"$fc" -std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all "$root/native/clean.f90" -o clean
"${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror \
  "$repo/packages/monarch-symbolic-geometry/array-kernels/measure.c" -o measure
for kind in point double ring crescent; do
    awk -v kind="$kind" -f "$root/fixtures/generate.awk" > "$kind.txt"
    ./clean "$work/$kind.txt" 1 > "$kind.out"
    "$cbqn" "$root/array/replay.bqn" "$work/$kind.txt" 1 > "$kind.cbqn"
    cmp "$kind.out" "$kind.cbqn"
done
grep -v '^#' "$root/fixtures/expected.sha256" | sha256sum -c - >&2
printf 'ready\n' > startup.out
printf 'round,fixture,runtime,repetitions,wall_ms,peak_rss_kib,sha256\n'
sample() {
    runtime=$1
    shift
    ./measure "$@" > measured 2> timings
    cmp "$kind.out" measured
    printf '%s,%s,%s,%s,%s,%s\n' "$round" "$kind" "$runtime" "$reps" "$(cat timings)" "$(sha256sum measured | cut -d' ' -f1)"
}
for kind in startup point double ring crescent; do
    reps=8
    if [ "$kind" = startup ]; then reps=0; fi
    for round in 1 2 3 4 5 6 7; do
        if [ $((round%2)) = 0 ]; then order='cbqn fortran'; else order='fortran cbqn'; fi
        for runtime in $order; do
            case "$runtime:$kind" in
                fortran:startup) sample fortran ./clean startup ;;
                cbqn:startup) sample cbqn "$cbqn" "$root/array/replay.bqn" startup ;;
                fortran:*) sample fortran ./clean "$work/$kind.txt" "$reps" ;;
                cbqn:*) sample cbqn "$cbqn" "$root/array/replay.bqn" "$work/$kind.txt" "$reps" ;;
            esac
        done
    done
done
