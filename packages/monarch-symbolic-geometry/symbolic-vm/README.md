# Symbolic Geometry VM

The [historical vocabulary](../metadata/metamine-vocabulary.tsv) is separate from the Monarch VM's
execution contract. The METAMINE source reference is
[`index.html`, commit `af9d25a`, lines 360–487](https://github.com/SNAPKITTYWEST/metamine/blob/af9d25a52e7397d398e539f66f0e9164b722a1a2/index.html#L360-L487).
That browser runtime starts at (0,0), counts Moore-neighbor mines for SEED, uses
zero as a stack fallback, scans ahead for GATE and then advances, and records
ruptures by revealing cells. It has no LISTEN execution case in that revision.
The decorative glyphs do not have execution branches. The inline runtime's
displayed seal is random hexadecimal text rather than a digest of the trace.
No upstream interpreter code is copied here.

## Monarch transition contract

`vm.hpp` defines an independent C++17 transition system. Load an immutable
`Board` with exactly one ORIGIN and construct a `Machine` with a fixed motion
direction and optional signed 64-bit input tape. The machine owns its program
and advances by one attempted instruction in `step()`. `run(fuel)` bounds
the number of attempts; a fuel stop is resumable. Terminal outcomes otherwise
are SEAL, no successor, stack underflow, exhausted input, and integer
overflow. Halt is absorbing. Arithmetic errors do not partially update the
stack. A failing instruction still reveals its own cell and is traced.

```text
Board + cursor + fixed direction
              |
              v
 opcode + neighborhood + stack + input tape
              |
              v
 next cursor / halt + stack + context + TRANSFORMS edge + trace event
```

Coordinates are zero-based and flattened row-major. Square von Neumann uses
E/S/W/N. Moore additionally uses NE/SW/SE/NW. Hex uses the first six offsets in
axial coordinates. Toroidal uses the four cardinal offsets, wrapping both
coordinates separately; neighborhoods remove duplicate cells and the center,
though a motion step may return to itself. Explicit directed graphs use
arbitrary nonnegative edge labels as directions, with at most one successor per
source and label. Neighborhoods are sets of different outgoing endpoints.

SEED pushes the number of neighboring RUPTURE cells; this is a geometric count,
not a physical resonance or the temporal SYMBOL_RESONANCE operator. LISTEN
reads a word; ECHO emits and pops a word. CUT computes the next stack word minus
the top word. GATE scans forward under the same direction and topology,
landing on the first RUPTURE or taking a normal step when none is found; the
scan stops at a repeated vertex. RUPTURE records the nonzero stack top and
reveals neighbors without mutating instruction cells or popping. An absent or
zero top produces no rupture. ORIGIN and the geometric markers have no stack or
program effects. They are traversed like VOID.

Each attempted instruction records its source, opcode, optional destination,
stack depth, I/O word, rupture word, and newly revealed vertices. The TRANSFORMS
edges are the ordered cursor moves. A canonical serialization, explicitly not
a proof, is checked against a full transition fixture. Its fields are ASCII
and locale-independent. The recorded I/O operations are literal signed words.

## Execute

```sh
tmp=$(mktemp -d)
c++ -std=c++17 -Wall -Wextra -Werror -O2 check.cpp -o "$tmp/sgvm"
"$tmp/sgvm"
"$tmp/sgvm" --trace | sha256sum
rm -rf "$tmp"
```

For a program file, compile `run.cpp` as `sgvm` and run
`sgvm ../fixtures/add.sg 0 6 17 25` from this directory. The trace contains
an ECHO of 42. Grid headers are `square|moore|hex|torus width height`, followed
by whitespace-separated glyphs in row-major order. A graph header is
`graph vertex_count arc_count`, then the vertex glyphs and arc triples
`from direction to`. The CLI exits 0 for SEAL, 1 for any other execution
outcome, and 2 for malformed input.
