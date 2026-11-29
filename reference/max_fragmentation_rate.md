# Maximum fragmentation rate

The highest instantaneous fragmentation rate \\H'(t)\\ (see
[`fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/fragmentation_rate.md))
and the day it occurs. With `method = "closed"` the day is
\$\$t\_\mathrm{max} = \theta \left(\frac{\kappa - 1}{\kappa +
1}\right)^{1/\kappa}\$\$ which is day 0 when \\\kappa = 1\\. With
`"numeric"` it is found with
[`stats::optimize()`](https://rdrr.io/r/stats/optimize.html) between day
0 and ten times the last retrieval day, and the rate there is a central
difference.

## Usage

``` r
max_fragmentation_rate(fit, method = c("closed", "numeric"), ndraws = NULL)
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

A tibble with `draw`, `days`, `fragmentation_rate` and `method`.

## See also

Other fragmentation:
[`cumulative_fragmentation()`](https://robbinscalebj.github.io/litterbayes/reference/cumulative_fragmentation.md),
[`fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/fragmentation_rate.md),
[`lecerf_lambda()`](https://robbinscalebj.github.io/litterbayes/reference/lecerf_lambda.md)
