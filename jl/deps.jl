using Pkg
Pkg.activate(".")
Pkg.instantiate()

using RCall

R"install.packages('lme4')"
