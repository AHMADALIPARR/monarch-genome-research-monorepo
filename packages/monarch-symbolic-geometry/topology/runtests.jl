# ========================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
#
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
#
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
#
# Ignorantia juris non excusat.
# ========================================================================

using Test
include("SymbolicTorus.jl")
using .SymbolicTorus
@testset "Periodic symbolic lattice" begin
    @test gram(:square)[1,2] == 0
    @test gram(:hex)[1,2] == 1//2
    @test periodic_distance2((0,0),(4,0),5,:square) == 1
    @test periodic_distance2((0,0),(4,4),5,:hex) == 3
    @test periodic_distance2((0,0),(4,1),5,:hex) == 1
    @test periodic_distance2((0,0),(1,1),5,:square) == 2
    @test periodic_distance2((100,-99),(2,4),5,:hex) ==
          periodic_distance2((0,1),(2,4),5,:hex)
    @test periodic_distance2((0,0),(typemax(Int),0),5,:hex) == 4
    x = repeat([ones(Int,1,9); zeros(Int,1,9)], 3, 1)
    @test profile(x,3,:square) == (density=1//2,edge_coactivity=1//2,edges=18,period_samples=2)
    @test profile(x,3,:hex).edges == 27
    x[2,1] = 1
    @test profile(x,3,:square).edge_coactivity == 1//2
    @test exact_period([1,2,1,2,1]) == 2
    @test isnothing(exact_period([1,2,3,1,2]))
    @test_throws ArgumentError profile(fill(NaN,6,9),3,:hex)
    @test_throws ArgumentError profile(zeros(3,8),3,:square)
end

using Random
@testset "Activation-only Ripser integration" begin
    mktempdir() do work
        prefix = joinpath(work, "symbolic")
        samples = rand(MersenneTwister(4029), 0:1, 80, 9)
        bars = run_topology(samples, prefix; components=6, cap=30, controls=1)
        @test length(bars) == 3
        @test !isempty(bars[1])
        @test isfile(prefix*".observed.intervals.csv")
        @test isfile(prefix*".control-1.intervals.csv")
        @test occursin("features=9", read(prefix*".parameters.txt", String))
    end
end
