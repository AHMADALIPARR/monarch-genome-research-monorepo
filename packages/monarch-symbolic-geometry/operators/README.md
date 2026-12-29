# Symbol records and operator algebra

`SymbolId` is the identity key; a change to a drawing, context, or transformation history does not change that key. `canonicalRecord` emits a schema-tagged record with sorted sets/maps and an explicit field order. Coincident transformation timestamps preserve their trace order. Vertex order belongs to the drawing.

| Operator | Executable definition |
| --- | --- |
| NB-N001 | Exact co-active fraction for equally spaced observations; exact piecewise-constant integration over a covered window for irregular durations. Gaps and overlaps fail. This is measured co-activity, not physical resonance. |
| NB-N016 | `1 - cosine` for aligned, finite context vectors. Zero norms or unequal dimension fail. |
| NB-N007 | Typed directed `Transforms` edges, reachable vertices, cycle detection, longest path from a selected source, and endpoint-checked composition. Cyclic depth has no finite answer. |
| NB-N019 (`SYMBOL_ENTROPY`) | Shannon entropy from nonnegative counts, in bits or nats. Zero mass contributes zero; an empty distribution fails. Normalized entropy divides by the logarithm of the declared alphabet size; single-bin entropy is zero. Rolling windows are complete sample windows. Conditional and transition results are weighted by observed antecedent frequency. |
| NB-N019 (`SYMBOL_BOUNDARY`) | Internal/external boundary vertices and the crossing edges of a finite undirected neighbor graph; this is not a manifold boundary. |
| NB-N022 | Entry and exit are set differences at newer snapshot timestamps. A predecessor establishes the window's initial state; an end observation confirms coverage. Events in the half-open window are divided by its length in seconds. |
| NB-N008 / NB-N017 | No source-attributed implementation without the original operational definitions. |

Entropy and drift use binary64 where logarithms and norms are required. Time, integration, and event-rate arithmetic use exact rational numbers. The general-purpose symbol operators do not change the separate synthetic torus histogram, fixed two-node Hermetic graph, or finite graph Laplacian implementations.

```sh
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
ghc -O2 -Wall -Wextra -Werror -outputdir "$build" -i. \
    -o "$build/check-operators" CheckOperators.hs
"$build/check-operators"
```
