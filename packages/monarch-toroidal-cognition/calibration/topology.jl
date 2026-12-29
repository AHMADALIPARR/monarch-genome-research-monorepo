# SPDX-License-Identifier: AGPL-3.0-only
module PersistentTopology
using LinearAlgebra, Statistics, Random, DelimitedFiles
export preprocess, shifted_control, barcode, parse_barcode, betti, analyze

function preprocess(X; components=6, cap=256)
    size(X,1)>=10 && size(X,2)>=2 || error("need >=10 rows and >=2 features")
    all(isfinite,X) || error("non-finite activity")
    cap>=10 && components>=2 || error("invalid PCA/cap")
    sigma=vec(std(X;dims=1))
    keep=findall(>(0),sigma)
    length(keep)>=2 || error("insufficient nonconstant features")
    A=(X[:,keep].-mean(X[:,keep];dims=1))./reshape(sigma[keep],1,:)
    F=svd(A;full=false)
    d=min(components,length(F.S))
    F.S[d]>eps(Float64)*F.S[1]*max(size(A)...) ||
        error("requested PCA components exceed numerical rank; reduce components")
    Z=F.U[:,1:d]*Diagonal(F.S[1:d])
    ids=round.(Int,range(1,size(Z,1);length=min(cap,size(Z,1))))
    return Z[ids,:]
end

# Each cell is shifted independently; its marginal and circular temporal
# autocorrelation are preserved while population synchrony is disrupted.
function shifted_control(X,seed)
    rng=MersenneTwister(seed)
    C=similar(X)
    for j in axes(X,2)
        C[:,j]=circshift(X[:,j],rand(rng,0:size(X,1)-1))
    end
    return C
end

function parse_barcode(raw)
    result=[Tuple{Float64,Float64}[] for _ in 0:2]
    seen=falses(3)
    dim=-1
    for line in split(raw,'\n')
        h=match(r"^\s*persistence intervals in dim (\d+):",line)
        if h!==nothing
            dim=parse(Int,h.captures[1])
            0<=dim<=2 || error("unexpected persistence dimension")
            seen[dim+1]=true
            continue
        end
        if startswith(strip(line),"[")
            m=match(r"^\s*\[\s*([^,]+),\s*([^\)]*)\)\s*$",line)
            m===nothing && error("unrecognized Ripser interval: "*line)
            dim>=0 || error("interval without dimension")
            b=parse(Float64,strip(m.captures[1]))
            s=strip(m.captures[2])
            e=isempty(s) || lowercase(s) in ("inf","infinity") ? Inf : parse(Float64,s)
            isfinite(b) && 0<=b<=e || error("invalid interval")
            push!(result[dim+1],(b,e))
        end
    end
    all(seen) || error("Ripser did not report every requested dimension")
    return result
end

function barcode(Z; executable=get(ENV,"RIPSER","ripser"))
    all(isfinite,Z) || error("non-finite point cloud")
    size(Z,1)>=2 && size(Z,2)>=1 || error("empty point cloud")
    raw=mktempdir() do dir
        path=joinpath(dir,"cloud.csv")
        writedlm(path,Z,',')
        read(Cmd([executable,"--format","point-cloud","--dim","2",path]),String)
    end
    return parse_barcode(raw),raw
end

betti(D,epsilon)= [count(p->p[1]<=epsilon<p[2],bars) for bars in D]

function save_bars(prefix,D,raw)
    write(prefix*".ripser.txt",raw)
    open(prefix*".intervals.csv","w") do io
        println(io,"dimension,birth,death")
        for (d,bars) in enumerate(D), (b,e) in bars
            println(io,d-1,",",b,",",e)
        end
    end
end

function analyze(X,prefix; components=6,cap=256,seed=2022,controls=10,
                 executable=get(ENV,"RIPSER","ripser"))
    controls>=1 || error("at least one control required")
    Z=preprocess(X;components,cap)
    D,raw=barcode(Z;executable)
    save_bars(prefix*".observed",D,raw)
    for i in 1:controls
        C=preprocess(shifted_control(X,seed+i-1);components,cap)
        B,raw=barcode(C;executable)
        save_bars(prefix*".control-"*string(i),B,raw)
    end
    open(prefix*".parameters.txt","w") do io
        println(io,"rows=",size(X,1),"\nfeatures=",size(X,2),
            "\npoints=",size(Z,1),"\ncomponents=",size(Z,2),
            "\nseed=",seed,"\ncontrols=",controls,"\ncoefficient_field=2",
            "\nsampling=even_time_indices\npca=standardized_activity")
    end
    return D
end

end

if abspath(PROGRAM_FILE)==@__FILE__
    using .PersistentTopology
    using DelimitedFiles
    length(ARGS) in (2,3,4,5) ||
        error("usage: julia topology.jl activity.csv output_prefix [components] [cap] [controls]")
    X=readdlm(ARGS[1],',',Float64,'\n')
    d=length(ARGS)>=3 ? parse(Int,ARGS[3]) : 6
    cap=length(ARGS)>=4 ? parse(Int,ARGS[4]) : 256
    controls=length(ARGS)>=5 ? parse(Int,ARGS[5]) : 10
    analyze(X,ARGS[2];components=d,cap,controls)
end
