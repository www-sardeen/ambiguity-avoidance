import TinOpener

using CSV, DataFrames


include("paradigm_entropy.jl")
include("prep_ts.jl")
include("modelling.jl")


# read in data
#
data = CSV.read("../data/data-prepared.csv", DataFrame)
data.form_AG = String.(data.form_AG)
data.form_REC = String.(data.form_REC)


# constants
#
MEDIAN_TIME_DISTANCE = 5 
TIMERANGE = 362 
LSCALE = 1.5
ALPHA = 0.5 
N_CONV = 10
MAX_TRIES = 500
HWINDOW = 0.0


function obtain_one_fit(x)
    resolution = x[1]
    lengthscale = x[2]

    timeseries, _, _, _, _, _ = prep_ts(data, convert(Float64, resolution), TIMERANGE, lengthscale; α = ALPHA, squish_entropy = true, shuffle_entropy = false)

    null_model, coupled_model = make_model_templates(timeseries)

    nullresult = nothing
    coupledresult = nothing
    lrt = nothing

    try
        nullresult = TinOpener.fit_kalman(
                                          u -> TinOpener.prepare_model(null_model, u, model_instance),
                                          timeseries,
                                          TinOpener.n_free_parameters(null_model);
                                          n_conv = N_CONV,
                                          max_tries = MAX_TRIES,
                                          very_verbose = false,
                                          verbose = false,
                                          u0 = nothing)

        coupledresult = TinOpener.fit_kalman(
                                             u -> TinOpener.prepare_model(coupled_model, u, model_instance),
                                             timeseries,
                                             TinOpener.n_free_parameters(coupled_model);
                                             n_conv = N_CONV,
                                             max_tries = MAX_TRIES,
                                             very_verbose = false,
                                             verbose = false,
                                             u0 = nothing)

        lrt = TinOpener.lrtest(nullresult, coupledresult)
    catch e
    end

    return (coupled = coupledresult, lrt = lrt)
end
