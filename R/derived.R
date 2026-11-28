#' Mass remaining
#'
#' Posterior mass remaining, one value per draw, from evaluating the form's
#' curve \eqn{M(t)} on each posterior draw of its parameters.
#' `normalize = TRUE` gives \eqn{M(t)}, relative to the mass left at day 0;
#' `normalize = FALSE` gives \eqn{s\, m_0 M(t)}, in the unit of `mass`, for a
#' bag with the series' mean starting mass \eqn{s} (see [lb_check_data()]).
#'
#' All derived-quantity functions return one row per posterior draw (and per
#' group, for paired forms, and per requested input).
#'
#' @param fit A fit from [lb_fit()].
#' @param days Days at which to evaluate. `NULL` gives 100 days spanning the
#'   observed series.
#' @param normalize Relative to the mass left at day 0 (`TRUE`) or in the unit
#'   of `mass` (`FALSE`)?
#' @param ndraws Number of posterior draws, evenly spaced; the same `ndraws`
#'   always picks the same draws, so results join by `draw`. `NULL` uses all.
#' @return A tibble with `draw`, the group column for paired forms (`mesh` or
#'   `tea`), `days` and `mass`.
#' @family derived quantities
#' @export
predict_mass <- function(fit, days = NULL, normalize = TRUE, ndraws = NULL) {
  form <- fit$litterbayes$form
  grid <- posterior_grid(fit, ndraws, days = days %||% observed_days(fit, from = 0))
  day0_mass <- if (normalize) 1 else fit$litterbayes$initial_mass * grid$m0
  grid |>
    dplyr::mutate(mass = day0_mass * evaluate_expression(form$mass, grid)) |>
    dplyr::select("draw", dplyr::any_of(names(form$needs)), "days", "mass")
}

#' Apparent decay rate
#'
#' The instantaneous decay rate, per day:
#' \deqn{k_\mathrm{app}(t) = -\frac{d \ln M(t)}{dt} = -\frac{M'(t)}{M(t)}}
#' With `method = "closed"`, \eqn{M'(t)} is the exact derivative of the form's
#' expression, from [stats::D()]. With `"numeric"`, it is a central difference
#' with a step of \eqn{10^{-4}} days.
#'
#' Give `days` for the rate at those times, or `massfraction` for the rate when
#' mass has fallen to that fraction: each draw is then evaluated at its own
#' \eqn{t_x}, where \eqn{M(t_x) = x} (see [time_to_massfraction()]).
#'
#' @inheritParams predict_mass
#' @param days Days at which to evaluate. If neither `days` nor `massfraction`
#'   is given, 100 days spanning the observed series, starting just after day 0
#'   (where the rate can be infinite).
#' @param massfraction Mass fractions remaining (between 0 and 1) at which to
#'   evaluate instead of `days`.
#' @param method `"closed"` (default) or `"numeric"`.
#' @return A tibble with `draw`, the group column for paired forms, `days`,
#'   `massfraction` (if given), `k_apparent` and `method`.
#' @family derived quantities
#' @export
k_apparent <- function(fit, days = NULL, massfraction = NULL, method = c("closed", "numeric"),
                       ndraws = NULL) {
  form <- fit$litterbayes$form
  method <- rlang::arg_match(method)
  if (!is.null(days) && !is.null(massfraction)) cli::cli_abort("Give {.arg days} or {.arg massfraction}, not both.")
  grid <- if (is.null(massfraction)) {
    posterior_grid(fit, ndraws, days = days %||% observed_days(fit, from = max(fit$data$days) / 100))
  } else {
    time_to_massfraction(fit, massfraction, method, ndraws) |>
      dplyr::select(-"extrapolated", -"method") |>
      dplyr::left_join(parameter_posteriors(fit, ndraws), by = "draw") |>
      add_indicator(form)
  }

  rate <- if (method == "closed") {
    derivative <- deparse1(stats::D(str2lang(form$mass), "days"))
    evaluate_expression(paste0("-(", derivative, ") / (", form$mass, ")"), grid)
  } else {
    lower <- pmax(grid$days - 1e-4, 0)
    upper <- grid$days + 1e-4
    mass_at <- \(at) evaluate_expression(form$mass, dplyr::mutate(grid, days = at))
    -(log(mass_at(upper)) - log(mass_at(lower))) / (upper - lower)
  }
  grid |>
    dplyr::mutate(k_apparent = rate, method = method) |>
    dplyr::select("draw", dplyr::any_of(c(names(form$needs), "massfraction")), "days", "k_apparent", "method")
}

