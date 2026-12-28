"use strict";

// Only the executable geometry definitions are called. Proof fields are
// erased/not read on these paths; make an unexpected call fail loudly.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const load = name => require("./jAgda." + name + ".js");
const M = load("MatrixProperties");
const C = load("CylindricalGeometry");
const E = load("SignedEncoding");
const apply = (f, ...xs) => xs.reduce((g, x) => g(x), f);
const mul = a => b => a * b;
const neg = a => -a;
const unused = () => { throw new Error("unexpected access to runtime proof field"); };
const cartOps = apply(M.OrderedFieldFragment.record, null, 0n, 1n, neg, mul,
                      ...Array(12).fill(unused));
const cylOps = apply(C.ScalarLaws.record, 0n, 1n, mul, neg, ...Array(9).fill(unused));
const cart = M.Geometry;
const cyl = C.Geometry;

function* grid(n, dims) {
  if (dims === 0) {
    yield [];
    return;
  }
  for (let i = 0n; i < n; i++)
    for (const tail of grid(n, dims - 1))
      yield [i, ...tail];
}

function cylinder(diag, a, b, c) {
  const D = C.Diagonal;
  return [
    D.tt(diag), D.rr(diag), D.zz(diag), D.pp(diag),
    apply(cyl.determinant, null, cylOps, diag),
    apply(cyl["spatial-volume"], cylOps, a, b, c),
    apply(cyl["lateral-area"], cylOps, b, c),
    apply(cyl.circumference, cylOps, 1n, c),
  ];
}

const rows = fs.readFileSync(process.argv[2], "utf8").trim().split("\n");
let row = 0;
function check(expected) {
  assert.ok(row < rows.length, "missing CBQN rows");
  const observed = rows[row++].trim().split(/\s+/).map(x => {
    const n = Number(x.replaceAll("¯", "-"));
    assert.ok(Number.isSafeInteger(n), "non-exact CBQN field: " + x);
    return BigInt(n);
  });
  assert.deepEqual(observed, expected, "CBQN row " + row);
}

for (let b = -255n; b <= 255n; b++) {
  const d = cart.G(cartOps)(b), D = cart.Diagonal;
  const diag = [D.dt(d), D.dx(d), D.dy(d), D.dz(d)];
  const [p, n, z] = [x => x > 0n, x => x < 0n, x => x === 0n]
    .map(pred => BigInt(diag.filter(pred).length));
  const det = cart.determinant(cartOps)(d);
  assert.equal(E.det(b), det);
  check([...diag, det, p, n, z, p+n]);
}

const words = [];
for (let b = -5n; b <= 5n; b++) {
  const w = E.word(E.mag(b));
  assert.equal(E.decode16(w), E.det(b));
  words.push(w);
}
check(words);
assert.equal(E.word(6n), 0x49c0n);
assert.equal(E.decode16(E.word(6n)), 18880n);

for (const [l,a,b,c] of [...grid(5n,4), [32n,32n,32n,32n], [32n,32n,32n,0n]])
  check(cylinder(apply(cyl.metric,null,cylOps,l,a,b,c),a,b,c));
for (const [l,b,r] of [...grid(9n,3), [16n,16n,16n], [16n,16n,0n]]) {
  const d = apply(cyl.conformal,null,cylOps,l,b,r);
  const diag = C.diag;
  assert.deepEqual(apply(cyl.pullback,null,cylOps,apply(diag,l,b,b,1n),
                        apply(cyl["flat-cylindrical"],null,cylOps,b*r)), d);
  check(cylinder(d,b,b,b*r));
}
assert.equal(row, rows.length, "unexpected extra CBQN output");
console.log("PASS: 511 Cartesian, 11 signed words, 627 cylindrical, 731 conformal");
