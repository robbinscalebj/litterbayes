# Installing brms and a Stan backend

litterbayes fits its models with brms, and brms hands each model to a
Stan backend for sampling. You need one of two setups. Both give the
same kind of fit object, so everything after
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
works the same way.

## Option 1: rstan (CRAN, the default)

``` r

install.packages("brms")
```

This also installs rstan. rstan compiles each model to C++ before
sampling, so it needs a C++ toolchain:

- Windows: Rtools matching your version of R
- macOS: the Xcode command line tools (`xcode-select --install` in a
  terminal)
- Linux: a C++ compiler, e.g. the `build-essential` package

The [RStan Getting
Started](https://github.com/stan-dev/rstan/wiki/RStan-Getting-Started)
guide walks through each system. To check that compiling works:

``` r

example(stan_model, package = "rstan", run.dontrun = TRUE)
```

Compiling takes about a minute per model structure. litterbayes compiles
each structure once per machine and reuses it, so later fits skip that
step.

## Option 2: stanli (no compiler)

[stanli](https://github.com/seantalts/stanli) runs Stan models without
compiling them. In general terms, that means:

- no C++ toolchain to install
- no compile wait, so the first fit starts right away
- quick fits for small models like these, which adds up when fitting
  many series

stanli is newer than rstan and isn’t on CRAN. brms supports it from
version 2.23.2; until that version is on CRAN, install the development
version of brms:

``` r

install.packages("remotes")
remotes::install_github("paul-buerkner/brms")

install.packages(
  "stanli",
  repos = c("https://seantalts.r-universe.dev", "https://cloud.r-project.org")
)
stanli::stanli_install() # downloads the prebuilt runtime, once
```

rstan is still installed as a brms dependency, but you don’t need a C++
toolchain. Choose stanli for one fit, or for every fit in the session:

``` r

fit <- lb_fit(bags, "1exp", backend = "stanli")

options(brms.backend = "stanli")
```

stanli ignores a few sampler settings that rstan accepts, and brms warns
when that happens.
