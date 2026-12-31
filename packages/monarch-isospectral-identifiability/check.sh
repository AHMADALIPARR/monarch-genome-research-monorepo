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
export LC_ALL=C
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
coqc=$(command -v "${COQC:-coqc}")
cbqn=$(command -v "${CBQN:-BQN}")
fc=$(command -v "${FC:-gfortran}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
cp "$root/../monarch-factorization/coq/TensorTrace.v" "$root/coq/Isospectral.v" "$work"
cd "$work"
"$coqc" --version
for module in TensorTrace Isospectral; do
    if grep -En '(^|[[:space:]])(Admitted|admit|Axiom|Axioms)([[:space:].]|$)' "$module.v"; then
        exit 1
    fi
    "$coqc" -q "$module.v" > "$module.assumptions"
    cat "$module.assumptions"
    expected=$(grep -c '^Print Assumptions ' "$module.v")
    closed=$(grep -cx 'Closed under the global context' "$module.assumptions")
    test "$expected" -gt 0
    test "$expected" -eq "$closed"
    test "$(wc -l < "$module.assumptions")" -eq "$closed"
    printf 'PASS Coq %s: %s closed assumption checks\n' "$module" "$closed"
done
"$fc" --version
"$cbqn" --version
"$fc" -std=f2008 -O2 -Wall -Wextra -Werror -fcheck=all "$root/native/replay.f90" -o oracle
./oracle > native.out
"$cbqn" "$root/cbqn/replay.bqn" > bqn.out
cmp native.out bqn.out
test "$(wc -l < bqn.out)" -eq 6603
grep -v '^#' "$root/native/expected.sha256" | sha256sum -c -
printf '%s\n' 'PASS 21 moment orders, 1089 weight pairs, 6603 matched integer records'
