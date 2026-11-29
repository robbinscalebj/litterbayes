# Check a fit's sampling and prior sensitivity

Sampler and convergence diagnostics for one fit, as one row.

## Usage

``` r
check_lb_fit(fit, prior_sensitivity = FALSE)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- prior_sensitivity:

  Also check prior sensitivity? Needs priorsense.

## Value

A one-row tibble: `divergences`, `max_treedepth_hits`, `max_rhat`,
`min_ess_bulk` and `min_ess_tail`. With `prior_sensitivity = TRUE`, also
`sensitivity_flags`, the flagged quantities with their diagnoses, and
`sensitivity`, a list column holding priorsense's table.

## Details

With `prior_sensitivity = TRUE`, adds priorsense's power-scaling
sensitivity (Kallioinen et al. 2024) for each parameter and for the
half-life, mean residence time, and average decay rate between the first
and last retrievals, per group for paired forms. Derived quantities that
are missing or infinite for any draw are left out.

## References

Kallioinen, N., Paananen, T., Bürkner, P.-C., & Vehtari, A. (2024).
Detecting and diagnosing prior and likelihood sensitivity with
power-scaling. *Statistics and Computing*, 34, 57.

## See also

Other fitting:
[`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md),
[`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md),
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md),
[`parameter_posteriors()`](https://robbinscalebj.github.io/litterbayes/reference/parameter_posteriors.md)
