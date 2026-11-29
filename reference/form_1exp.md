# Single negative exponential

Decay at a constant rate (Olson 1963): \$\$M(t) = e^{-kt}\$\$ where
\\k\\ is the decay rate per day. Apparent k is constant and equal to
\\k\\, the time to reach mass fraction \\x\\ is \\-\ln(x)/k\\, and the
mean residence time is \\1/k\\.

## Usage

``` r
form_1exp()
```

## Value

An `lb_form`.

## References

Olson, J. S. (1963). Energy storage and the balance of producers and
decomposers in ecological systems. *Ecology*, 44(2), 322-331.

## See also

Other forms:
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
form_1exp()
#> Single negative exponential (1exp)
#>   mass = exp(-k * days)
lb_predict_form(form_1exp(), days = c(0, 30, 60), k = 0.02)
#> [1] 1.0000000 0.5488116 0.3011942
```
