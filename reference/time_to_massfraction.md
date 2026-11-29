# Time to reach a mass fraction

The day \\t_x\\ at which mass remaining falls to fraction \\x\\, solving
\\M(t_x) = x\\ for each draw; \\x = 0.5\\ gives the half-life. With
`method = "closed"` the form's closed-form solution is used where one
exists (e.g. \\t_x = -\ln(x)/k\\ for
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md));
otherwise, or with `"numeric"`, \\t_x\\ is found with
[`stats::uniroot()`](https://rdrr.io/r/stats/uniroot.html) on the form's
curve. `method` in the result says which was used.

## Usage

``` r
time_to_massfraction(
  fit,
  massfraction = 0.5,
  method = c("closed", "numeric"),
  ndraws = NULL
)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- massfraction:

  Mass fractions remaining, between 0 and 1.

- method:

  `"closed"` (default) or `"numeric"`.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, the group column for paired forms, `massfraction`,
`days`, `extrapolated` and `method`.

## Details

Draws whose curve never falls to \\x\\ (e.g.
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md)
levelling off above it) get `NA`. `extrapolated` marks draws whose
\\t_x\\ lies beyond the last retrieval.

## See also

Other derived quantities:
[`k_apparent()`](https://robbinscalebj.github.io/litterbayes/reference/k_apparent.md),
[`k_average()`](https://robbinscalebj.github.io/litterbayes/reference/k_average.md),
[`mean_residence_time()`](https://robbinscalebj.github.io/litterbayes/reference/mean_residence_time.md),
[`predict_mass()`](https://robbinscalebj.github.io/litterbayes/reference/predict_mass.md),
[`teabag_index()`](https://robbinscalebj.github.io/litterbayes/reference/teabag_index.md)
