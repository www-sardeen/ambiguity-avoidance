using DataFrames
import TinOpener


# prepare time series for application of state space models
#
function prep_ts(data::DataFrame, resolution::Float64, timerange::Int, lengthscale::Float64; α = 1.0, squish_entropy = true, shuffle_entropy = false)
    tpoints = convert.(Float64, 1:resolution:timerange)

    # kernel-smoothed averages for construction
    binned = @pipe data |> 
    TinOpener.bin_time(_, 1; bin_offset = 0.5, time_variable = :mean_date) |> TinOpener.binary_to_proportion(_, :construction, "PC"; α = α)
    ave = TinOpener.nadaraya_watson(convert.(Float64, binned.data.timebin), binned.data.value, tpoints, (x0, x) -> TinOpener.kernel_gaussian(x0, x; λ = lengthscale))

    # binned entropy
    binnedH = @pipe data |> TinOpener.bin_time(_, 1; bin_offset = 0.5, time_variable = :mean_date)
    binnedH.data = @pipe binnedH |> groupby(_.data, :timebin) |> DataFrames.transform(_, [:form_AG, :form_REC, :mean_date] => ((a,b,c) -> get_PE(a, b, c; window = HWINDOW, α = α, data = data)) => :H)
    binnedH = @pipe binnedH |> TinOpener.numeric_to_mean(_, :H)
    aveH = TinOpener.nadaraya_watson(convert.(Float64, binnedH.data.timebin), binnedH.data.value, tpoints, (x0, x) -> TinOpener.kernel_gaussian(x0, x; λ = lengthscale))

    if shuffle_entropy
        aveH = TinOpener.shuffle(aveH)
    end

    if squish_entropy
        return [[TinOpener.logit(ave[i]), TinOpener.logit(aveH[i])] for i in 1:length(ave)], tpoints, binned, binnedH, ave, aveH
    else
        return [[TinOpener.logit(ave[i]), aveH[i]] for i in 1:length(ave)], tpoints, binned, binnedH, ave, aveH
    end
end
