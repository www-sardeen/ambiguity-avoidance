import TinOpener

using CSV, DataFrames


include("paradigm_entropy.jl")
include("prep_ts.jl")
include("modelling.jl")


# constants
#
MEDIAN_TIME_DISTANCE = 5.0
TIMERANGE = 362
LSCALE = 1.5
ALPHA = 0.5
N_CONV = 10
MAX_TRIES = 100
HWINDOW = 0.0


# carry out one surrogate test
#
function surrogate_test(data; n_conv = N_CONV, max_tries = MAX_TRIES, verbose = false)
    res = nothing
    s_coupledresult = nothing

    s_timeseries, _, _, _ = prep_ts(data, MEDIAN_TIME_DISTANCE, TIMERANGE, LSCALE; α = ALPHA, squish_entropy = true, shuffle_entropy = true)

    null_model, coupled_model = make_model_templates(s_timeseries)

if verbose
    println("working on a rep... ($(myid()))")
end

s_nullresult = nothing
s_coupledresult = nothing
res = nothing

    try
        s_nullresult = TinOpener.fit_kalman(
                                         u -> TinOpener.prepare_model(null_model, u, model_instance),
                                         s_timeseries,
                                         TinOpener.n_free_parameters(null_model);
                                         n_conv = n_conv,
                                         max_tries = max_tries,
                                         very_verbose = false,
                                         verbose = false,
                                         u0 = nothing)

        s_coupledresult = TinOpener.fit_kalman(
                                            u -> TinOpener.prepare_model(coupled_model, u, model_instance),
                                            s_timeseries,
                                            TinOpener.n_free_parameters(coupled_model);
                                            n_conv = n_conv,
                                            max_tries = max_tries,
                                            very_verbose = false,
                                            verbose = false,
                                            u0 = nothing)

        res = TinOpener.lrtest(s_nullresult, s_coupledresult)

if verbose
	println("SUCCESS! ($(myid()))")
end
    catch e
        #@show e
if verbose
	println("f a i l u r e ($(myid()))")
end
    end

    return (null = s_nullresult, coupled = s_coupledresult, lrt = res)
end


