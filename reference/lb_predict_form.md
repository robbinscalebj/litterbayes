# Evaluate a form's mass-loss curve

Proportion of initial mass remaining for given parameter values, without
fitting anything. Useful for seeing how parameters shape a curve.

## Usage

``` r
lb_predict_form(form, days, ...)
```

## Arguments

- form:

  An `lb_form` or a form id from
  [`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md).

- days:

  Days since deployment.

- ...:

  Named parameter values. Forms with a group column also take its 0/1
  indicator, e.g. `coarse = 1` for coarse-mesh bags.

## Value

Numeric vector of proportional mass remaining.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md)

## Examples

``` r
lb_predict_form("1exp", days = c(0, 30, 60), k = 0.02)
#> [1] 1.0000000 0.5488116 0.3011942
lb_predict_form("weibull", days = 0:5, alpha = 0.8, beta = 120)
#> [1] 1.0000000 0.9785242 0.9629066 0.9490612 0.9363072 0.9243412
```
