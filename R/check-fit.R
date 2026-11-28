#' Check a fit's sampling and prior sensitivity
#'
#' Sampler and convergence diagnostics for one fit, as one row.
#'
#' With `prior_sensitivity = TRUE`, adds priorsense's power-scaling sensitivity
#' (Kallioinen et al. 2024) for each parameter and for the half-life, mean
#' residence time, and average decay rate between the first and last
#' retrievals, per group for paired forms. Derived quantities that are missing
#' or infinite for any draw are left out.
#'
#' @param fit A fit from [lb_fit()].
#' @param prior_sensitivity Also check prior sensitivity? Needs priorsense.
#' @return A one-row tibble: `divergences`, `max_treedepth_hits`, `max_rhat`,
#'   `min_ess_bulk` and `min_ess_tail`. With `prior_sensitivity = TRUE`, also
#'   `sensitivity_flags`, the flagged quantities with their diagnoses, and
#'   `sensitivity`, a list column holding priorsense's table.
#' @references Kallioinen, N., Paananen, T., Bürkner, P.-C., & Vehtari, A.
#'   (2024). Detecting and diagnosing prior and likelihood sensitivity with
#'   power-scaling. *Statistics and Computing*, 34, 57.
#' @family fitting
#' @export
check_lb_fit <- function(fit, prior_sensitivity = FALSE) {
  parameters <- grep("^b_|^sigma$", posterior::variables(fit), value = TRUE)
  sampler <- brms::nuts_params(fit)
  max_depth <- brms::control_params(fit)$max_treedepth
  convergence <- posterior::as_draws_df(fit, variable = parameters) |>
    posterior::summarise_draws("rhat", "ess_bulk", "ess_tail")
  checks <- tibble::tibble(
    divergences = sum(sampler$Value[sampler$Parameter == "divergent__"]),
    max_treedepth_hits = sum(sampler$Value[sampler$Parameter == "treedepth__"] >= max_depth),
    max_rhat = max(convergence$rhat),
    min_ess_bulk = min(convergence$ess_bulk),
    min_ess_tail = min(convergence$ess_tail)
  )
  if (!prior_sensitivity) return(checks)

  rlang::check_installed("priorsense", "to check prior sensitivity.")
  derived <- derived_draws(fit)
  sensitivity <- priorsense::powerscale_sensitivity(
    fit,
    variable = c(parameters, posterior::variables(derived)),
    prediction = \(...) derived
  ) |>
    tibble::as_tibble() |>
    dplyr::mutate(quantity = parameter_name(.data$variable), .keep = "unused", .before = 1)
  flagged <- dplyr::filter(sensitivity, .data$diagnosis != "-")
  dplyr::mutate(
    checks,
    sensitivity_flags = paste(sprintf("%s (%s)", flagged$quantity, flagged$diagnosis), collapse = "; "),
    sensitivity = list(sensitivity)
  )
}

# Half-life, mean residence time and average k between the first and last
# retrievals, one column per quantity (and group), as draws aligned with the
# fit's posterior draws so priorsense can power-scale them. Quantities that are
# missing or infinite for some draws are left out.
derived_draws <- function(fit) {
  group <- names(fit$litterbayes$form$needs)
  retrievals <- fit$data$days[fit$data$days > 0]
  quantities <- list(
    half_life = time_to_massfraction(fit, massfraction = 0.5) |> dplyr::rename(value = "days"),
    mean_residence_time = mean_residence_time(fit) |> dplyr::rename(value = "mean_residence_time"),
    k_average = k_average(fit, from = min(retrievals), to = max(retrievals)) |>
      dplyr::rename(value = "k_average")
  ) |>
    purrr::map(\(estimate) dplyr::select(estimate, "draw", dplyr::any_of(group), "value")) |>
    purrr::list_rbind(names_to = "quantity") |>
    tidyr::unite("quantity", "quantity", dplyr::any_of(group)) |>
    tidyr::pivot_wider(names_from = "quantity", values_from = "value") |>
    dplyr::select("draw", dplyr::where(\(values) all(is.finite(values))))

  posterior::as_draws_df(fit) |>
    tibble::as_tibble() |>
    dplyr::select(".chain", ".iteration", ".draw") |>
    dplyr::left_join(quantities, by = c(.draw = "draw")) |>
    posterior::as_draws_df()
}

#' Posterior draws of the parameters
#'
#' One row per posterior draw, with parameters under their own names (`k`,
#' `alpha`, `m0`, ...) instead of brms's (`b_k_Intercept`).
#'
#' @param fit A fit from [lb_fit()].
#' @param ndraws Number of draws to keep, evenly spaced through the posterior,
#'   at most all of them. The same `ndraws` always picks the same draws, so
#'   results from different functions can be joined by `draw`. `NULL` keeps
#'   all.
#' @return A tibble with a `draw` column and one column per parameter.
#' @family fitting
#' @export
parameter_posteriors <- function(fit, ndraws = NULL) {
  draws <- posterior::as_draws_df(fit, variable = c("^b_", "^sigma$"), regex = TRUE) |>
    tibble::as_tibble() |>
    dplyr::rename_with(parameter_name) |>
    dplyr::select(draw = ".draw", !dplyr::starts_with("."))
  if (is.null(ndraws)) return(draws)
  dplyr::slice(draws, round(seq(1, nrow(draws), length.out = min(ndraws, nrow(draws)))))
}

# brms's name for a nonlinear parameter (b_k_Intercept) -> the form's (k)
parameter_name <- function(name) {
  sub("^b_(.*)_Intercept$", "\\1", name)
}
