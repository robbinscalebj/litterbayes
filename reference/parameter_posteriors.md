# Posterior draws of the parameters

One row per posterior draw, with parameters under their own names (`k`,
`alpha`, `m0`, ...) instead of brms's (`b_k_Intercept`).

## Usage

``` r
parameter_posteriors(fit, ndraws = NULL)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- ndraws:

  Number of draws to keep, evenly spaced through the posterior, at most
  all of them. The same `ndraws` always picks the same draws, so results
  from different functions can be joined by `draw`. `NULL` keeps all.

## Value

A tibble with a `draw` column and one column per parameter.

## See also

Other fitting:
[`check_lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/check_lb_fit.md),
[`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md),
[`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md),
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
