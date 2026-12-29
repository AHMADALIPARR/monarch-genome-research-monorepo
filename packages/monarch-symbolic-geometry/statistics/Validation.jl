# SPDX-License-Identifier: AGPL-3.0-only
module Validation

using Random, Statistics
export terminal_rate, precursor_contrast, iri_cv, recurrence_contrast,
       entropy_contrast, paired_effect, adjusted_holm, holdout,
       transition_evidence, randomized_fixture, run_fixture

# Windows are discrete half-open intervals of bins; each observation supplies exposure.
# A missing entry or exit means the entire bin contributes neither count nor exposure.
function terminal_rate(entries, exits; bin_seconds, fraction=0.1)
    length(entries) == length(exits) > 0 || throw(ArgumentError("bin count mismatch"))
    isfinite(bin_seconds) && bin_seconds > 0 && 0 < fraction <= 1 ||
        throw(ArgumentError("invalid time window"))
    all(x -> ismissing(x) || (x isa Integer && x >= 0), Iterators.flatten((entries, exits))) ||
        throw(ArgumentError("event counts must be nonnegative integers or missing"))
    n = length(entries)
    start = n - ceil(Int, fraction*n) + 1
    observed = [i for i in start:n if !ismissing(entries[i]) && !ismissing(exits[i])]
    isempty(observed) && return missing
    sum(Float64(entries[i])-Float64(exits[i]) for i in observed) /
        (length(observed)*bin_seconds)
end

function observed_difference(a, b)
    x, y = collect(skipmissing(a)), collect(skipmissing(b))
    all(isfinite, x) && all(isfinite, y) || throw(ArgumentError("nonfinite observation"))
    (isempty(x) || isempty(y)) && return missing
    mean(x) - mean(y)
end

# Binary records contain one slot per prespecified window, not one per event.
function precursor_contrast(precursor, reference)
    all(x -> ismissing(x) || x isa Bool, Iterators.flatten((precursor, reference))) ||
        throw(ArgumentError("expected binary symbol-presence records"))
    observed_difference(precursor, reference)
end

# Missing recurrence times invalidate this trial; removing them would fabricate longer IRIs.
function iri_cv(times)
    any(ismissing, times) && return missing
    all(isfinite, times) || throw(ArgumentError("nonfinite time"))
    length(times) < 3 && return missing
    intervals = diff(times)
    all(>(0), intervals) || throw(ArgumentError("times must strictly increase"))
    std(intervals) / mean(intervals)
end

function recurrence_contrast(high, low)
    h, l = iri_cv(high), iri_cv(low)
    any(ismissing, (h, l)) ? missing : h-l
end

# Consume precomputed entropy values to avoid a second symbol entropy implementation.
function entropy_contrast(vision, transition)
    all(x -> ismissing(x) || (isfinite(x) && x >= 0),
        Iterators.flatten((vision, transition))) ||
        throw(ArgumentError("invalid entropy"))
    observed_difference(vision, transition)
end

function holdout(rows; fraction=0.7)
    0 < fraction < 1 || throw(ArgumentError("invalid training fraction"))
    cut = floor(Int, fraction*length(rows))
    0 < cut < length(rows) || throw(ArgumentError("empty train/test split"))
    (train=rows[1:cut], test=rows[cut+1:end])
end

# Treat each input as one independent trial-level contrast. Null assumes the
# signs of the paired contrasts are exchangeable, not that time bins are i.i.d.
function paired_effect(effects; seed, draws=1999, alpha=0.05, alternative=:greater)
    draws > 0 && 0 < alpha < 1 && alternative in (:greater,:less,:two_sided) ||
        throw(ArgumentError("invalid test settings"))
    x = Float64.(collect(skipmissing(effects)))
    all(isfinite, x) || throw(ArgumentError("nonfinite effect"))
    n = length(x)
    n >= 3 || return (n=n, omitted=length(effects)-n, effect=missing, ci=missing, p=missing)
    m = mean(x)
    score(y) = alternative === :greater ? y : alternative === :less ? -y : abs(y)
    rng = MersenneTwister(seed)
    count_extreme = 0
    boot = zeros(draws)
    for j in 1:draws
        perm = sum(rand(rng,Bool) ? value : -value for value in x) / n
        count_extreme += score(perm) >= score(m)
        boot[j] = mean(x[rand(rng, 1:n, n)])
    end
    (n=n, omitted=length(effects)-n, effect=m,
     ci=quantile(boot, [alpha/2, 1-alpha/2]), p=(count_extreme+1)/(draws+1))
