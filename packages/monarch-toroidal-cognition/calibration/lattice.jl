# SPDX-License-Identifier: AGPL-3.0-only
module LatticeCalibration
using LinearAlgebra, Statistics, DelimitedFiles
export calibrate, load_phase_csv, wrapangle

wrapangle(x::Real) = mod(x + pi, 2pi) - pi

function load_phase_csv(path)
    data, header = readdlm(path, ',', Float64, '\n'; header=true)
    vec(header) == ["t","x","y","theta1","theta2"] ||
        error("expected header t,x,y,theta1,theta2")
    all(isfinite, data) || error("non-finite recording")
    return data[:,1], permutedims(data[:,2:3]), permutedims(data[:,4:5])
end

# Reduce the physical period basis without changing its lattice.
# B_reduced = B * U, so angular coordinates transform by U^{-1}.
function reduce_basis(B)
    A = copy(B)
    U = Matrix{Int}(I,2,2)
    for _ in 1:100
        if norm(A[:,2]) < norm(A[:,1]) - 1e-12*norm(A[:,1])
            A = A[:,[2,1]]
            U = U[:,[2,1]]
        end
        q = round(Int, dot(A[:,1],A[:,2])/sum(abs2,A[:,1]))
        q == 0 && return A,U
        A[:,2] -= q*A[:,1]
        U[:,2] -= q*U[:,1]
    end
    error("lattice reduction did not converge")
end

function phase_error(B, P, T, k)
    pred = (2pi)*(B\P)
    offset = angle.(sum(cis.(T[:,1:k] - pred[:,1:k]); dims=2))
    residual = wrapangle.(T .- pred .- offset)
    return sqrt(mean(abs2, residual[:,1:k])),
           sqrt(mean(abs2, residual[:,k+1:end]))
end

# Closest scaled orthogonal transform of a specified lattice shape
# in Frobenius basis distance; the held-out phases are never fitted.
function constrained_basis(B, S)
    F = svd(B*S')
    R = F.U*F.Vt
    Q = R*S
    s = sum(B.*Q)/sum(abs2,Q)
    s > 0 || error("invalid constrained lattice scale")
    return s*Q
end

function calibrate(t, P, T; train_fraction=0.7, max_step=2.8)
    n = length(t)
    size(P)==size(T)==(2,n) || error("positions and phases must be 2 x N")
    n >= 20 || error("need at least 20 samples")
    all(isfinite,t) && all(isfinite,P) && all(isfinite,T) ||
        error("non-finite input")
    all(>(0),diff(t)) || error("timestamps must be strictly increasing")
    0 < train_fraction < 1 || error("invalid training fraction")
    0 < max_step < pi || error("invalid phase-step limit")
    k = floor(Int,n*train_fraction)
    10 <= k <= n-5 || error("insufficient samples in temporal split")
    X = diff(P[:,1:k];dims=2)
    Y = wrapangle.(diff(T[:,1:k];dims=2))
    maximum(abs,Y) <= max_step ||
        error("observed phase increment too large; inspect sampling/aliasing")
    rank(X)==2 || error("training displacement rank < 2")
    cond(X) < 1e8 || error("ill-conditioned displacement fit")
    M = transpose(transpose(X)\transpose(Y))
    rank(M)==2 && cond(M)<1e8 || error("non-invertible phase map")
    B0 = (2pi)*inv(M)
    B,U = reduce_basis(B0)
    abs(round(Int,det(U)))==1 || error("non-unimodular basis transform")
    Tr = wrapangle.(U\T)
    G = B'*B
    lengths = [norm(B[:,1]),norm(B[:,2])]
    theta = acosd(clamp(G[1,2]/prod(lengths),-1,1))
    square = constrained_basis(B, Matrix{Float64}(I,2,2))
    # Match the sign of the reduced basis inner product.
    hex = constrained_basis(B,[1.0 copysign(0.5,G[1,2]);0.0 sqrt(3)/2])
    return (basis=B, basis_transform=U, metric=G, periods=lengths,
        angle_deg=theta, orientation_deg=atand(B[2,1],B[1,1]),
        area=abs(det(B)), train_rows=k, test_rows=n-k,
        free_rmse=phase_error(B,P,Tr,k),
        square_rmse=phase_error(square,P,Tr,k),
        hex_rmse=phase_error(hex,P,Tr,k))
end

end

if abspath(PROGRAM_FILE)==@__FILE__
    using .LatticeCalibration
    length(ARGS)==1 || error("usage: julia lattice.jl phase.csv")
    result=calibrate(load_phase_csv(ARGS[1])...)
    for (key,value) in pairs(result)
        println(key,"=",value)
    end
end
