# Fit a mass-loss curve to one series

Fits a form to one decomposition series with brms, using the package's
default priors unless you supply your own. The result is a regular
`brmsfit`, so brms functions such as `pp_check()`, `kfold()` and
`pp_average()` work on it; the derived-quantity functions
([`k_apparent()`](https://robbinscalebj.github.io/litterbayes/reference/k_apparent.md),
[`time_to_massfraction()`](https://robbinscalebj.github.io/litterbayes/reference/time_to_massfraction.md),
...) use the form stored with it.

## Usage

``` r
lb_fit(
  data,
  form,
  priors = lb_default_priors(form),
  family = "gaussian",
  handling_bags = FALSE,
  sigma = "constant",
  backend = getOption("brms.backend", "rstan"),
  ...
)
```

## Arguments

- data:

  One series, one row per bag; see
  [`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md)
  for the columns and how starting mass enters the model.

- form:

  An `lb_form` or form id (see
  [`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md)).

- priors:

  Prior rows, as from
  [`lb_default_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_default_priors.md).

- family:

  `"gaussian"` (default): normal error. `"lognormal"`: multiplicative
  error; the curve is then the median.

- handling_bags:

  Are the day-0 rows handling bags? See
  [`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md).

- sigma:

  `"constant"` (default): one residual SD for the series, a fraction of
  starting mass. `"split"`: handling error, a fraction \\\tau\\ of each
  bag, plus field scatter \\s_f\\ after day 0: \\\sigma = \sqrt{(\tau\\
  m_0 M(t))^2 + s_f^2}\\. Gaussian only.

- backend:

  `"rstan"` (default) or `"stanli"`, passed to
  [`brms::brm()`](https://paulbuerkner.com/brms/reference/brm.html).
  With rstan, each model structure is compiled once per machine and
  reused (see
  [`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md));
  stanli needs no compilation. Set `options(brms.backend = "stanli")` to
  use it everywhere.

- ...:

  Passed to
  [`brms::brm()`](https://paulbuerkner.com/brms/reference/brm.html),
  e.g. `chains`, `iter`, `seed`, or `control` (default
  `list(adapt_delta = 0.99)`).

## Value

A `brmsfit`, with the form and fitting choices in `$litterbayes`.

## See also

Other fitting:
[`check_lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/check_lb_fit.md),
[`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md),
[`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md),
[`parameter_posteriors()`](https://robbinscalebj.github.io/litterbayes/reference/parameter_posteriors.md)

## Examples

``` r
if (FALSE) { # \dontrun{
bags <- data.frame(
  days = rep(c(3, 7, 14, 28, 56, 112), each = 3),
  initial_mass = 1,
  mass = c(0.93, 0.95, 0.94, 0.86, 0.88, 0.85, 0.79, 0.76, 0.80,
           0.62, 0.60, 0.65, 0.41, 0.44, 0.39, 0.20, 0.18, 0.23)
)
fit <- lb_fit(bags, "weibull", backend = "stanli")
time_to_massfraction(fit, massfraction = 0.5)
} # }
```
