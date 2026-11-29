# Parallel Olson-Weibull

A fast leachable pool decaying exponentially, in parallel with a Weibull
curve for the rest of the litter: \$\$M(t) = r e^{-k_1 t} + (1 - r)
e^{-(t/\beta)^\alpha}\$\$ where \\r\\ is the leachable share of initial
mass, \\k_1\\ the leaching rate per day, and \\\alpha\\ and \\\beta\\ as
in
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md).
The mean residence time is \\r/k_1 + (1 - r)\\\beta\\\Gamma(1 +
1/\alpha)\\; time to a mass fraction has no closed form.

## Usage

``` r
form_pow()
```

## Value

An `lb_form`.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_predict_form(form_pow(), days = c(0, 3, 60), r = 0.15, k1 = 1, alpha = 0.9, beta = 150)
#> [1] 1.0000000 0.8326973 0.5483167
```
