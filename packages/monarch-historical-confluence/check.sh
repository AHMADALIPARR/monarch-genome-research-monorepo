#!/bin/sh
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
agda=$(command -v "${AGDA:-agda}")
bqn=$(command -v "${CBQN:-BQN}")
version=$("$agda" --version | sed -n '1p')
test "$version" = 'Agda version 2.9.0'
"$agda" --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i "$root/agda" "$root/agda/Historical/Meta/Confluence.agda"
"$agda" --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i "$root/agda" "$root/agda/Historical/SoundLawTests.agda"
AGDA="$agda" sh "$root/check-numerals.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/Historical"
reject() {
  module=$1
  declaration=$2
  cat > "$tmp/Historical/$module.agda" <<EOT
{-# OPTIONS --safe --without-K #-}
module Historical.$module where
open import Historical.SoundLaw
open import Historical.SoundLawTests
$declaration
EOT
  if "$agda" --safe --without-K --no-libraries --no-write-interfaces -i "$root/agda" -i "$tmp" "$tmp/Historical/$module.agda" > "$tmp/$module.log" 2>&1; then
    echo "FAIL: accepted $module" >&2; exit 1
  fi
  cat "$tmp/$module.log"
  grep -F "$module.agda:" "$tmp/$module.log" >/dev/null
  grep -F '[UnequalTerms]' "$tmp/$module.log" >/dev/null
  printf 'REJECTED %s\n' "$module"
}
reject BadStage 'bad : GrimmPhase ProtoGermanic PIE
bad = enterGrimm'
reject BadStress 'bad : Unstressed AS
bad = unstressed-a'
reject BadVernerTarget 'before : Form PreGermanic
before = mkForm AU (T ∷ []) "father"
after : Form ProtoGermanic
after = mkForm AU (Eth ∷ []) "father"
bad : SoundStep before after
bad = verner-θ→ð enterVerner unstressed-a (rewriteAt refl (replaceAt [] []))'
reject BadContext 'before : Form ProtoGermanic
before = mkForm P (T ∷ AU ∷ []) "gem"
after : Form WestGermanic
after = mkForm P (LongT ∷ AU ∷ []) "gem"
bad : SoundStep before after
bad = wg-gemination (rewriteAt refl (replaceAt [] []))'
reject BadGloss 'bad : SoundStep (mkForm P [] "father") (mkForm F [] "brother")
bad = grimm-p→f enterGrimm (rewriteAt refl (replaceAt [] []))'
result=$("$bqn" "$root/cbqn/replay.bqn")
test "$result" = 'PASS HistoricalConfluence'
printf '%s\n' "$result"
result=$("$bqn" "$root/cbqn/language.bqn")
expected='PASS HistoricalNumeralGrammar
PASS HistoricalLexicalLabel
PASS HistoricalNumeralIE
PASS HistoricalNumeralSumerian
PASS HistoricalNumeralTests
PASS HistoricalSoundLaw
PASS HistoricalSoundLawTests'
test "$result" = "$expected"
printf '%s\n' "$result"
