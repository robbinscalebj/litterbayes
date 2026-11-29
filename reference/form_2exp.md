# Parallel double negative exponential

Two pools decaying in parallel: \$\$M(t) = r e^{-k_1 t} + (1 - r)
e^{-k_2 t}, \quad k_1 = k_2 + \Delta k\$\$ where \\r\\ is the fast
pool's share of initial mass, \\k_2\\ the slow pool's rate per day, and
\\\Delta k \> 0\\ how much faster the fast pool decays. Writing \\k_1\\
this way keeps the fast pool fast, so the two pools can't swap labels
between draws. The mean residence time is \\r/k_1 + (1 - r)/k_2\\; time
to a mass fraction has no closed form.

## Usage

``` r
form_2exp()
```

## Value

An `lb_form`.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_predict_form(form_2exp(), days = c(0, 7, 90), r = 0.2, k2 = 0.005, dk = 0.3)
#> [1] 1.0000000 0.7961333 0.5101025
```
