# Parallel Olson-Weibull with fragmentation

Fits paired fine- and coarse-mesh bags together. Fine-mesh bags follow
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md).
In coarse-mesh bags the non-leachable pool also loses mass to
fragmentation, which accumulates as a Hill function of time: \$\$M(t) =
r e^{-k_1 t} + (1 - r)
\exp\left\[-\left(\frac{t}{\beta}\right)^{\alpha} -
c\\\delta\\\frac{t^{\kappa}}{t^{\kappa} + \theta^{\kappa}}\right\]\$\$
where \\c\\ is 1 for coarse-mesh bags and 0 for fine-mesh bags,
\\\delta\\ is the maximum fragmentation loss on the log scale (the
coarse non-leachable pool approaches \\e^{-\delta}\\ of the fine one),
\\\theta\\ the days to half that maximum, and \\\kappa \ge 1\\ the Hill
coefficient. The leachable pool is the same in both meshes. See
[`fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/fragmentation_rate.md),
[`max_fragmentation_rate()`](https://robbinscalebj.github.io/litterbayes/reference/max_fragmentation_rate.md)
and
[`cumulative_fragmentation()`](https://robbinscalebj.github.io/litterbayes/reference/cumulative_fragmentation.md).

## Usage

``` r
form_pow_frag()
```

## Value

An `lb_form`.

## Details

Data need a `mesh` column with values `"fine"` and `"coarse"`.

## See also

Other forms:
[`form_1exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_1exp.md),
[`form_2exp()`](https://robbinscalebj.github.io/litterbayes/reference/form_2exp.md),
[`form_asym()`](https://robbinscalebj.github.io/litterbayes/reference/form_asym.md),
[`form_pow()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow.md),
[`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md),
[`form_weibull()`](https://robbinscalebj.github.io/litterbayes/reference/form_weibull.md),
[`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md),
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md)

## Examples

``` r
lb_predict_form(form_pow_frag(), days = 60, coarse = c(0, 1),
                r = 0.15, k1 = 1, alpha = 0.9, beta = 150, delta = 0.5, kappa = 2, theta = 120)
#> [1] 0.5483167 0.4961375
```
