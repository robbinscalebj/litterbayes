# Mass remaining

Posterior mass remaining, one value per draw, from evaluating the form's
curve \\M(t)\\ on each posterior draw of its parameters.
`normalize = TRUE` gives \\M(t)\\, relative to the mass left at day 0;
`normalize = FALSE` gives \\s\\ m_0 M(t)\\, in the unit of `mass`, for a
bag with the series' mean starting mass \\s\\ (see
[`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md)).

## Usage

``` r
predict_mass(fit, days = NULL, normalize = TRUE, ndraws = NULL)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- days:

  Days at which to evaluate. `NULL` gives 100 days spanning the observed
  series.

- normalize:

  Relative to the mass left at day 0 (`TRUE`) or in the unit of `mass`
  (`FALSE`)?

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, the group column for paired forms (`mesh` or
`tea`), `days` and `mass`.

## Details

All derived-quantity functions return one row per posterior draw (and
per group, for paired forms, and per requested input).

## See also

Other derived quantities:
[`k_apparent()`](https://robbinscalebj.github.io/litterbayes/reference/k_apparent.md),
[`k_average()`](https://robbinscalebj.github.io/litterbayes/reference/k_average.md),
[`mean_residence_time()`](https://robbinscalebj.github.io/litterbayes/reference/mean_residence_time.md),
[`teabag_index()`](https://robbinscalebj.github.io/litterbayes/reference/teabag_index.md),
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md)
