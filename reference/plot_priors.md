# Plot prior curves

Mass-loss curves drawn from the priors, to see what a set of priors
implies before fitting (see
[`lb_prior_draws()`](https://robbinscalebj.github.io/litterbayes/reference/lb_prior_draws.md)).

## Usage

``` r
plot_priors(
  form,
  priors = lb_default_priors(form),
  n = 100,
  days = 0:365,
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

  Number of curves.

- days:

  Days spanned by each curve.

- backend:

  `"rstan"` (default) or `"stanli"`, passed to
  [`brms::brm()`](https://paulbuerkner.com/brms/reference/brm.html).
  With rstan, each model structure is compiled once per machine and
  reused (see
  [`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md));
  stanli needs no compilation. Set `options(brms.backend = "stanli")` to
  use it everywhere.

## Value

A ggplot.

## See also

Other plots:
[`plot_lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/plot_lb_fit.md)