end

# Use the full preregistered family size, treating unavailable tests as p=1
# for multiplicity, while leaving those result slots missing.
function adjusted_holm(pvalues)
    all(p -> ismissing(p) || (isfinite(p) && 0 <= p <= 1), pvalues) ||
        throw(ArgumentError("invalid p value"))
    order = sortperm(coalesce.(pvalues, 1.0))
    out = Vector{Union{Missing,Float64}}(missing, length(order))
    best = 0.0
    for (rank, i) in enumerate(order)
        ismissing(pvalues[i]) && continue
        best = max(best, min(1, (length(order)-rank+1)*pvalues[i]))
        out[i] = best
    end
    out
end

# A missing or incomplete observed context is excluded from the conditional
# comparison, but not from the symbol-level comparison. Finite agreement cannot
# prove determinism, and residual differences cannot prove intrinsic randomness.
function transition_evidence(rows)
    symbol_outputs = Dict{String,Set{String}}()
    context_outputs = Dict{Tuple{String,String},Set{String}}()
    context_counts = Dict{Tuple{String,String},Int}()
    missing_transitions, missing_contexts = 0, 0
    for (symbol, context, output) in rows
        if ismissing(symbol) || ismissing(output)
            missing_transitions += 1
            continue
        end
        push!(get!(Set{String}, symbol_outputs, symbol), output)
        if ismissing(context)
            missing_contexts += 1
        else
            key = (symbol, context)
            push!(get!(Set{String}, context_outputs, key), output)
            context_counts[key] = get(context_counts, key, 0)+1
        end
    end
    variable = sort!([s for (s, out) in symbol_outputs if length(out) > 1])
    residual = sort!([k for (k, out) in context_outputs if length(out) > 1])
    repeated = count(>=(2), values(context_counts))
    classification = !isempty(residual) ? :residual_variability :
        isempty(variable) || repeated == 0 || missing_contexts > 0 || missing_transitions > 0 ?
        :insufficient_observations : :compatible_with_context_dependence
    (classification=classification, variable_symbols=variable, residual_contexts=residual,
     repeated_contexts=repeated, omitted_transitions=missing_transitions,
     omitted_contexts=missing_contexts, intrinsic_stochasticity=:not_identified,
     hidden_state_dependence=:not_excluded)
end

function randomized_fixture(seed; n=80)
    rng = MersenneTwister(seed)
    rows = map(1:n) do i
        entries, exits = rand(rng, 0:2, 30), rand(rng, 0:2, 30)
        exits[end-2:end] .+= 4
        high = cumsum(vcat(0.0, 0.05 .+ rand(rng, 5), 9 + rand(rng)))
        low = cumsum(vcat(0.0, 0.8 .+ 0.4 .* rand(rng, 6)))
        precursor = rand(rng, 16) .< 0.8
        reference = rand(rng, 16) .< 0.15
        vision = 1.2 .+ 0.4 .* rand(rng, 20)
        transition = 0.2 .+ 0.4 .* rand(rng, 20)
        (collapse=terminal_rate(entries,exits;bin_seconds=0.5),
         precursor=i%11==0 ? missing : precursor_contrast(precursor,reference),
         burst=recurrence_contrast(high,low),
         entropy=entropy_contrast(vision,transition))
    end
    # Matched synthetic controls have exchangeable labels by construction.
    controls = [map(value -> rand(rng,Bool) ? value : -value, row) for row in rows]
    contextual = [("seed", i%2==0 ? "east" : "west", i%2==0 ? "echo" : "halt")
                  for i in 1:n]
    stochastic = [("seed", "east", rand(rng,Bool) ? "echo" : "halt") for _ in 1:n]
    (rows=rows, controls=controls, contextual=contextual, stochastic=stochastic)
end

function run_fixture(seed=202212)
    samples = randomized_fixture(seed)
    function run(rows)
        held = holdout(rows)
        names = keys(first(held.test))
        results = [paired_effect([getproperty(x,k) for x in held.test];
                    seed=seed+i, alternative=k===:collapse ? :less : :greater)
                   for (i,k) in enumerate(names)]
        p = adjusted_holm([r.p for r in results])
        (train=length(held.train), held=length(held.test),
         results=NamedTuple{names}(Tuple(merge(r,(holm=q,reject=q<0.05))
                                        for (r,q) in zip(results,p))))
    end
    (observed=run(samples.rows), control=run(samples.controls),
     contextual=transition_evidence(samples.contextual),
     stochastic=transition_evidence(samples.stochastic))
end

end
