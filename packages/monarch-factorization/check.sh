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
for module in TensorTrace AlphaEnsemble BellMixture CoherenceFamily ReplicaSwap SharedAlpha NonIdentifiability FiniteEnsemble CyclicReplica AllOrderNonIdentifiability; do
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
test "$(wc -l < observed)" -eq 7315
grep -v '^#' "$root/fixtures/expected.sha256" | sha256sum -c -
for spec in 'family 2 1' 'family -2 1' 'family 0 0' 'family 0.25 1' 'alpha -1 2' 'alpha 3 2' 'alpha 1 0' 'alpha 1 129'; do
    if "$cbqn" "$root/cbqn/replay.bqn" $spec >/dev/null 2>&1; then exit 1; fi
done
printf 'PASS 288 coherence and 152 ensemble fixtures; 7315 integer records; 8 invalid inputs rejected\n'
"${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror "$root/fixtures/replica_reference.c" -o replica_ref
./replica_ref > replica.expected
"$cbqn" "$root/cbqn/replica_replay.bqn" all > replica.observed
cmp replica.expected replica.observed
test "$(wc -l < replica.observed)" -eq 1354
grep -v '^#' "$root/fixtures/expected-replica.sha256" | sha256sum -c -
for spec in 'ensemble 0 0 0' 'ensemble 1 2 0' 'ensemble 1 0.5 0' 'ensemble 33 0 0' 'order 0' 'order 7' 'order 2.5'; do
    if "$cbqn" "$root/cbqn/replica_replay.bqn" $spec >/dev/null 2>&1; then exit 1; fi
done
printf 'PASS 164 ternary ensemble weights, 6 positive cyclic orders (4 density and 2 signed matrix fixtures each); 1354 integer records; 7 invalid inputs rejected\n'
