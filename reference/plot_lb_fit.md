# Plot a fit

The fitted curve (posterior median and 95% interval) over the bag
masses, in the unit of `mass`, including handling loss. The curve is for
a bag with the series' mean starting mass, and each bag's mass is
rescaled to that starting mass.

## Usage

``` r
plot_lb_fit(fit, ndraws = 200)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A ggplot.

## See also

Other plots:
[`plot_priors()`](https://robbinscalebj.github.io/litterbayes/reference/plot_priors.md)
