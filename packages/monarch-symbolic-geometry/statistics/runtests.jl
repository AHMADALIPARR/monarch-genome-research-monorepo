# SPDX-License-Identifier: AGPL-3.0-only
using Test
include("Validation.jl")
using .Validation

@testset "Statistics contracts" begin
    @test terminal_rate([0,0,1,3], [0,0,4,1]; bin_seconds=0.5, fraction=0.5) == -1
    @test terminal_rate([1,missing], [1,0]; bin_seconds=1) === missing
    @test_throws ArgumentError terminal_rate([-1], [0]; bin_seconds=1)
    @test precursor_contrast([true,missing,true], [false,false]) == 1
    @test entropy_contrast([2.,missing], [0.]) == 2
    @test entropy_contrast([missing], [0.]) === missing
    @test iri_cv([0,1,2,3]) == 0
    @test iri_cv([0,missing,2]) === missing
    @test_throws ArgumentError iri_cv([0,1,1])
    @test holdout(collect(1:10)) == (train=collect(1:7),test=collect(8:10))
    @test adjusted_holm([0.01,0.02,0.04,missing])[1:3] ≈ [0.04,0.06,0.08]
    @test adjusted_holm([0.01,0.02,0.04,missing])[4] === missing
    @test paired_effect([1.,1.,missing];seed=2).p === missing
    effect = paired_effect(fill(3.,12);seed=20,draws=199)
    @test effect.effect == 3 && effect.ci == [3.,3.] && effect.p < 0.05
    @test transition_evidence([("x",missing,"y")]).classification == :insufficient_observations
    @test transition_evidence([("x","c","y"),("x","c","z")]).classification == :residual_variability
end

@testset "Seeded synthetic hypothesis controls" begin
    r = run_fixture()
    @test isequal(r,run_fixture())
    @test r.observed.held == 24 && r.observed.train == 56
    @test all(x->x.reject,values(r.observed.results))
    @test !any(x->x.reject,values(r.control.results))
    @test r.observed.results.collapse.ci[2] < 0
    @test r.observed.results.precursor.omitted > 0
    @test r.contextual.variable_symbols == ["seed"]
    @test r.contextual.classification == :compatible_with_context_dependence
    @test r.stochastic.classification == :residual_variability
    @test r.stochastic.intrinsic_stochasticity == :not_identified
end

show(stdout,MIME("text/plain"),run_fixture())
println()
