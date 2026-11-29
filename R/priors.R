#' Default priors for a form
#'
#' The package's default priors as rows you can edit with dplyr and pass to
#' [lb_fit()], [lb_prior_draws()] or [lb_simulate()]. All defaults are defined
#' in one table, in the package source file `R/default-priors.R`.
#'
#' Each `prior` is a brms prior string in Stan's parameterization, e.g.
#' `"lognormal(-5, 1.5)"` (mean and sd on the log scale) or `"gamma(1, 0.2)"`
#' (shape and rate). A prior is truncated at its parameter's bounds, which come
#' from the form. Prior values reach Stan as data, so changing a value never
#' recompiles a model; changing the distribution does.
#'
#' Every form also gets the shared rows: `sigma` (residual SD), `m0` (share of
#' starting mass left at day 0), and `tau` and `sf` (handling and field error,
#' used with `sigma = "split"`). Rows a model doesn't use are ignored.
#'
#' @param form An `lb_form` or form id (see [lb_forms()]).
#' @param set `"weak"` (default) or `"informative"`, where a form has one.
#' @return A tibble with columns `form`, `set`, `par`, `prior` and `note`.
#' @family priors
#' @export
#' @examples
#' lb_default_priors("1exp")
#'
#' # A tighter prior on k
#' lb_default_priors("1exp") |>
#'   dplyr::mutate(prior = dplyr::if_else(par == "k", "lognormal(-5, 0.5)", prior))
lb_default_priors <- function(form, set = "weak") {
  id <- as_lb_form(form)$id
  form_rows <- dplyr::filter(default_priors, .data$form == id, .data$set == .env$set)
  if (nrow(form_rows) == 0) {
    cli::cli_abort("Form {.val {id}} has no {.val {set}} default priors yet; supply {.arg priors} yourself.")
  }
  dplyr::bind_rows(form_rows, dplyr::filter(default_priors, .data$form == "all"))
}

#' Prior draws and prior curves
#'
#' Draws the form's parameters from their priors by sampling a prior-only brms
#' model, so the draws are exactly what Stan uses, truncation included. Give
#' `days` to also get each draw's mass-loss curve.
#'
#' @inheritParams lb_fit
#' @param n Number of draws.
#' @param days Optional days at which to evaluate each draw's curve.
#' @return A tibble with a `draw` column and one column per form parameter.
#'   With `days`, one row per draw and day (and group, for paired forms), plus
#'   `days` and `mass`.
#' @family priors
#' @export
#' @examples
#' \dontrun{
#' lb_prior_draws("1exp", n = 100, days = c(0, 30, 90, 365))
#' }
lb_prior_draws <- function(form, priors = lb_default_priors(form), n = 1000, days = NULL,
                           backend = getOption("brms.backend", "rstan")) {
  form <- as_lb_form(form)
  draws <- fit_prior_only(form, priors, n, backend) |>
    parameter_posteriors(ndraws = n) |>
    dplyr::select("draw", dplyr::all_of(names(form$bounds)))
  if (is.null(days)) return(draws)

  curves <- tidyr::expand_grid(draws, !!!form$needs, days = days) |> add_indicator(form)
  dplyr::mutate(curves, mass = evaluate_expression(form$mass, curves))
}

#' Simulate mass-loss series from the priors
#'
#' Fake data from the prior predictive distribution: each series uses one
#' prior draw of the parameters and adds residual error.
#'
#' @inheritParams lb_prior_draws
#' @param days Retrieval days.
#' @param n_series Number of series.
#' @param bags_per_date Bags retrieved on each day.
#' @param n Number of draws.
#' @return A tibble with `series`, `days`, `bag`, the group column for paired
#'   forms, `initial_mass` (1) and `mass` (a proportion of starting mass), and
#'   the true parameter values for each series. One series can be passed to
#'   [lb_fit()] as is.
#' @family priors
#' @export
#' @examples
#' \dontrun{
#' lb_simulate("weibull", days = c(7, 14, 28, 56, 112, 224), n_series = 5)
#' }
lb_simulate <- function(form, days, priors = lb_default_priors(form), n_series = 10,
                        bags_per_date = 3, backend = getOption("brms.backend", "rstan"),
                        n = 1000) {
  form <- as_lb_form(form)
  prior_fit <- fit_prior_only(form, priors, n, backend)
  bags <- tidyr::expand_grid(!!!form$needs, days = days, bag = seq_len(bags_per_date)) |>
    add_indicator(form)
  masses <- brms::posterior_predict(prior_fit, newdata = bags)
  truth <- parameter_posteriors(prior_fit) |>
    dplyr::select("draw", dplyr::all_of(c(names(form$bounds), "m0")))

  purrr::map(seq_len(n_series), \(i) dplyr::mutate(bags, series = i, initial_mass = 1, mass = masses[i, ])) |>
    purrr::list_rbind() |>
    dplyr::left_join(truth, by = c(series = "draw")) |>
    dplyr::select(-dplyr::any_of(purrr::map_chr(form$needs, 2))) |>
    dplyr::relocate("series")
}

