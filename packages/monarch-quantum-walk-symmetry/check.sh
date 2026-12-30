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
coqc=$(command -v "${COQC:-coqc}")
cbqn=$(command -v "${CBQN:-BQN}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
"$coqc" --version
for module in ParityInvolution JohnsonReduction CayleyDynamics; do
    cp "$root/coq/$module.v" .
    if grep -En '(^|[[:space:]])(Admitted|admit|Axiom|Axioms)([[:space:].]|$)' "$module.v"; then exit 1; fi
    "$coqc" -q "$module.v" > "$module.assumptions"
    cat "$module.assumptions"
    expected=$(grep -c '^Print Assumptions ' "$module.v")
    closed=$(grep -cx 'Closed under the global context' "$module.assumptions")
    test "$expected" -gt 0 && test "$expected" -eq "$closed"
    test "$(wc -l < "$module.assumptions")" -eq "$closed"
    printf 'PASS Coq %s: %s assumption checks\n' "$module" "$closed"
done
"${CC:-cc}" --version | head -1
"$cbqn" --version
"${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror "$root/fixtures/reference.c" -o reference
./reference > expected
"$cbqn" "$root/cbqn/replay.bqn" all > observed
cmp expected observed
test "$(wc -l < observed)" -eq 13466
grep -v '^#' "$root/fixtures/expected.sha256" | sha256sum -c -
for spec in 'orbit 3' 'orbit 14' 'graph 5' 'graph 10' 'graph 4.5'; do
    # The five supplied invalid invocations must fail in the native kernel.
    if "$cbqn" "$root/cbqn/replay.bqn" $spec >/dev/null 2>&1; then exit 1; fi
done
printf 'PASS 6 parity widths, 3 Johnson graphs, Cayley J(4,2); 13466 exact records, 5 invalid inputs rejected\n'
