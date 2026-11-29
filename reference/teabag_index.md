# Tea Bag Index

The stabilization factor \\S\\, rooibos labile fraction \\a_r = H_r(1 -
S)\\, and decomposition rate \\k\\ from a
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md)
fit, per draw.

## Usage

``` r
teabag_index(fit, eps = 0.01, ndraws = NULL)
```

## Arguments

- fit:

  A fit from
  [`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

- eps:

  Labile mass fraction left at harvest below which `k` is flagged.

- ndraws:

  Number of posterior draws, evenly spaced; the same `ndraws` always
  picks the same draws, so results join by `draw`. `NULL` uses all.

## Value

A tibble with `draw`, `S`, `a_r`, `k`, `k_bounded` and `k_lower`.

## Details

`k_bounded` marks draws whose rooibos labile mass left at the last
harvest day \\t^\*\\ is below `eps`, \$\$a_r e^{-k t^\*} \< \epsilon\$\$
and for those draws `k_lower` is the rate at which it equals `eps`,
\\\ln(a_r/\epsilon)/t^\*\\.

## References

Keuskamp, J. A., Dingemans, B. J. J., Lehtinen, T., Sarneel, J. M., &
Hefting, M. M. (2013). Tea Bag Index: a novel approach to collect
uniform decomposition data across ecosystems. *Methods in Ecology and
Evolution*, 4(11), 1070-1075.

## See also

Other derived quantities:
[`k_apparent()`](https://robbinscalebj.github.io/litterbayes/reference/k_apparent.md),
[`k_average()`](https://robbinscalebj.github.io/litterbayes/reference/k_average.md),
[`mean_residence_time()`](https://robbinscalebj.github.io/litterbayes/reference/mean_residence_time.md),
[`predict_mass()`](https://robbinscalebj.github.io/litterbayes/reference/predict_mass.md),
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md)
