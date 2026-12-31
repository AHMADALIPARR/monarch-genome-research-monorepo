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
fc=$(command -v "${FC:-gfortran}")
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
export LC_ALL=C
cp "$root/coq/ThermalLag.v" "$work/"
cd "$work"
"$coqc" --version
"$fc" --version | head -1
"$cbqn" --version
sed -n -e 's/^Theorem \([a-zA-Z0-9_]*\) .*/Print Assumptions \1./p' ThermalLag.v > names
count=$(wc -l < names)
[ "$count" -eq 20 ]
{ printf '%s\n' 'Require Import ThermalLag.'; cat names; } > Assumptions.v
"$coqc" -q ThermalLag.v
"$coqc" -q Assumptions.v > assumptions.log
cat assumptions.log
[ "$(grep -c '^Closed under the global context$' assumptions.log)" -eq "$count" ]
[ "$(wc -l < assumptions.log)" -eq "$count" ]
if grep -Eq '\b(Admitted|Axiom|Parameter)\b' ThermalLag.v; then exit 1; fi
"$fc" -std=f2018 -O2 -Wall -Wextra -Werror -fcheck=all "$root/native/lag.f90" -o lag
./lag > fortran.out
"$cbqn" "$root/array/lag.bqn" > cbqn.out
head -n 22 fortran.out | cmp "$root/evidence/exact.expected" -
sha256sum -c "$root/evidence/exact.sha256"
cmp fortran.out cbqn.out
[ "$(wc -l < fortran.out)" -eq 70007 ]
printf 'PASS hydride: %s closed Coq theorems; 8 fixed assertions/runtime; %s bounded grid cases/runtime; stdout byte parity\n' "$count" "$(sed -n '22p' fortran.out)"
