using Distributed
using Serialization, TranscodingStreams, CodecZlib

addprocs(12)

REPS = 1000

@everywhere using Random
@everywhere using ProgressMeter
@everywhere using CSV, DataFrames
@everywhere include("surrogate.jl")
@everywhere Random.seed!(myid())

@everywhere data = CSV.read("../data/data-prepared.csv", DataFrame)
@everywhere data.form_AG = String.(data.form_AG)
@everywhere data.form_REC = String.(data.form_REC)

surr_results = @showprogress dt=1 desc="Computing..." pmap(x -> surrogate_test(data), 1:REPS)

io_buffer = IOBuffer()
serialize(io_buffer, surr_results)
raw_bytes = take!(io_buffer)

open("../results/surrogate.bin", "w") do file
	write(file, transcode(GzipCompressor, raw_bytes))
end

serialize("test.jls", surr_results)
