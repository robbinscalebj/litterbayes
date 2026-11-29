# Default priors for a form

The package's default priors as rows you can edit with dplyr and pass to
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md),
[`lb_prior_draws()`](https://robbinscalebj.github.io/litterbayes/reference/lb_prior_draws.md)
or
[`lb_simulate()`](https://robbinscalebj.github.io/litterbayes/reference/lb_simulate.md).
All defaults are defined in one table, in the package source file
`R/default-priors.R`.

## Usage

``` r
lb_default_priors(form, set = "weak")
```

## Arguments

- form:

  An `lb_form` or form id (see
  [`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md)).

- set:

  `"weak"` (default) or `"informative"`, where a form has one.

## Value

A tibble with columns `form`, `set`, `par`, `prior` and `note`.

## Details

Each `prior` is a brms prior string in Stan's parameterization, e.g.
`"lognormal(-5, 1.5)"` (mean and sd on the log scale) or
`"gamma(1, 0.2)"` (shape and rate). A prior is truncated at its
parameter's bounds, which come from the form. Prior values reach Stan as
data, so changing a value never recompiles a model; changing the
distribution does.

Every form also gets the shared rows: `sigma` (residual SD), `m0` (share
of starting mass left at day 0), and `tau` and `sf` (handling and field
error, used with `sigma = "split"`). Rows a model doesn't use are
ignored.

## See also

Other priors:
[`lb_handling_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_handling_priors.md),
[`lb_prior_draws()`](https://robbinscalebj.github.io/litterbayes/reference/lb_prior_draws.md),
[`lb_simulate()`](https://robbinscalebj.github.io/litterbayes/reference/lb_simulate.md)

## Examples

``` r
lb_default_priors("1exp")
#> # A tibble: 5 × 5
#>   form  set   par   prior              note                                     
#>   <chr> <chr> <chr> <chr>              <chr>                                    
#> 1 1exp  weak  k     lognormal(-5, 1.5) median 0.0067/d, half-life ~103 d; worki…
#> 2 all   all   sigma normal(0, 0.1)     residual SD, fraction of starting mass (…
#> 3 all   all   m0    normal(1, 0.05)    share of starting mass left at day 0, af…
#> 4 all   all   tau   normal(0, 0.05)    handling error as a fraction of the bag,…
#> 5 all   all   sf    normal(0, 0.1)     field residual SD after day 0, split err…

# A tighter prior on k
lb_default_priors("1exp") |>
  dplyr::mutate(prior = dplyr::if_else(par == "k", "lognormal(-5, 0.5)", prior))
#> # A tibble: 5 × 5
#>   form  set   par   prior              note                                     
#>   <chr> <chr> <chr> <chr>              <chr>                                    
#> 1 1exp  weak  k     lognormal(-5, 0.5) median 0.0067/d, half-life ~103 d; worki…
#> 2 all   all   sigma normal(0, 0.1)     residual SD, fraction of starting mass (…
#> 3 all   all   m0    normal(1, 0.05)    share of starting mass left at day 0, af…
#> 4 all   all   tau   normal(0, 0.05)    handling error as a fraction of the bag,…
#> 5 all   all   sf    normal(0, 0.1)     field residual SD after day 0, split err…
```
