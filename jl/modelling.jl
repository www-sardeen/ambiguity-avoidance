import DataStructures
import LinearAlgebra
import TinOpener


# creates a model instance
function model_instance(pars, free_pars, hyperpars)
    # process matrix   
    T = [1.0 1.0 0.0 pars[:beta];
         0.0 1.0 0.0 0.0;
         0.0 0.0 1.0 1.0;
         0.0 0.0 0.0 1.0]

    # observation matrix
    Z = zeros(2, 4)
    Z[1,1] = 1.0
    Z[2,3] = 1.0

    # process noise
    Q = zeros(4, 4)
    Q[LinearAlgebra.diagind(Q)] = [pars[:σ2_z], pars[:σ2_s], pars[:σ2_H], pars[:σ2_u]]

    # observation noise
    H = [pars[:σ2_y]      pars[:ycorr] * sqrt(pars[:σ2_y]) * sqrt(pars[:σ2_yp]);
         pars[:ycorr] * sqrt(pars[:σ2_y]) * sqrt(pars[:σ2_yp])     pars[:σ2_yp]]

    # selection matrix
    R = LinearAlgebra.I(4)

    # initial variances
    invar = zeros(4, 4)
    invar[LinearAlgebra.diagind(invar)] = 10 .* ones(4)

    # return model
    return TinOpener.InvariantLinearGaussianSSM("state space model",
                                  hyperpars[:id],
                                  String.(free_pars),
                                  Z,
                                  T,
                                  R,
                                  H,
                                  Q,
                                  zeros(4),
                                  invar)
end


# prepare templates for model parameters
#
function make_model_templates(timeseries)
    null_model = TinOpener.ModelParameters(
                                           DataStructures.OrderedDict(
                                                                      :σ2_z => 0.0,
                                                                      :σ2_s => NaN,
                                                                      :σ2_H => 0.0,
                                                                      :σ2_u => NaN,
                                                                      :σ2_y => NaN,
                                                                      :σ2_yp => NaN,
                                                                      :ycorr => NaN,
                                                                      :beta => 0.0
                                                                     ),
                                           DataStructures.OrderedDict(
                                                                      :σ2_z => identity,
                                                                      :σ2_s => exp,
                                                                      :σ2_H => identity,
                                                                      :σ2_u => exp,
                                                                      :σ2_y => exp,
                                                                      :σ2_yp => exp,
                                                                      :ycorr => exp,
                                                                      :beta => identity
                                                                     ),
                                           DataStructures.OrderedDict(
                                                                      :id => "null",
                                                                      :nt => length(timeseries),
                                                                      :y0 => timeseries[1][1],
                                                                      :yp0 => timeseries[1][2]
                                                                     )
                                          )

    coupled_model = TinOpener.ModelParameters(
                                              DataStructures.OrderedDict(
                                                                         :σ2_z => 0.0,
                                                                         :σ2_s => NaN,
                                                                         :σ2_H => 0.0,
                                                                         :σ2_u => NaN,
                                                                         :σ2_y => NaN,
                                                                         :σ2_yp => NaN,
                                                                         :ycorr => NaN,
                                                                         :beta => NaN
                                                                        ),
                                              DataStructures.OrderedDict(
                                                                         :σ2_z => identity,
                                                                         :σ2_s => exp,
                                                                         :σ2_H => identity,
                                                                         :σ2_u => exp,
                                                                         :σ2_y => exp,
                                                                         :σ2_yp => exp,
                                                                         :ycorr => exp,
                                                                         :beta => identity
                                                                        ),
                                              DataStructures.OrderedDict(
                                                                         :id => "coupled",
                                                                         :nt => length(timeseries),
                                                                         :y0 => timeseries[1][1],
                                                                         :yp0 => timeseries[1][2]
                                                                        )
                                             )

    return (null = null_model, coupled = coupled_model)
end
