# SPDX-License-Identifier: AGPL-3.0-only
using Test, LinearAlgebra, Random, Statistics
include("lattice.jl")
include("topology.jl")
using .LatticeCalibration, .PersistentTopology

@testset "Synthetic lattice; temporally held-out coordinates" begin
    rng=MersenneTwister(44)
    n=500
    P=cumsum(0.015*randn(rng,2,n);dims=2)
    B=[0.45 0.225; 0.0 0.45*sqrt(3)/2]
    T=wrapangle.(2pi*(B\P).+[0.2; -0.8])
    t=collect(1.0:n)
    R=calibrate(t,P,T)
    @test R.periods ≈ [0.45,0.45] atol=1e-10
    @test min(abs(R.angle_deg-60),abs(R.angle_deg-120)) < 1e-8
    @test R.area ≈ abs(det(B))
    @test R.free_rmse[2] < 1e-10
    @test R.hex_rmse[2] < 1e-10
    @test R.square_rmse[2] > 1e-3
    @test R.train_rows+R.test_rows==n
    U=[1 2;0 1]
    R2=calibrate(t,P,wrapangle.(U\T))
    @test R2.area ≈ R.area
    @test R2.periods ≈ R.periods
    # Held-out phases may change the score, never the fitted basis.
    T2=copy(T)
    T2[:,R.train_rows+1:end].+=0.7
    R3=calibrate(t,P,T2)
    @test R3.basis==R.basis
    @test R3.free_rmse[2]>0.1
    @test_throws ErrorException calibrate(reverse(t),P,T)
    @test_throws ErrorException calibrate(t,zeros(2,n),T)
end

@testset "Preprocessing and Ripser interval parser" begin
    raw="persistence intervals in dim 0:\n [0,0.2)\n [0, )\npersistence intervals in dim 1:\n [0.3,0.9)\n [0.4,1.2)\npersistence intervals in dim 2:\n [0.5,0.8)\n"
    D=parse_barcode(raw)
    @test betti(D,0.6)==[1,2,1]
    @test betti(D,0.8)==[1,2,0]
    @test_throws ErrorException parse_barcode("no intervals")
    X=randn(MersenneTwister(5),100,4)
    C=shifted_control(X,2022)
    @test C==shifted_control(X,2022)
    @test C!=X
    @test all(sort(C[:,j])==sort(X[:,j]) for j in 1:4)
    @test size(preprocess(X;components=3,cap=50))==(50,3)
end

@testset "Native Ripser: synthetic product torus versus plane" begin
    # 10x10 Clifford torus in R^4, no PCA or forced topology.
    # 0.95 lies above the grid diagonal and below two-step neighbors.
    angles=2pi*(0:9)/10
    X=reduce(vcat,[reshape([cos(u),sin(u),cos(v),sin(v)],1,4)
                   for u in angles for v in angles])
    D,_=barcode(X)
    @test betti(D,0.95)==[1,2,1]
    P=reduce(vcat,[reshape([i/5,j/5],1,2) for i in 0:9 for j in 0:9])
    E,_=barcode(P)
    @test betti(E,0.29)==[1,0,0]
end
