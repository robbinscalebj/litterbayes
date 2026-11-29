# Simulate mass-loss series from the priors

Fake data from the prior predictive distribution: each series uses one
prior draw of the parameters and adds residual error.

## Usage

``` r
lb_simulate(
  form,
  days,
  priors = lb_default_priors(form),
  n_series = 10,
  bags_per_date = 3,
  backend = getOption("brms.backend", "rstan"),
  n = 1000
)
```

## Arguments

- form:

  An `lb_form` or form id (see
  [`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md)).

- days:

  Retrieval days.

- priors:

  Prior rows, as from
  [`lb_default_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_default_priors.md).

- n_series:

  Number of series.

- bags_per_date:

  Bags retrieved on each day.

- backend:

  `"rstan"` (default) or `"stanli"`, passed to
  [`brms::brm()`](https://paulbuerkner.com/brms/reference/brm.html).
  With rstan, each model structure is compiled once per machine and
  reused (see
  [`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md));
  stanli needs no compilation. Set `options(brms.backend = "stanli")` to
  use it everywhere.

- n:

  Number of draws.

## Value

A tibble with `series`, `days`, `bag`, the group column for paired
forms, `initial_mass` (1) and `mass` (a proportion of starting mass),
and the true parameter values for each series. One series can be passed
to
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
as is.

## See also

Other priors:
[`lb_default_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_default_priors.md),
[`lb_handling_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_handling_priors.md),
[`lb_prior_draws()`](https://robbinscalebj.github.io/litterbayes/reference/lb_prior_draws.md)

## Examples

``` r
if (FALSE) { # \dontrun{
lb_simulate("weibull", days = c(7, 14, 28, 56, 112, 224), n_series = 5)
} # }
```
