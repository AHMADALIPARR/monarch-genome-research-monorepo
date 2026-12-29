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
if grep -En '(^|[[:space:]])(Admitted|admit|Axiom|Axioms)([[:space:].]|$)' "$root/SymbolicGeometry.v"; then
    echo 'unexpected incomplete proof or axiom declaration' >&2
    exit 1
fi
cp "$root/SymbolicGeometry.v" "$work/"
cd "$work"
"$compiler" --version
"$compiler" -q SymbolicGeometry.v > assumptions.out
cat assumptions.out
expected=$(grep -c '^Print Assumptions ' SymbolicGeometry.v)
closed=$(grep -cx 'Closed under the global context' assumptions.out || :)
if [ "$expected" -le 0 ] || [ "$closed" -ne "$expected" ] ||
    [ "$(wc -l < assumptions.out)" -ne "$expected" ]; then
    echo "one or more theorems has unchecked assumptions" >&2
    exit 1
fi
printf 'PASS Coq symbolic geometry: %s closed theorems\n' "$closed"
