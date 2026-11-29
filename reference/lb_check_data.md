# Check data for a fit

Checks one series' data against a form and returns it ready to fit.
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
calls this for you; call it yourself to check many series before
fitting.

## Usage

``` r
lb_check_data(data, form, handling_bags = FALSE)
```

## Arguments

- data:

  One series, one row per bag; see `lb_check_data()` for the columns and
  how starting mass enters the model.

- form:

  An `lb_form` or form id (see
  [`lb_forms()`](https://robbinscalebj.github.io/litterbayes/reference/lb_forms.md)).

- handling_bags:

  Are the day-0 rows handling bags? See `lb_check_data()`.

## Value

`data` with its time column converted to `days`, plus `massfraction`
(`mass / initial_mass`), the form's group indicator (e.g. `coarse`), and
`field` (0 for day-0 rows, 1 otherwise), minus day-0 rows when
`handling_bags = FALSE`. It can be passed to
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md)
as is.

## Columns

One row per bag.

- A time column named for its unit: `days`, `weeks`, `months` or
  `years`. Other units are converted to `days`, which all priors assume.

- `mass`: dry mass remaining at retrieval, e.g. in grams. Don't correct
  for handling loss.

- `initial_mass`: the bag's starting dry mass, in the same unit as
  `mass`. See "Starting mass".

- `mesh` (`"fine"` and `"coarse"`) for
  [`form_pow_frag()`](https://robbinscalebj.github.io/litterbayes/reference/form_pow_frag.md),
  `tea` (`"green"` and `"rooibos"`) for
  [`form_tbi()`](https://robbinscalebj.github.io/litterbayes/reference/form_tbi.md).

## Starting mass

Each bag's mass is modeled as \$\$m_i = s_i\\ m_0\\ M(t_i) +
\varepsilon_i\$\$ where \\s_i\\ is the bag's starting mass
(`initial_mass`), \\m_0\\ the share of it left at day 0, after handling,
and \\M(t)\\ the form's curve. Derived quantities are relative to \\s_i
m_0\\, so handling loss isn't counted as decomposition.

- With each bag's own `initial_mass`, every bag starts from its own
  mass.

- With one starting mass for the whole series, give the same
  `initial_mass` for every bag: e.g. the nominal fill mass, or 1 when
  `mass` is already a proportion of starting mass.

With gaussian error the error SDs scale with \\s_i\\, so `sigma`, `tau`
and `sf` are fractions of starting mass and the default priors apply in
any unit. This model has the same posterior as one fit to
`mass / initial_mass`, which is how it is fit (the `massfraction`
column).

## Day-0 rows and handling bags

With `handling_bags = FALSE`, day-0 rows must have `mass` equal to
`initial_mass` and are dropped, since they carry no information; \\m_0\\
rests on its prior and the retrievals. With `handling_bags = TRUE`,
day-0 rows are handling bags: bags taken to the site and straight back,
entered with their measured mass, which inform \\m_0\\. Their spread can
also become a prior, with
[`lb_handling_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_handling_priors.md).

## See also

Other fitting:
[`check_lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/check_lb_fit.md),
[`lb_cache_dir()`](https://robbinscalebj.github.io/litterbayes/reference/lb_cache_dir.md),
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md),
[`parameter_posteriors()`](https://robbinscalebj.github.io/litterbayes/reference/parameter_posteriors.md)

## Examples

``` r
bags <- data.frame(
  weeks = c(0, 0, 0, 1, 4, 8),
  initial_mass = c(3.02, 2.95, 3.10, 2.98, 3.05, 3.01),
  mass = c(2.93, 2.92, 2.98, 2.41, 1.89, 1.35)
)
lb_check_data(bags, "1exp", handling_bags = TRUE)
#> Converted weeks to days.
#>   initial_mass mass days massfraction field
#> 1         3.02 2.93    0    0.9701987     0
#> 2         2.95 2.92    0    0.9898305     0
#> 3         3.10 2.98    0    0.9612903     0
#> 4         2.98 2.41    7    0.8087248     1
#> 5         3.05 1.89   28    0.6196721     1
#> 6         3.01 1.35   56    0.4485050     1
```
