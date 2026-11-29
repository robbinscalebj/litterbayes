# Cumulative fragmentation

How much of the coarse-mesh bags' non-leachable pool fragmentation has
removed by each day, from a
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md)
fit, in two forms:

- `cumulative_fragmentation`, on the log scale, \$\$H(t) =
  \delta\\\frac{t^{\kappa}}{t^{\kappa} + \theta^{\kappa}}\$\$ The coarse
  non-leachable pool is the fine one times \\e^{-H(t)}\\, and \\H(t)\\
  approaches \\\delta\\.

- `fragmented_mass`, the mass fragmentation has removed, as a fraction
  of the mass at day 0, \$\$\int_0^t H'(u)\\(1 -
  r)\\e^{-(u/\beta)^\alpha - H(u)}\\du\$\$ computed with
  [`stats::integrate()`](https://rdrr.io/r/stats/integrate.html).

## Usage

``` r
cumulative_fragmentation(fit, days = NULL, ndraws = NULL)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- days:

  Days at which to evaluate. `NULL` gives the retrieval days.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, `days`, `cumulative_fragmentation` and
`fragmented_mass`.

## See also

Other fragmentation:
[`fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/fragmentation_rate.md),
[`lecerf_lambda()`](https://robbinscalebj.github.io/litterbayes/reference/lecerf_lambda.md),
[`max_fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/max_fragmentation_rate.md)
