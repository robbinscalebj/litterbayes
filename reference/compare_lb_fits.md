# Compare forms fit to one series by exact cross-validation

Refits each model once per left-out bag (`by = "bag"`, exact
leave-one-out) or per left-out retrieval date (`by = "date"`), with
[`brms::kfold()`](https://paulbuerkner.com/brms/reference/kfold.brmsfit.html),
and compares their expected log predictive density (elpd) with
[`loo::loo_compare()`](https://mc-stan.org/loo/reference/loo_compare.html).
The refits are exact, not the importance-sampling approximation of
`loo()`. `weight` holds stacking weights (Yao et al. 2018), for
[`average_over_forms()`](https://robbinscalebj.github.io/litterbayes/reference/average_over_forms.md)
or
[`brms::pp_average()`](https://paulbuerkner.com/brms/reference/pp_average.brmsfit.html).

## Usage

``` r
compare_lb_fits(..., by = c("bag", "date"))
```

## Arguments

- ...:

  Fits from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
  on the same data, named as you want them labelled, e.g.
  `pow = fit_pow, weibull = fit_weibull`.

- by:

  Leave out one `"bag"` at a time or one `"date"` (all bags retrieved
  that day).

## Value

A tibble with one row per fit, best first: `form`, `elpd_diff`,
`se_diff`, `elpd`, `se_elpd`, stacking `weight`, and with loo 2.9 or
later its `p_worse` and `diag_diff` (which flags comparisons on fewer
than 100 observations).

## References

Sivula, T., Magnusson, M., Matamoros, A. A., & Vehtari, A. (2025).
Uncertainty in Bayesian leave-one-out cross-validation based model
comparison. *Bayesian Analysis*.

Yao, Y., Vehtari, A., Simpson, D., & Gelman, A. (2018). Using stacking
to average Bayesian predictive distributions. *Bayesian Analysis*,
13(3), 917-1007.

## See also

Other model comparison:
[`average_over_forms()`](https://robbinscalebj.github.io/litterbayes/reference/average_over_forms.md)