#' Priors for initial mass and handling error from handling bags
#'
#' Summarizes a batch's handling bags into `m0` and `tau` prior rows, so series
#' that share the batch can use them without carrying the bags as data. With
#' \eqn{n} bags whose mass after handling, as a fraction of their starting
#' mass, has mean \eqn{\bar{m}} and standard deviation \eqn{s}:
#' \deqn{m_0 \sim \mathrm{Normal}(\bar{m},\ s/\sqrt{n})}
#' \deqn{\tau \sim \mathrm{Lognormal}(\ln(s/\bar{m}),\ 1/\sqrt{2(n - 1)})}
#' where \eqn{1/\sqrt{2(n-1)}} is the approximate standard error of a log
#' standard deviation.
#'
#' @param mass Mass of each handling bag after the trip.
#' @param initial_mass Their starting masses, in the same unit; 1 when `mass`
#'   is already a proportion of starting mass.
#' @return Prior rows for `m0` and `tau`, to replace the defaults with
#'   [dplyr::rows_update()].
#' @family priors
#' @export
#' @examples
#' before <- c(3.02, 2.95, 3.10, 2.98, 3.05, 3.01, 2.97, 3.04, 2.99, 3.00)
#' after <- c(2.93, 2.92, 2.98, 2.90, 2.97, 2.91, 2.92, 2.95, 2.90, 2.93)
#' lb_default_priors("pow") |>
#'   dplyr::rows_update(lb_handling_priors(after, before), by = "par")
lb_handling_priors <- function(mass, initial_mass) {
  remaining <- mass / initial_mass
  n <- length(remaining)
  if (n < 2) cli::cli_abort("Needs at least two handling bags to estimate their spread.")
  tibble::tibble(
    form = "all",
    set = "all",
    par = c("m0", "tau"),
    prior = c(
      sprintf("normal(%.4g, %.4g)", mean(remaining), stats::sd(remaining) / sqrt(n)),
      sprintf("lognormal(%.4g, %.4g)", log(stats::sd(remaining) / mean(remaining)), 1 / sqrt(2 * (n - 1)))
    ),
    note = sprintf("from %d handling bags", n)
  )
}

# Prior rows -> brms priors for the model's parameters. Each prior's numbers
# reach Stan as data, so changing a value reuses the compiled model.
as_brms_prior <- function(priors, pars) {
  rows <- dplyr::inner_join(pars, priors, by = "par")
  missing <- setdiff(pars$par, rows$par)
  if (length(missing)) cli::cli_abort("No prior for {.val {missing}}.")
  duplicated_pars <- unique(rows$par[duplicated(rows$par)])
  if (length(duplicated_pars)) cli::cli_abort("More than one prior for {.val {duplicated_pars}}.")

  rows$values <- purrr::map(rows$prior, \(prior) {
    suppressWarnings(as.numeric(strsplit(sub(".*\\((.*)\\)", "\\1", prior), ",")[[1]]))
  })
  unparsed <- rows$par[purrr::map_lgl(rows$values, anyNA)]
  if (length(unparsed)) {
    cli::cli_abort(c(
      "The prior{?s} for {.field {unparsed}} need{?s/} plain numbers as arguments.",
      i = "For example {.val normal(0, 1)}, not {.val normal(0, 1/2)}."
    ))
  }

  terms <- purrr::pmap(rows, \(par, class, lb, ub, prior, values, ...) {
    # "lognormal(-5, 1.5)" for k becomes "lognormal(lbp_k_1, lbp_k_2)", with
    # lbp_k_1 = -5 and lbp_k_2 = 1.5 passed as data
    distribution <- sub("\\(.*", "", prior)
    names <- paste0("lbp_", par, "_", seq_along(values))
    stan_prior <- paste0(distribution, "(", paste(names, collapse = ", "), ")")
    list(
      prior = if (class == "sigma") {
        brms::prior_string(stan_prior, class = "sigma")
      } else {
        brms::prior_string(stan_prior, nlpar = par, lb = lb, ub = ub)
      },
      stanvars = purrr::map2(values, names, \(value, name) brms::stanvar(value, name = name)) |>
        purrr::reduce(`+`)
    )
  })
  list(
    prior = purrr::map(terms, "prior") |> purrr::reduce(`+`),
    stanvars = purrr::map(terms, "stanvars") |> purrr::reduce(`+`)
  )
}

# Sampling a model with sample_prior = "only" ignores the data, so any days and
# masses will do. At least 100 draws, because the sampler diagnostics fail on
# one or two; callers keep n of them.
fit_prior_only <- function(form, priors, n, backend) {
  placeholder <- tidyr::expand_grid(!!!form$needs, days = c(1, 10, 100), initial_mass = 1, mass = 0.5)
  lb_fit(
    placeholder, form, priors,
    sample_prior = "only", backend = backend,
    chains = 1, warmup = 1000, iter = 1000 + max(n, 100), refresh = 0, silent = 2
  )
}
