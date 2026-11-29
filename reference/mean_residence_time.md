# Mean residence time

The average time a unit of initial mass stays in the litter, in days:
\$\$\mathrm{MRT} = \int_0^\infty M(t)\\ dt\$\$ With `method = "closed"`
the form's closed form is used where one exists (e.g. \\1/k\\ for
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
\\\beta\\\Gamma(1 + 1/\alpha)\\ for
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md));
otherwise, or with `"numeric"`, the integral is computed with
[`stats::integrate()`](https://rdrr.io/r/stats/integrate.html). Forms
whose mass levels off above zero
([`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md))
have an infinite residence time.

## Usage

``` r
mean_residence_time(fit, method = c("closed", "numeric"), ndraws = NULL)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- method:

  `"closed"` (default) or `"numeric"`.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, the group column for paired forms,
`mean_residence_time` and `method`.

## See also

Other derived quantities:
[`k_apparent()`](https://robbinscalebj.github.io/litterbayes/reference/k_apparent.md),
[`k_average()`](https://robbinscalebj.github.io/litterbayes/reference/k_average.md),
[`predict_mass()`](https://robbinscalebj.github.io/litterbayes/reference/predict_mass.md),
[`teabag_index()`](https://robbinscalebj.github.io/litterbayes/reference/teabag_index.md),
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md)