#' Average decay rate over a time window
#'
#' The mean of \eqn{k_\mathrm{app}} between days \eqn{t_1} and \eqn{t_2}, which
#' reduces to
#' \deqn{\bar{k} = \frac{\ln M(t_1) - \ln M(t_2)}{t_2 - t_1}}
#' e.g. `k_average(fit, from = 7, to = 150)`. It needs no closed or numeric
#' method: the formula is exact for every form.
#'
#' @inheritParams predict_mass
#' @param from,to Start and end of the window, in days.
#' @return A tibble with `draw`, the group column for paired forms, `from`, `to`
#'   and `k_average`.
#' @family derived quantities
#' @export
k_average <- function(fit, from, to, ndraws = NULL) {
  form <- fit$litterbayes$form
  grid <- posterior_grid(fit, ndraws)
  mass_at <- \(at) evaluate_expression(form$mass, dplyr::mutate(grid, days = at))
  grid |>
    dplyr::mutate(from = from, to = to, k_average = (log(mass_at(from)) - log(mass_at(to))) / (to - from)) |>
    dplyr::select("draw", dplyr::any_of(names(form$needs)), "from", "to", "k_average")
}

#' Time to reach a mass fraction
#'
#' The day \eqn{t_x} at which mass remaining falls to fraction \eqn{x}, solving
#' \eqn{M(t_x) = x} for each draw; \eqn{x = 0.5} gives the half-life. With
#' `method = "closed"` the form's closed-form solution is used where one exists
#' (e.g. \eqn{t_x = -\ln(x)/k} for [form_1exp()]); otherwise, or with
#' `"numeric"`, \eqn{t_x} is found with [stats::uniroot()] on the form's
#' curve. `method` in the result says which was used.
#'
#' Draws whose curve never falls to \eqn{x} (e.g. [form_asym()] levelling off
#' above it) get `NA`. `extrapolated` marks draws whose \eqn{t_x} lies beyond
#' the last retrieval.
#'
#' @inheritParams k_apparent
#' @param massfraction Mass fractions remaining, between 0 and 1.
#' @return A tibble with `draw`, the group column for paired forms,
#'   `massfraction`, `days`, `extrapolated` and `method`.
#' @family derived quantities
#' @export
time_to_massfraction <- function(fit, massfraction = 0.5, method = c("closed", "numeric"),
                                 ndraws = NULL) {
  form <- fit$litterbayes$form
  if (any(massfraction <= 0 | massfraction >= 1)) {
    cli::cli_abort("{.arg massfraction} is the fraction of mass remaining, between 0 and 1 (0.5 for the half-life).")
  }
  closed <- rlang::arg_match(method) == "closed" && !is.na(form$time_to_massfraction)
  grid <- posterior_grid(fit, ndraws, massfraction = massfraction)
  solved <- if (closed) {
    # NaN where the curve never falls that low (asym)
    suppressWarnings(evaluate_expression(form$time_to_massfraction, grid))
  } else {
    purrr::map_dbl(seq_len(nrow(grid)), \(row) solve_days(form, grid[row, ]))
  }
  grid |>
    dplyr::mutate(
      days = dplyr::if_else(is.nan(solved), NA, solved),
      extrapolated = .data$days > max(fit$data$days),
      method = if (closed) "closed" else "numeric"
    ) |>
    dplyr::select("draw", dplyr::any_of(names(form$needs)), "massfraction", "days", "extrapolated", "method")
}

