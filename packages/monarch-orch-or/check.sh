#!/bin/sh
set -eu
cd "$(dirname "$0")"
agda=${AGDA:-agda}
bqn=${CBQN:-BQN}
version=$("$agda" --version)
[ "$(printf '%s\n' "$version" | sed -n '1p')" = 'Agda version 2.9.0' ] ||
  { echo 'This check requires Agda 2.9.0' >&2; exit 1; }
"$agda" --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces \
  -i agda agda/CollapseInvariant.agda
"$bqn" cbqn/replay.bqn
