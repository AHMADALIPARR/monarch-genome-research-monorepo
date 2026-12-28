# Orch-OR: finite mass-branch benchmark

Run `make check-orch-or` from the repository root with CBQN (`BQN`) and Agda 2.9.0 on PATH. Set `CBQN` or `AGDA` to override their executable paths. This benchmark does not infer a tubulin conformation, in-vivo coherence, or consciousness.

## Model

Let Δρ = ρ_A − ρ_B and use E_G = (G/2) ∫∫ Δρ(x)Δρ(y)/|x−y| dx dy. Each branch is a sum of spherical Gaussian mass densities of equal width σ (standard deviation along one axis). For two Gaussians at separation r, the interaction kernel is Q(r) = erf(r/(2σ))/r, with Q(0) = 1/(√π σ). For one mass m displaced by d, E_G = G m² [Q(0) − Q(d)]. The program evaluates Q by Simpson quadrature; it uses 1/r when r/(2σ) ≥ 8 and integrates the difference directly in the one-site check to avoid cancellation at small d.

The kernel accepts masses in daltons, distances and σ in nm, and returns joules. For a bundle, pass two n×4 tables with rows `[mass, x, y, z]` and matching ordered mass columns. The code evaluates all positive and negative cross terms, not an assumed N² law. As with other binary64 sums of signed terms, a bundle result close to zero can lose relative accuracy. The replay is a bounded benchmark, not a converged model of a microtubule.

## Reference cases

Synthetic Gaussian mass: 110,000 Da, σ = 1 nm.

| Displacement | E_G (J) | ℏ/E_G |
| --- | ---: | ---: |
| 0 nm | 0 | No DP reduction in this model |
| 1 nm | 9.7290 × 10⁻⁴⁷ | ~34,348 years |
| 2 nm | 3.1808 × 10⁻⁴⁶ | ~10,506 years |

The replay also sweeps widths and displacements, and compares 1, 2 and 7 sites on a synthetic hexagonal patch. At 25 nm spacing and 1 nm axial displacement, the seven-site energy is about 7.02 times the single-site value at σ = 1 nm and 19.29 times at σ = 10 nm. Repeating a co-located pair gives a separate, exact-model N² control.

[CollapseInvariant.agda](agda/CollapseInvariant.agda) proves branch-swap invariance and identical-branch zero energy for a finite weighted sum under explicit scalar laws. It also proves a rate-split ambiguity: when contrast depends only on Γ_env + Γ_DP, observing that sum alone cannot attribute the loss. The [CBQN replay](cbqn/replay.bqn) checks numerical reference values, translations, branch swaps, cross-term controls, and contrast ambiguity. The quadrature itself is not Agda-verified.

## Experimental boundary

The heuristic rate Γ_DP = E_G/ℏ is modeled separately from an independently estimated environmental rate; an exponential contrast law with additive rates is an assumption, not a uniquely identifying signature of collapse. GQC is not added as a fitted multiplier. It would need to predict a separately testable change to the mass branches, the kernel, or the environmental rate.

[Hameroff and Penrose](https://doi.org/10.1016/j.plrev.2013.08.002) lay out the Orch-OR hypothesis. [Gran Sasso](https://www.nature.com/articles/s41567-020-1008-4) constrains a particular stochastic DP dynamics and its short-distance cutoff, not all proposed collapse mechanisms. The [UV fluorescence](https://doi.org/10.1021/acs.jpcb.3c07936) and [rat righting-reflex](https://www.eneuro.org/content/11/8/ENEURO.0291-24.2024) results are distinct observations; neither measures mass-superposition collapse.
