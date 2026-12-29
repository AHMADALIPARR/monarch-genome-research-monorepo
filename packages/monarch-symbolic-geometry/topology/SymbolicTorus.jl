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

module SymbolicTorus
using LinearAlgebra, Statistics, DelimitedFiles

const CALIBRATION = joinpath(@__DIR__, "..", "..", "monarch-toroidal-cognition", "calibration")
include(joinpath(CALIBRATION, "lattice.jl"))
include(joinpath(CALIBRATION, "topology.jl"))
using .LatticeCalibration: calibrate, load_phase_csv
using .PersistentTopology: analyze

export gram, periodic_distance2, profile, exact_period, run_topology, metric_calibration

# Basis vectors are unit length in lattice coordinates, not fitted biology.
function gram(lattice::Symbol)
    lattice == :square && return [1//1 0//1; 0//1 1//1]
    lattice == :hex && return [1//1 1//2; 1//2 1//1]
    throw(ArgumentError("lattice must be square or hex"))
end

function periodic_distance2(a, b, side::Integer, lattice::Symbol)
    side >= 3 || throw(ArgumentError("side must be at least three"))
    g = gram(lattice)
    d = mod.(BigInt[a[1], a[2]] - BigInt[b[1], b[2]], side)
    # Any omitted shift has a component of magnitude >= side. The smallest
    # eigenvalue is >= 1/2; a coordinate-wise centered trial costs <= 3 side²/8.
    return minimum(begin
        v = d + BigInt[i,j] * side
        dot(v, g*v)
    end for i in -1:1 for j in -1:1)
end

# The prefix function returns the shortest repeating period with >=2 cycles.
# A partial terminal cycle is allowed; a finite match is not an attractor.
function exact_period(rows)
    isempty(rows) && return nothing
    prefix = zeros(Int, length(rows))
    for i in 2:length(rows)
        j = prefix[i-1]
        while j > 0 && rows[i] != rows[j+1]
            j = prefix[j]
        end
        prefix[i] = j + Int(rows[i] == rows[j+1])
    end
    period = length(rows) - prefix[end]
    return period <= length(rows) ÷ 2 ? period : nothing
end

function profile(x::AbstractMatrix, side::Integer, lattice::Symbol)
    side >= 3 || throw(ArgumentError("side must be at least three"))
    gram(lattice)
    rows, cols = size(x)
    rows > 0 && cols == big(side)^2 || throw(ArgumentError("expected nonempty samples × side² sites"))
    all(v -> v in (0,1), x) || throw(ArgumentError("activation must be binary and complete"))
    dirs = lattice == :square ? [(1,0),(0,1)] : [(1,0),(0,1),(1,-1)]
    idx(i,j) = 1 + mod(i,side) + side * mod(j,side)
    edges = [(idx(i,j),idx(i+di,j+dj)) for j in 0:side-1 for i in 0:side-1 for (di,dj) in dirs]
    active = vec(sum(Int.(x);dims=1))
    coactive = sum(count(((@view x[:,a]) .== 1) .& ((@view x[:,b]) .== 1)) for (a,b) in edges)
    return (density=sum(active)//length(x), edge_coactivity=coactive//(rows*length(edges)),
            edges=length(edges), period_samples=exact_period(collect(eachrow(x))))
end

# Euclidean persistent homology operates on activation-only columns.
# No wrapped coordinates or fitted metric are injected into Ripser.
run_topology(x, prefix; options...) = analyze(x, prefix; options...)
metric_calibration(file) = calibrate(load_phase_csv(file)...)

if abspath(PROGRAM_FILE) == @__FILE__
    if length(ARGS)==2 && ARGS[1]=="calibrate"
        for (k,v) in pairs(metric_calibration(ARGS[2]))
            println(k, "=", v)
        end
    elseif length(ARGS) in (4,5) && ARGS[1]=="profile"
        x = readdlm(ARGS[4], ',', Float64, '\n')
        stats = profile(x, parse(Int,ARGS[3]), Symbol(ARGS[2]))
        for (k,v) in pairs(stats)
            println(k, "=", v)
        end
        length(ARGS)==5 && run_topology(x, ARGS[5])
    else
        error("usage: SymbolicTorus.jl profile square|hex side activity.csv [ripser_prefix] | calibrate phase.csv")
    end
end
end
