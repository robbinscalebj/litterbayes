# Tea Bag Index, both teas in one fit

Green and rooibos tea bags from one site, fit jointly so a single
harvest is enough (Keuskamp et al. 2013). Each tea's labile fraction is
its hydrolysable fraction \\H\\ minus the part stabilized, \\H(1 - S)\\:
\$\$M\_\mathrm{green}(t) = 1 - H_g (1 - S)(1 - e^{-k_g t})\$\$
\$\$M\_\mathrm{rooibos}(t) = 1 - H_r (1 - S)(1 - e^{-k t})\$\$ \\S\\ is
the stabilization factor and \\k\\ the TBI decomposition rate (rooibos).
With one harvest, the green-tea rate \\k_g\\ and the hydrolysable
fractions \\H_g\\ and \\H_r\\ rest on their priors; with several
harvests the data inform them too. See
[`teabag_index()`](https://robbinscalebj.github.io/litterbayes/reference/teabag_index.md).

## Usage

``` r
form_tbi()
```

## Value

An `lb_form`.

## Details

Data need a `tea` column with values `"green"` and `"rooibos"`. There
are no default priors yet: supply them to
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md).

## References

Keuskamp, J. A., Dingemans, B. J. J., Lehtinen, T., Sarneel, J. M., &
Hefting, M. M. (2013). Tea Bag Index: a novel approach to collect
uniform decomposition data across ecosystems. *Methods in Ecology and
Evolution*, 4(11), 1070-1075.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_predict_form(form_tbi(), days = 90, rooibos = c(0, 1),
                S = 0.3, k = 0.01, kg = 0.1, Hg = 0.842, Hr = 0.552)
#> [1] 0.4106727 0.7706985
```
