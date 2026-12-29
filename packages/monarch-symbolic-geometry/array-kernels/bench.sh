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
# ========================================================================
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
CBQN=$(command -v "${CBQN:-BQN}")
UIUA=$(command -v "${UIUA:-uiua}")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
for source in reference measure; do
    "${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror "$root/$source.c" -o "$tmp/$source"
done
cd "$tmp"
normalize() {
    LC_ALL=C awk '{ for(i=1;i<=NF;i++) {if ($i !~ /^(0|[1-9][0-9]*)$/) exit 2; printf "%s%s",s,$i; s=" "} } END {print ""}'
}
compare() {
    label=$1
    shift
    "$tmp/measure" "$@" > raw 2> metrics
    normalize < raw > observed
    cmp expected observed
    printf '%s,%s,%s,%s\n' "$round" "$mode" "$label" "$(cat metrics)"
}
printf 'round,workload,runtime,wall_ms,peak_rss_kib\n'
for mode in startup bench; do
    case $mode in startup) script=Startup ;; bench) script=Bench ;; esac
    "$tmp/reference" "$mode" > expected
    for round in 0 1 2 3 4 5 6 7; do
        case $((round % 3)) in
            0) order='native_c cbqn uiua' ;;
            1) order='cbqn uiua native_c' ;;
            2) order='uiua native_c cbqn' ;;
        esac
        for runtime in $order; do
            case $runtime in
                native_c) compare native_c "$tmp/reference" "$mode" ;;
                cbqn) compare cbqn "$CBQN" "$root/Symbolic.bqn" "$mode" ;;
                uiua) compare uiua "$UIUA" run --no-format "$root/$script.ua" ;;
            esac
        done
    done
done