#' Mean residence time
#'
#' The average time a unit of initial mass stays in the litter, in days:
#' \deqn{\mathrm{MRT} = \int_0^\infty M(t)\, dt}
#' With `method = "closed"` the form's closed form is used where one exists
#' (e.g. \eqn{1/k} for [form_1exp()], \eqn{\beta\,\Gamma(1 + 1/\alpha)} for
#' [form_weibull()]); otherwise, or with `"numeric"`, the integral is computed
#' with [stats::integrate()]. Forms whose mass levels off above zero
#' ([form_asym()], [form_tbi()]) have an infinite residence time.
#'
#' @inheritParams k_apparent
#' @return A tibble with `draw`, the group column for paired forms,
#'   `mean_residence_time` and `method`.
#' @family derived quantities
#' @export
mean_residence_time <- function(fit, method = c("closed", "numeric"), ndraws = NULL) {
  form <- fit$litterbayes$form
  closed <- rlang::arg_match(method) == "closed" && !is.na(form$mean_residence_time)
  grid <- posterior_grid(fit, ndraws)
  residence <- if (closed) {
    rep_len(evaluate_expression(form$mean_residence_time, grid), nrow(grid))
  } else {
    purrr::map_dbl(seq_len(nrow(grid)), \(row) integrate_mass(form, grid[row, ]))
  }
  grid |>
    dplyr::mutate(mean_residence_time = residence, method = if (closed) "closed" else "numeric") |>
    dplyr::select("draw", dplyr::any_of(names(form$needs)), "mean_residence_time", "method")
}

#' Tea Bag Index
#'
#' The stabilization factor \eqn{S}, rooibos labile fraction
#' \eqn{a_r = H_r(1 - S)}, and decomposition rate \eqn{k} from a [form_tbi()]
#' fit, per draw.
#'
#' `k_bounded` marks draws whose rooibos labile mass left at the last harvest
#' day \eqn{t^*} is below `eps`,
#' \deqn{a_r e^{-k t^*} < \epsilon}
#' and for those draws `k_lower` is the rate at which it equals `eps`,
#' \eqn{\ln(a_r/\epsilon)/t^*}.
#'
#' @inheritParams predict_mass
#' @param eps Labile mass fraction left at harvest below which `k` is flagged.
#' @return A tibble with `draw`, `S`, `a_r`, `k`, `k_bounded` and `k_lower`.
#' @references Keuskamp, J. A., Dingemans, B. J. J., Lehtinen, T., Sarneel,
#'   J. M., & Hefting, M. M. (2013). Tea Bag Index: a novel approach to collect
#'   uniform decomposition data across ecosystems. *Methods in Ecology and
#'   Evolution*, 4(11), 1070-1075.
#' @family derived quantities
#' @export
teabag_index <- function(fit, eps = 0.01, ndraws = NULL) {
  if (fit$litterbayes$form$id != "tbi") cli::cli_abort("{.fn teabag_index} needs a fit of form {.val tbi}.")
  harvest <- max(fit$data$days[fit$data$rooibos == 1])
  parameter_posteriors(fit, ndraws) |>
    dplyr::mutate(
      a_r = .data$Hr * (1 - .data$S),
      k_bounded = .data$a_r * exp(-.data$k * harvest) < eps,
      k_lower = dplyr::if_else(.data$k_bounded, log(.data$a_r / eps) / harvest, NA)
    ) |>
    dplyr::select("draw", "S", "a_r", "k", "k_bounded", "k_lower")
}

# Posterior draws crossed with the form's groups (e.g. both meshes) and any
# requested inputs, ready for the form's expressions
posterior_grid <- function(fit, ndraws, ...) {
  form <- fit$litterbayes$form
  tidyr::expand_grid(parameter_posteriors(fit, ndraws), !!!form$needs, ...) |>
    add_indicator(form)
}

observed_days <- function(fit, from) {
  seq(from, max(fit$data$days), length.out = 100)
}

# Day at which one draw's curve falls to its massfraction; NA if not within
# 1e5 days (~270 years)
solve_days <- function(form, values) {
  remaining <- \(days) evaluate_expression(form$mass, c(values, days = days)) - values$massfraction
  if (remaining(1e5) > 0) return(NA_real_)
  stats::uniroot(remaining, c(0, 1e5), tol = 1e-10)$root
}

# One draw's curve integrated over all time; Inf if more than 1e-8 of the mass
# is left after 1e6 days (~2700 years), as when mass levels off above zero
integrate_mass <- function(form, values) {
  mass <- \(days) evaluate_expression(form$mass, c(values, list(days = days)))
  if (mass(1e6) > 1e-8) return(Inf)
  stats::integrate(mass, 0, Inf, rel.tol = 1e-10)$value
}
