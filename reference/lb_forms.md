# List available model forms

A form is the math of one mass-loss curve: an expression for the
proportion of initial mass remaining after `days`, its parameters and
their bounds, and closed-form expressions for derived quantities where
they exist. Pass a form, or its id, to
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
and the other functions.

## Usage

``` r
lb_forms()

lb_forms()
```

## Value

A tibble with one row per form: `id` (what `form =` accepts), `label`,
`pars`, and `status`. Forms with status `"planned"` are placeholders
that can't be fit yet.

A tibble with one row per form: `id` (what `form =` accepts), `label`,
`mass` (the expression for mass remaining), `parameters`, and `needs`
(the extra data column a form uses, if any).

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_forms()
#> # A tibble: 7 × 5
#>   id       label                                     mass       parameters needs
#>   <chr>    <chr>                                     <chr>      <chr>      <chr>
#> 1 1exp     Single negative exponential               exp(-k * … k          ""   
#> 2 2exp     Parallel double negative exponential      r * exp(-… r, k2, dk  ""   
#> 3 weibull  Weibull                                   exp(-(day… alpha, be… ""   
#> 4 pow      Parallel Olson-Weibull                    r * exp(-… r, k1, al… ""   
#> 5 pow_frag Parallel Olson-Weibull with fragmentation r * exp(-… r, k1, al… "mes…
#> 6 asym     Asymptotic exponential                    1 - a * (… a, k       ""   
#> 7 tbi      Tea Bag Index, green and rooibos jointly  1 - (Hg +… S, k, kg,… "tea"
lb_forms()
#> # A tibble: 7 × 5
#>   id       label                                     mass       parameters needs
#>   <chr>    <chr>                                     <chr>      <chr>      <chr>
#> 1 1exp     Single negative exponential               exp(-k * … k          ""   
#> 2 2exp     Parallel double negative exponential      r * exp(-… r, k2, dk  ""   
#> 3 weibull  Weibull                                   exp(-(day… alpha, be… ""   
#> 4 pow      Parallel Olson-Weibull                    r * exp(-… r, k1, al… ""   
#> 5 pow_frag Parallel Olson-Weibull with fragmentation r * exp(-… r, k1, al… "mes…
#> 6 asym     Asymptotic exponential                    1 - a * (… a, k       ""   
#> 7 tbi      Tea Bag Index, green and rooibos jointly  1 - (Hg +… S, k, kg,… "tea"
```
