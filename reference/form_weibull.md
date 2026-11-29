# Weibull

Mass remaining follows a Weibull survival curve (Cornwell & Weedon
2014): \$\$M(t) = e^{-(t/\beta)^\alpha}\$\$ where \\\beta\\ is a scale
in days (mass remaining is \\e^{-1}\\ at \\t = \beta\\) and \\\alpha\\ a
shape: below 1 decay slows over time, above 1 it speeds up. The time to
reach mass fraction \\x\\ is \\\beta(-\ln x)^{1/\alpha}\\ and the mean
residence time is \\\beta\\\Gamma(1 + 1/\alpha)\\.

## Usage

``` r
form_weibull()
```

## Value

An `lb_form`.

## References

Cornwell, W. K., & Weedon, J. T. (2014). Decomposition trajectories of
diverse litter types: a model selection analysis. *Methods in Ecology
and Evolution*, 5(2), 173-182.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_predict_form(form_weibull(), days = c(0, 30, 120), alpha = 0.8, beta = 150)
#> [1] 1.0000000 0.7588540 0.4332191
```
