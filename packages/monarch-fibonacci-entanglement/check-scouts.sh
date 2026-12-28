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
cd "$(dirname "$0")"
ruby=${RUBY:-ruby}
bqn=${CBQN:-BQN}
word=$("$ruby" --disable-gems -r ./ruby/model.rb -e 'print FibonacciEntanglement.fibonacci_word')
"$bqn" cbqn/replay.bqn "$word"

cd cbqn
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
reject() {
  if "$bqn" -e "s ← •Import \"Scout.bqn\" ⋄ $1" >"$tmp" 2>&1; then
    printf 'unexpected acceptance: %s\n' "$1" >&2
    exit 1
  fi
  grep -F "Error: $2" "$tmp" >/dev/null || { cat "$tmp" >&2; exit 1; }
}
reject 's.Concurrence2 0‿0‿0‿0' 'the all-zero vector is not a state'
reject 's.Concurrence2 4096‿0‿0‿0' 'amplitudes outside exact integer envelope'
reject 's.MarginalRecord 0.5‿0‿0‿1' 'amplitudes must be integers'
reject 's.Cnot 1‿0' 'expected four amplitude numerators'
reject '2‿5 s.Couplings "AC"' 'word contains a symbol other than A or B'
reject 's.FibWord 21' 'expected generation 0..20'
reject '2‿5 s.ChainFlux 1‿2' 'expected nonempty bond vector and N+1 site vector'
echo 'PASS CBQN scout guards: 7 invalid inputs rejected'
