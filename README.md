# ambiguity-avoidance

Code for Kauhanen, Galjer & Zehentner, "English dative alternation: Diachronic evidence for ambiguity avoidance"


## Requirements

- Julia 1.12.6 installed via [juliaup](https://github.com/julialang/juliaup)
- R with package lme4
- pandoc
- xelatex
- [just](https://github.com/casey/just)


## Contents

| file/dir  | description |
| --------- | --------- |
| `data/` | prepared (anonymized) data |
| `jl/` | Julia scripts |
| `output/` | Output of data analysis |
| `results/` | Outcomes of compute-intensive routines |
| `typst-rev/` | Typst synchronization folder |
| `typst-sm/` | Typst synchronization folder for supplement |
| `.gitignore` | git ignore rules |
| `justfile` | file containing just recipes for streamlining workflows |
| `README.md` | this file |


## To install dependencies

```
just deps
```


## To run the statistical analyses

```
just analyse
```

This should take a couple of minutes to run.

The analysis code is in `jl/datives.jmd` and in the files included
therein.


## To run the surrogate test and smoothing kernel parameter sweep

The above analysis code depends on the surrogate and sweep results stored in folder `results/`. These can be regenerated if so desired by running:

```
just surrogate
just sweep
```

**N.B. These computations are resource-intensive.** Expect a wall-clock runtime on the order of a day or two.

Exact numerical replication is not to be expected, as the sweeps are
parallelized over several processor cores.




