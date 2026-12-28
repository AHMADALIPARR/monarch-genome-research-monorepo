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
uiua=${UIUA:-uiua}
base=$PWD
bqn=${CBQN:-BQN}
ruby=${RUBY:-ruby}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
"$ruby" --disable-gems -r ./ruby/model.rb -e '(0..20).each { |n| puts FibonacciEntanglement.fibonacci_word(n) }' > "$tmp/ruby"
"$bqn" cbqn/words.bqn > "$tmp/bqn"
diff "$tmp/ruby" "$tmp/bqn"
sed -n '11p' "$tmp/ruby" > "$tmp/word10"
(cd "$tmp" && "$uiua" run --no-format "$base/uiua/Scout.ua") > "$tmp/uiua"
diff "$tmp/word10" "$tmp/uiua"
echo 'PASS native Uiua/CBQN/Ruby word parity; 21 CBQN generations and Uiua finite assertions'
