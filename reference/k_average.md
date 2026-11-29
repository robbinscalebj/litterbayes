# Average decay rate over a time window

The mean of \\k\_\mathrm{app}\\ between days \\t_1\\ and \\t_2\\, which
reduces to \$\$\bar{k} = \frac{\ln M(t_1) - \ln M(t_2)}{t_2 - t_1}\$\$
e.g. `k_average(fit, from = 7, to = 150)`. It needs no closed or numeric
method: the formula is exact for every form.

## Usage

``` r
k_average(fit, from, to, ndraws = NULL)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- from, to:

  Start and end of the window, in days.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, the group column for paired forms, `from`, `to`
and `k_average`.

## See also

Other derived quantities:
[`k_apparent()`](https://robbinscalebj.github.io/litterbayes/reference/k_apparent.md),
[`mean_residence_time()`](https://robbinscalebj.github.io/litterbayes/reference/mean_residence_time.md),
[`predict_mass()`](https://robbinscalebj.github.io/litterbayes/reference/predict_mass.md),
[`teabag_index()`](https://robbinscalebj.github.io/litterbayes/reference/teabag_index.md),
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md)
