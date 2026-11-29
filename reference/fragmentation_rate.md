# Fragmentation rate

The fragmentation rate of the non-leachable pool in coarse-mesh bags,
per unit of that pool's mass and per day, from a
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md)
fit. With cumulative fragmentation \\H(t)\\ (see
[`cumulative_fragmentation()`](https://robbinscalebj.github.io/litterbayes/reference/cumulative_fragmentation.md)),
the instantaneous rate is \$\$H'(t) =
\delta\\\frac{\kappa\\\theta^{\kappa}\\t^{\kappa - 1}}{(t^{\kappa} +
\theta^{\kappa})^2}\$\$ and the average rate from day \\t_1\\ to \\t_2\\
is \$\$\frac{H(t_2) - H(t_1)}{t_2 - t_1}\$\$ With `method = "closed"`,
\\H'(t)\\ is the exact derivative from
[`stats::D()`](https://rdrr.io/r/stats/deriv.html); with `"numeric"`, a
central difference with a step of \\10^{-4}\\ days. The average needs no
method.

## Usage

``` r
fragmentation_rate(
  fit,
  days = NULL,
  from = NULL,
  to = NULL,
  method = c("closed", "numeric"),
  ndraws = NULL
)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- days:

  Days at which to give the instantaneous rate. `NULL` gives 100 days
  spanning the observed series.

- from, to:

  Start and end of a window, in days, to give the average rate over
  instead.

- method:

  `"closed"` (default) or `"numeric"`.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, `days`, `fragmentation_rate` and `method`; or,
with `from` and `to`, `draw`, `from`, `to` and `fragmentation_rate`.

## See also

Other fragmentation:
[`cumulative_fragmentation()`](https://robbinscalebj.github.io/litterbayes/reference/cumulative_fragmentation.md),
[`lecerf_lambda()`](https://robbinscalebj.github.io/litterbayes/reference/lecerf_lambda.md),
[`max_fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/max_fragmentation_rate.md)
