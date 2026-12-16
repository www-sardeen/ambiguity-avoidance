using Distributed
using Serialization, TranscodingStreams, CodecZlib
import TinOpener

addprocs(12)

@everywhere using Random
@everywhere include("time_binnings.jl")
@everywhere Random.seed!(myid())

HOWMANY = 25

grid, result = TinOpener.mapply(obtain_one_fit,
                                (resolution = range(3.0, 6.0, 10),
                                 lengthscale = range(0.2, 2.0, HOWMANY)))

output = (grid = grid, result = result)

io_buffer = IOBuffer()
serialize(io_buffer, output)
raw_bytes = take!(io_buffer)

open("../results/timebinnings.bin", "w") do file
    write(file, transcode(GzipCompressor, raw_bytes))
end

