# Average a derived quantity over forms

Pools one derived quantity (e.g. half-life) computed from several forms,
taking from each form a share of its draws equal to its weight, as
[`brms::posterior_average()`](https://paulbuerkner.com/brms/reference/posterior_average.brmsfit.html)
does for parameters.

## Usage

``` r
average_over_forms(..., weights)
```

## Arguments

- ...:

  Results of one derived-quantity function, one per form, named as in
  `weights`, e.g. `pow = half_life_pow, weibull = half_life_weibull`.

- weights:

  Named weights summing to 1, e.g. from
  [`compare_lb_fits()`](https://robbinscalebj.github.io/litterbayes/reference/compare_lb_fits.md):
  `tibble::deframe(comparison[c("form", "weight")])`.

## Value

The inputs' rows for the kept draws, with a `form` column.

## See also

Other model comparison:
[`compare_lb_fits()`](https://robbinscalebj.github.io/litterbayes/reference/compare_lb_fits.md)
