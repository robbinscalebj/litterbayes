# Apparent decay rate

The instantaneous decay rate, per day: \$\$k\_\mathrm{app}(t) = -\frac{d
\ln M(t)}{dt} = -\frac{M'(t)}{M(t)}\$\$ With `method = "closed"`,
\\M'(t)\\ is the exact derivative of the form's expression, from
[`stats::D()`](https://rdrr.io/r/stats/deriv.html). With `"numeric"`, it
is a central difference with a step of \\10^{-4}\\ days.

## Usage

``` r
k_apparent(
  fit,
  days = NULL,
  massfraction = NULL,
  method = c("closed", "numeric"),
  ndraws = NULL
)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- days:

  Days at which to evaluate. If neither `days` nor `massfraction` is
  given, 100 days spanning the observed series, starting just after day
  0 (where the rate can be infinite).

- massfraction:

  Mass fractions remaining (between 0 and 1) at which to evaluate
  instead of `days`.

- method:

  `"closed"` (default) or `"numeric"`.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, the group column for paired forms, `days`,
`massfraction` (if given), `k_apparent` and `method`.

## Details

Give `days` for the rate at those times, or `massfraction` for the rate
when mass has fallen to that fraction: each draw is then evaluated at
its own \\t_x\\, where \\M(t_x) = x\\ (see
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md)).

## See also

Other derived quantities:
[`k_average()`](https://robbinscalebj.github.io/litterbayes/reference/k_average.md),
[`mean_residence_time()`](https://robbinscalebj.github.io/litterbayes/reference/mean_residence_time.md),
[`predict_mass()`](https://robbinscalebj.github.io/litterbayes/reference/predict_mass.md),
[`teabag_index()`](https://robbinscalebj.github.io/litterbayes/reference/teabag_index.md),
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md)
