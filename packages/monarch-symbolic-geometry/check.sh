#!/bin/sh
set -eu
p=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
export JULIA_DEPOT_PATH="${JULIA_DEPOT_PATH:-$tmp/julia}"
export OPENBLAS_NUM_THREADS=1
"${RUBY:-ruby}" --disable-gems "$p/geometry/check.rb"

"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Werror "$p/symbolic-vm/check.cpp" -o "$tmp/vm"
"$tmp/vm"
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Werror "$p/symbolic-vm/run.cpp" -o "$tmp/sgvm"
"$tmp/sgvm" "$p/fixtures/add.sg" 0 6 17 25 > "$tmp/trace"
grep -Fx '4|6|5|0|42||4,' "$tmp/trace"
test "$(sha256sum < "$tmp/trace" | cut -d' ' -f1)" = e83be82b0c108dd18c88ccac476a4babbd10b961f1f3d42be0a39aae19603519
if "$tmp/sgvm" "$p/fixtures/add.sg" x 6 17 25 > /dev/null 2>&1; then
    echo 'invalid direction was accepted' >&2
    exit 1
else
    test "$?" -eq 2
fi
echo 'PASS VM CLI: output, trace identity, malformed input'

"${GHC:-ghc}" -v0 -O2 -Wall -Wextra -Werror -outputdir "$tmp/ghc" -i"$p/operators" \
    "$p/operators/CheckOperators.hs" -o "$tmp/operators"
"$tmp/operators"
"${SWIPL:-swipl}" -q -s "$p/relations/check.pl" -g run_tests -t halt -- "$p/metadata"

sh "$p/array-kernels/check.sh"
sh "$p/array-kernels/check-rupture.sh"
"${JULIA:-julia}" --startup-file=no "$p/statistics/runtests.jl"
"${JULIA:-julia}" --startup-file=no "$p/topology/runtests.jl"
"${JULIA:-julia}" --startup-file=no "$p/../monarch-toroidal-cognition/calibration/runtests.jl"
sh "$p/proofs/check.sh"
