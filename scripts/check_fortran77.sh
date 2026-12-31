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
fc=$(command -v "${FC:-gfortran}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
mode=${1:-check}
case "$mode" in check|bench|asm) ;; *) exit 2;; esac
cd "$work"
legacy() {
    "$fc" -std=legacy -ffixed-form -ffixed-line-length-72 \
      -fdefault-integer-8 -fimplicit-none -O3 -Wall -Wextra -Werror \
      -fcheck=all "$@"
}
for lane in hydride isospectral; do
    root="$repo/packages/monarch-$lane-identifiability"
    case "$lane" in
        hydride) name=lag; pin="$root/evidence/exact.sha256"; count=70007;;
        isospectral) name=replay; pin="$root/native/expected.sha256"; count=6603;;
    esac
    "$fc" -std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all \
        "$root/native/$name.f90" -o "$lane-modern"
    legacy "$root/native/f77/$name.f" -o "$lane-legacy"
    "./$lane-modern" > "$lane.out"
    "./$lane-legacy" > legacy.out
    cmp "$lane.out" legacy.out
    test "$(wc -l < "$lane.out")" -eq "$count"
    test "$(sha256sum "$lane.out" | cut -d' ' -f1)" = "$(grep -v '^#' "$pin" | awk '{print $1}')"
    if [ "$mode" = check ]; then
        printf 'PASS %s: %s records match PR #45 digest\n' "$lane" "$count"
    fi
done
root="$repo/packages/monarch-hydride-identifiability/native/f77"
legacy -c "$root/divshift.f" -o divshift.o
legacy -c "$root/divshift_driver.f" -o driver.o
"$fc" driver.o divshift.o -o divshift
./divshift check > check.out
printf '1048576\n131072\n' | cmp check.out -
./divshift divide > shift.out
./divshift shift > explicit.out
cmp shift.out explicit.out
printf '1048576\n32\n254393010\n' | cmp shift.out -
if [ "$mode" = check ]; then
    "$fc" --version | head -1
    printf 'PASS scalar 131072 signed values; both array implementations checked on 1048576 values including int64 extremes\n'
    printf 'PASS 32 passes of 1048576 inputs, two quotients per input, checksum 254393010\n'
    exit 0
fi
if [ "$mode" = asm ]; then
    "$fc" -std=legacy -ffixed-form -fdefault-integer-8 -O3 -c "$root/divshift.f" -o scalar.o
    objdump -d scalar.o
    exit 0
fi
cc=$(command -v "${CC:-cc}")
"$cc" -std=c11 -O3 -Wall -Wextra -Werror \
    "$repo/packages/monarch-symbolic-geometry/array-kernels/measure.c" -o measure
printf 'round,workload,variant,wall_ms,peak_rss_kib,sha256\n'
sample() {
    variant=$1; shift
    ./measure "$@" > observed 2> timings
    cmp "$lane.out" observed
    printf '%s,%s,%s,%s,%s\n' "$round" "$lane" "$variant" "$(cat timings)" "$(sha256sum observed | cut -d' ' -f1)"
}
for lane in hydride isospectral shift; do
    for round in 1 2 3 4 5 6 7; do
        if [ $((round % 2)) = 1 ]; then order='modern legacy'; else order='legacy modern'; fi
        for variant in $order; do
            case "$lane/$variant" in
                shift/modern) sample divide ./divshift divide;;
                shift/legacy) sample corrected-shift ./divshift shift;;
                *) sample "$variant" "./$lane-$variant";;
            esac
        done
    done
done
