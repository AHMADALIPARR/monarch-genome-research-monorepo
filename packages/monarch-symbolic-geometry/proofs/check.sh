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
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
compiler=${COQC:-coqc}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$compiler" --version
for module in SymbolicGeometry RamanujanSums ToroidalCorrelation LogarithmicWeights QLAMBoundedTau TauRecurrence MobiusSigned PartitionSeries MockTheta PartitionTauBridge MockThetaCongruence; do
    source_file="$root/$module.v"
    if grep -En '(^|[[:space:]])(Admitted|admit|Axiom|Axioms)([[:space:].]|$)' "$source_file"; then
        echo "unexpected incomplete proof or axiom declaration in $module" >&2
        exit 1
    fi
    cp "$source_file" "$work/"
    (cd "$work" && "$compiler" -q "$module.v") > "$work/assumptions.out"
    cat "$work/assumptions.out"
    expected=$(grep -c '^Print Assumptions ' "$source_file")
    closed=$(grep -cx 'Closed under the global context' "$work/assumptions.out" || :)
    if [ "$expected" -le 0 ] || [ "$closed" -ne "$expected" ] ||
       [ "$(wc -l < "$work/assumptions.out")" -ne "$expected" ]; then
        echo "one or more $module theorems has unchecked assumptions" >&2
        exit 1
    fi
    printf 'PASS Coq %s: %s closed theorems\n' "$module" "$closed"
done
