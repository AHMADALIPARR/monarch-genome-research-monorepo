#!/bin/sh
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
agda=$(command -v "${AGDA:-agda}")
bqn=$(command -v "${CBQN:-BQN}")
test "$("$agda" --version)" = 'Agda version 2.9.0'
"$agda" --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i "$root/agda" "$root/agda/Historical/Meta/Confluence.agda"
result=$("$bqn" "$root/cbqn/replay.bqn")
test "$result" = 'PASS HistoricalConfluence'
printf '%s\n' "$result"
