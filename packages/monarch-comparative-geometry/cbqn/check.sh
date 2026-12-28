#!/bin/sh
set -eu
cd "$(dirname "$0")"
agda=${AGDA:-agda}
bqn=${CBQN:-BQN}
node=${NODE:-node}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

version=$("$agda" --version)
[ "$(printf '%s\n' "$version" | sed -n '1p')" = 'Agda version 2.9.0' ] ||
  { echo 'This replay requires Agda 2.9.0' >&2; exit 1; }

mkdir "$tmp/spec"
cp ../agda/MatrixProperties.agda ../agda/SignedEncoding.agda \
   ../../monarch-cylindrical-geometry/agda/CylindricalGeometry.agda "$tmp/spec"
for m in MatrixProperties SignedEncoding CylindricalGeometry; do
  "$agda" --safe --without-K --no-libraries -i "$tmp/spec" \
    --js --compile-dir="$tmp" "$tmp/spec/$m.agda"
done
cp oracle.cjs "$tmp/"
"$bqn" replay.bqn > "$tmp/observed"
NODE_PATH="$tmp" "$node" "$tmp/oracle.cjs" "$tmp/observed"

reject() {
  if "$bqn" -e "g ← •Import \"geometry.bqn\" ⋄ $1" > "$tmp/rejection" 2>&1; then
    echo "Unexpected acceptance: $1" >&2
    exit 1
  fi
  grep -F "Error: $2" "$tmp/rejection" >/dev/null || {
    cat "$tmp/rejection" >&2
    exit 1
  }
}
reject 'g.Cartesian 256‿0' 'input outside exact integer envelope'
reject 'g.Cartesian 0.5‿0' 'expected integer entries'
reject 'g.Cartesian "12"' 'expected numeric entries'
reject 'g.Signed16 ¯6‿6' 'input outside exact integer envelope'
reject 'g.Cylindrical 1‿1‿1‿1' 'expected rank-two metric table'
reject 'g.Cylindrical 1‿3⥊1' 'unexpected metric column count'
reject 'g.Cylindrical 1‿4⥊1‿1‿1‿33' 'input outside exact integer envelope'
reject 'g.ConformalCylindrical 1‿3⥊1‿1‿¯1' 'expected nonnegative metric scales'
echo 'PASS: 8 invalid inputs rejected'
