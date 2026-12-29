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
"${CC:-cc}" -std=c11 -O3 -Wall -Wextra -Werror "$root/reference.c" -o "$tmp/reference"
normalize() {
    LC_ALL=C awk '{ for(i=1;i<=NF;i++) {if ($i !~ /^(0|[1-9][0-9]*)$/) exit 2; printf "%s%s",s,$i; s=" "} } END {print ""}'
}
cd "$tmp"
for pair in fixture:Fixture bench:Bench; do
    mode=${pair%:*}
    script=${pair#*:}
    "$tmp/reference" "$mode" > reference.out
    "$CBQN" "$root/Symbolic.bqn" "$mode" > cbqn.raw
    "$UIUA" run --no-format "$root/$script.ua" > uiua.raw
    normalize < cbqn.raw > cbqn
    normalize < uiua.raw > uiua
    cmp reference.out cbqn
    cmp reference.out uiua
    printf 'PASS array %s: ' "$mode"
    sha256sum < reference.out
done
