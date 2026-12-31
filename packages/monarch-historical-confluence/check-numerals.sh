#!/bin/sh
# ========================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
agda=${AGDA:-agda}
command -v "$agda" >/dev/null 2>&1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/Historical/Numeral"
cp "$root"/agda/Historical/Numeral/*.agda "$tmp/Historical/Numeral/"
cd "$tmp"
"$agda" --version
"$agda" --safe --without-K -i . Historical/Numeral/Tests.agda
# Negative tests are isolated: a compilation error is accepted only if it
# originates in the intended invalid module at its witness declaration.
reject() {
  module=$1
  declaration=$2
  expected=$3
  cat > "Historical/Numeral/$module.agda" <<EOT
{-# OPTIONS --safe --without-K #-}
module Historical.Numeral.$module where
open import Historical.Numeral.Grammar
open import Historical.Numeral.IE
open import Historical.Numeral.Sumerian
open import Historical.Numeral.LexicalLabel
$declaration
EOT
  if "$agda" --safe --without-K -i . "Historical/Numeral/$module.agda" > "$module.log" 2>&1; then
    echo "FAIL: accepted $module" >&2; exit 1
  fi
  cat "$module.log"
  grep -F "$module.agda:" "$module.log" >/dev/null
  grep -F "$expected" "$module.log" >/dev/null
  printf 'REJECTED %s\n' "$module"
}
reject BadLabel 'bad : PIE 2
bad = atom (reconstructed "*h₁oynos") 2 refl' '[UnequalTerms]'
reject MissingAtom 'bad : Sumerian 4
bad = atom (transliterated "unlisted") 4 refl' '[UnequalTerms]'
reject BadIndex 'bad : PIE 21
bad = multiply pieTwo pieTen tt' '[UnequalTerms]'
reject BadSubtract 'bad : PIE 0
bad = subtract (s≤s (s≤s z≤n)) pieOne pieTwo tt' '[UnequalTerms]'
