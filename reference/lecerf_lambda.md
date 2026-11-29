# Lecerf's mean fragmentation rate

The mean litter fragmentation rate of Lecerf (2017), from single
negative exponential fits
([`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md))
to the fine- and coarse-mesh bags of the same litter, fit separately.
With their rates \\k_f\\ and \\k_c\\, per draw: \$\$\bar{\lambda}\_F =
k_c - \frac{k_f - k_c}{\ln k_f - \ln k_c}\$\$ which is the mean of
Lecerf's instantaneous rate \\\lambda_F(t) = k_c - k_f e^{(k_c -
k_f)t}\\ from day 0 to \$\$t^\* = \frac{\ln k_f - \ln k_c}{k_f -
k_c}\$\$ the day \\\lambda_F(t)\\ reaches zero. Draws of the two fits
are paired in order.

## Usage

``` r
lecerf_lambda(fine, coarse, ndraws = NULL)
```

## Arguments

- fine, coarse:

  [`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md)
  fits from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
  to the fine- and coarse-mesh bags.

- ndraws:

  Number of draws, evenly spaced. `NULL` uses as many as the fit with
  fewer draws has.

## Value

A tibble with `draw`, `t_star` and `lecerf_lambda`.

## References

Lecerf, A. (2017). Methods for estimating the effect of litterbag mesh
size on decomposition. *Ecological Modelling*, 362, 65-68.

## See also

Other fragmentation:
[`cumulative_fragmentation()`](https://robbinscalebj.github.io/litterbayes/reference/cumulative_fragmentation.md),
[`fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/fragmentation_rate.md),
[`max_fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/max_fragmentation_rate.md)
