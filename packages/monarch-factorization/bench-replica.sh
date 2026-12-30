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
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
"${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror "$root/fixtures/replica_reference.c" -o reference
"${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror "$repo/packages/monarch-symbolic-geometry/array-kernels/measure.c" -o measure
./reference > all.out
"$cbqn" "$root/cbqn/replica_replay.bqn" all > replica.observed
cmp all.out replica.observed
grep -v '^#' "$root/fixtures/expected-replica.sha256" | sha256sum -c - >&2
printf 'ready\n' > startup.out
printf 'round,workload,runtime,wall_ms,peak_rss_kib,sha256\n'
sample() {
    runtime=$1; shift
    ./measure "$@" > output 2> timing
    cmp "$mode.out" output
    printf '%s,%s,%s,%s,%s\n' "$round" "$mode" "$runtime" "$(cat timing)" "$(sha256sum output | cut -d' ' -f1)"
}
for mode in startup all; do
    for round in 1 2 3 4 5 6 7; do
        if [ $((round%2)) = 0 ]; then order='cbqn c'; else order='c cbqn'; fi
        for runtime in $order; do
            case "$runtime:$mode" in
                c:startup) sample c ./reference startup ;;
                c:all) sample c ./reference ;;
                cbqn:*) sample cbqn "$cbqn" "$root/cbqn/replica_replay.bqn" "$mode" ;;
            esac
        done
    done
done
