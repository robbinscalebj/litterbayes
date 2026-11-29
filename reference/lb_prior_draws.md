# Prior draws and prior curves

Draws the form's parameters from their priors by sampling a prior-only
brms model, so the draws are exactly what Stan uses, truncation
included. Give `days` to also get each draw's mass-loss curve.

## Usage

``` r
lb_prior_draws(
  form,
  priors = lb_default_priors(form),
  n = 1000,
  days = NULL,
  backend = getOption("brms.backend", "rstan")
)
```

## Arguments

- form:

  An `lb_form` or form id (see
  [`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md)).

- priors:

  Prior rows, as from
  [`lb_default_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_default_priors.md).

- n:

  Number of draws.

- days:

  Optional days at which to evaluate each draw's curve.

- backend:

  `"rstan"` (default) or `"stanli"`, passed to
  [`brms::brm()`](https://paulbuerkner.com/brms/reference/brm.html).
  With rstan, each model structure is compiled once per machine and
  reused (see
  [`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md));
  stanli needs no compilation. Set `options(brms.backend = "stanli")` to
  use it everywhere.

## Value

A tibble with a `draw` column and one column per form parameter. With
`days`, one row per draw and day (and group, for paired forms), plus
`days` and `mass`.

## See also

Other priors:
[`lb_default_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_default_priors.md),
[`lb_handling_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_handling_priors.md),
[`lb_simulate()`](https://robbinscalebj.github.io/litterbayes/reference/lb_simulate.md)

## Examples

``` r
if (FALSE) { # \dontrun{
lb_prior_draws("1exp", n = 100, days = c(0, 30, 90, 365))
} # }
```
