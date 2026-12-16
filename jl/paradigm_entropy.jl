import CategoricalArrays
import FreqTables
using Pipe


# return paradigm (form against meaning) table
#
function get_paradigm(x, y, current_time, window, α, data)
    #if levs == nothing
    #    levs = vcat(x, y) |> unique
    #end 

    # get list of forms
    sdata = subset(data, :mean_date => md -> abs.(md .- unique(current_time)) .<= window)
    levs = unique(vcat(sdata.form_AG, sdata.form_REC))

    # obtain raw frequencies of forms
    x = CategoricalArrays.categorical(x)
    CategoricalArrays.levels!(x, levs)

    y = CategoricalArrays.categorical(y)
    CategoricalArrays.levels!(y, levs)

    # produce frequency tables
    fx = FreqTables.freqtable(x)
    fy = FreqTables.freqtable(y)

    # join frequency table into a single contingency table
    freqs = hcat(fx, fy) 

    # additive smooth
    freqs = freqs .+ α

    # normalize
    freqs = freqs / sum(freqs)

    return freqs
end


# compute paradigm entropy
#
get_PE(x, y, t; window::Float64, α::Float64, data) = @pipe get_paradigm(x, y, t, window, α, data) |> repeat([TinOpener.conditional_entropy(_)], length(x))
