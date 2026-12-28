# Finite graph Laplacian

[GraphLaplacian.agda](agda/GraphLaplacian.agda) models each undirected edge by one stored orientation: inject the endpoint difference at one vertex and its negative at the other.

| Checked result | Assumptions |
| --- | --- |
| Internal flux cancels | Finite edge list and additive laws. |
| The quadratic form is a sum of squared edge differences | Stated ring laws; ordered scalar laws give nonnegativity. |
| The kernel consists exactly of constant fields | Connected graph for the forward direction; ordered scalar laws. |
| A nonconstant field gives both signs of the Laplacian | Connected graph and decidable sign under the stated order laws. |

Run from this directory with Agda 2.9.0:

```sh
agda --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/GraphLaplacian.agda
```

The result applies to finite undirected graphs, including triangular-lattice bundle models. It does not establish a continuum limit, equally spaced mode frequencies, or a physical bundle mechanism.
