# install dependencies
deps:
  cd jl; julia +1.12.6 --project=. deps.jl

# run surrogate test (COMPUTE-INTENSIVE!)
surrogate:
  cd jl; julia +1.12.6 --project=. make_surrogate.jl

# run sweep (COMPUTE-INTENSIVE!)
sweep:
  cd jl; julia +1.12.6 --project=. make_time_binnings.jl

# run the data analysis, except for the compute-intensive sanity checks
analyse:
  cd jl; julia +1.12.6 --project=. weave.jl
