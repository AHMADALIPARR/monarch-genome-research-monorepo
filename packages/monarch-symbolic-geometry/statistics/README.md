# Symbolic validation protocols

Run `julia --startup-file=no runtests.jl` (Julia 1.10+, standard library only). The input API accepts independent trial-level contrasts; adjacent time bins are not independent trials.

| Registry hypothesis | Testable refinement (not the original definition) |
| --- | --- |
| H_COLLAPSE | Negative mean terminal net event rate. The final ceil(10% of bins) is fixed in advance; both counts must be observed for a bin to contribute exposure. |
| H_PRECURSOR | A prespecified symbol's binary presence fraction is higher in matched precursor windows than in reference windows. Include every prespecified symbol contrast in the Holm family. |
| H_BURST | Higher sample CV of inter-recurrence intervals for preregistered high- vs low-centrality groups. At least three verified timestamps required per track. A mean group contrast is different from testing CV > 1. |
| H_ENTROPY | Mean paired difference in precomputed, consistently based entropy between labeled vision and transition windows. |
| H_NONDET | Inspect variation at the symbol level and at the (symbol, observed context) level. Residual variation alone does not distinguish hidden state from intrinsic randomness. |

The default synthetic run uses seed 202212, 80 trials, a chronological 56/24 development/evaluation split, 1,999 sign-flip draws and 1,999 trial bootstrap draws per contrast. The evaluation partition is not used for parameter selection. Matched randomized controls assign the contrast sign independently. The synthetic transition records separately exercise hidden-context dependence and a known seeded stochastic generator. For the latter, the recorded observations alone still do not identify intrinsic randomness.

Effects are mean trial differences in the original units; confidence intervals are descriptive, two-sided percentile bootstrap intervals. Sign-flip inference assumes independent trials and symmetry of paired differences under the null. P-values use the plus-one Monte Carlo correction. The four quantitative tests form one Holm-adjusted family at 0.05. Missing trials are counted and excluded; an unavailable family member still contributes to multiplicity. None of these controls supports biological or narrative conclusions. Not rejecting a null does not establish it is true.
