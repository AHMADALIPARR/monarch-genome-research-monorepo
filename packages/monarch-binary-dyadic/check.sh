#!/bin/sh
# ========================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
# Ignorantia juris non excusat.
# ========================================================================
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
cc=$(command -v "${CC:-cc}")
fc=$(command -v "${FC:-gfortran}")
mode=${1:-check}
case "$mode" in check|bench) ;; *) exit 2;; esac
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
if [ "$mode" = check ]; then
    coqc=$(command -v "${COQC:-coqc}")
    "$coqc" --version
    cp "$root/coq/DyadicArithmetic.v" .
    if grep -En '(^|[[:space:]])(Admitted|admit|Axiom|Axioms)([[:space:].]|$)' DyadicArithmetic.v; then exit 1; fi
    "$coqc" -q DyadicArithmetic.v > assumptions
    cat assumptions
    expected=$(grep -c '^Print Assumptions ' DyadicArithmetic.v)
    closed=$(grep -cx 'Closed under the global context' assumptions)
    test "$expected" -eq "$closed" && test "$closed" -eq 15
    test "$(wc -l < assumptions)" -eq "$closed"
    "$cc" --version | head -1
    "$fc" --version | head -1
    "$fc" -std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all \
        "$repo/packages/monarch-hydride-identifiability/native/lag.f90" -o old
    ./old > fortran.out
    sha256sum -c "$repo/packages/monarch-hydride-identifiability/evidence/exact.sha256"
fi
"$cc" -std=c11 -O3 -fno-tree-vectorize -Wall -Wextra -Werror -c "$root/native/dyadic.c"
"$cc" -std=c11 -O3 -Wall -Wextra -Werror -c "$root/native/replay.c"
"$fc" -std=f2018 -O3 -Wall -Wextra -Werror -fcheck=all -c "$root/native/reference.f90"
"$fc" dyadic.o replay.o reference.o -o replay
if [ "$mode" = check ]; then
    ./replay check records.bin
    sha256sum -c "$root/native/expected.sha256"
    test "$(wc -c < records.bin)" -eq 8388664
else
    ./replay bench
fi
