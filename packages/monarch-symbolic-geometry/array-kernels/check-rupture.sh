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
"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror "$root/rupture_reference.c" -o "$tmp/reference"
cd "$tmp"
./reference > expected
# Reject non-Boolean output and canonicalize to 12 rows of 25 cells.
normalize() {
    LC_ALL=C awk '
        { for (i=1; i<=NF; ++i) {
            if ($i !~ /^[01]$/ || n >= 300) exit 2
            printf "%s%s", n%25 ? " " : "", $i
            if (++n%25 == 0) printf "\n"
        } }
        END { if (n != 300) exit 2 }
    ' "$1" > actual
    cmp expected actual
}
"$CBQN" "$root/RuptureFixture.bqn" > cbqn
normalize cbqn
"$UIUA" run --no-format "$root/RuptureFixture.ua" > uiua
normalize uiua
backends='C / CBQN / Uiua'
if [ -n "${APL:-}" ]; then
    cat "$root/Rupture.apl" "$root/RuptureFixture.apl" > fixture.apl
    printf ')OFF\n' >> fixture.apl
    "$APL" --script --safe --PW 200 -f fixture.apl > apl.out 2> apl.err
    if [ -s apl.err ]; then cat apl.err >&2; exit 1; fi
    normalize apl.out
    backends="$backends / GNU APL"
fi
printf 'PASS 2D rupture: %s, 300 cells; SHA-256 ' "$backends"
sha256sum < expected | cut -d ' ' -f1
