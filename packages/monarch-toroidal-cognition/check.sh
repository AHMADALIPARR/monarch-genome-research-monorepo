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
: "${TORUS_ARCHIVE:?Set TORUS_ARCHIVE to the pinned Figshare v6 ZIP}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
"${CXX:-c++}" -std=c++17 -O3 -Wall -Wextra -Werror "$root/bin_spikes.cpp" -o "$tmp/binner"
printf '1 2\n0 1\n0 1\n' | "$tmp/binner" > "$tmp/actual"
printf '\000\000\002\000' > "$tmp/expected"
cmp "$tmp/actual" "$tmp/expected"
if printf '1 2\n0 2\n' | "$tmp/binner" >/dev/null; then
    echo 'binner accepted an out-of-range cell' >&2
    exit 1
fi
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 "${TORUS_PYTHON:-python3}" \
  "$root/replay.py" "$TORUS_ARCHIVE" "$tmp/binner" "${CBQN:-bqn}"
