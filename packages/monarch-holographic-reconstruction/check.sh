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
coqc=$(command -v "${COQC:-coqc}")
cbqn=$(command -v "${CBQN:-BQN}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cd "$work"
"$coqc" --version
cp "$repo/packages/monarch-factorization/coq/TensorTrace.v" .
cp "$root"/coq/*.v .
for module in TensorTrace CodeIsometry TernarySecretSharing ErasureRecovery LogicalOperators RestrictedEquivalence KernelObstruction ReconstructionComposition; do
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
./reference all > expected
"$cbqn" "$root/cbqn/replay.bqn" all > observed
cmp expected observed
test "$(wc -l < observed)" -eq 82034
sha256sum -c "$root/fixtures/expected.sha256"
for spec in 'state 0 0 0 0 0 0' 'state 2 0 0 0 0 0' 'state 0.5 0 0 0 0 0' 'state 1 0 0' 'state 1 0 0 0 0 0 1'; do
    if "$cbqn" "$root/cbqn/replay.bqn" $spec >/dev/null 2>&1; then exit 1; fi
    if ./reference $spec >/dev/null 2>&1; then exit 1; fi
done
printf 'PASS 728 complex pure-state numerator fixtures, 9 density matrix units, 9 logical operator matrix units; 82034 integer records; 5 malformed inputs rejected in each runtime\n'
