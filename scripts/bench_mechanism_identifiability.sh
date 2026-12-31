#!/bin/sh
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
set -eu
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cbqn=$(command -v "${CBQN:-BQN}")
fc=$(command -v "${FC:-gfortran}")
cc=$(command -v "${CC:-cc}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
"$cc" -std=c11 -O3 -Wall -Wextra -Werror \
  "$repo/packages/monarch-symbolic-geometry/array-kernels/measure.c" -o measure
printf 'round,lane,runtime,wall_ms,peak_rss_kib,records,sha256\n'
for lane in hydride isospectral; do
    root="$repo/packages/monarch-$lane-identifiability"
    case "$lane" in
        hydride) native="$root/native/lag.f90"; array="$root/array/lag.bqn"; pin="$root/evidence/exact.sha256" ;;
        isospectral) native="$root/native/replay.f90"; array="$root/cbqn/replay.bqn"; pin="$root/native/expected.sha256" ;;
    esac
    "$fc" -std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all "$native" -o replay
    ./replay > native.out
    "$cbqn" "$array" > cbqn.out
    cmp native.out cbqn.out
    records=$(wc -l <native.out | tr -d ' ')
    digest=$(sha256sum native.out | cut -d' ' -f1)
    test "$digest" = "$(grep -v '^#' "$pin" | awk '{print $1}')"
    for round in 1 2 3 4 5 6 7; do
        if [ $((round % 2)) = 1 ]; then order='fortran cbqn'; else order='cbqn fortran'; fi
        for runtime in $order; do
            case "$runtime" in
                fortran) ./measure ./replay > observed 2> timings ;;
                cbqn) ./measure "$cbqn" "$array" > observed 2> timings ;;
            esac
            cmp native.out observed
            printf '%s,%s,%s,%s,%s,%s\n' "$round" "$lane" "$runtime" "$(cat timings)" "$records" "$digest"
        done
    done
done
