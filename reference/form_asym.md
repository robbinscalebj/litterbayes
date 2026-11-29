# Asymptotic (limit-value) exponential

Only a fraction \\a\\ of the litter decomposes, at rate \\k\\ per day;
the rest stays: \$\$M(t) = 1 - a(1 - e^{-kt})\$\$ Mass never falls below
\\1 - a\\, so the time to reach a lower mass fraction is undefined
(`NA`) and the mean residence time is infinite. Above \\1 - a\\, the
time to reach mass fraction \\x\\ is \\-\ln(1 - (1 - x)/a)/k\\.

## Usage

``` r
form_asym()
```

## Value

An `lb_form`.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_predict_form(form_asym(), days = c(0, 90, 1000), a = 0.6, k = 0.02)
#> [1] 1.0000000 0.4991793 0.4000000
```
