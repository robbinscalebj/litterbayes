#' Compare forms fit to one series by exact cross-validation
#'
#' Refits each model once per left-out bag (`by = "bag"`, exact leave-one-out)
#' or per left-out retrieval date (`by = "date"`), with [brms::kfold()], and
#' compares their expected log predictive density (elpd) with
#' [loo::loo_compare()]. The refits are exact, not the importance-sampling
#' approximation of `loo()`. `weight` holds stacking weights (Yao et al. 2018),
#' for [average_over_forms()] or [brms::pp_average()].
#'
#' @param ... Fits from [lb_fit()] on the same data, named as you want them
#'   labelled, e.g. `pow = fit_pow, weibull = fit_weibull`.
#' @param by Leave out one `"bag"` at a time or one `"date"` (all bags
#'   retrieved that day).
#' @return A tibble with one row per fit, best first: `form`, `elpd_diff`,
#'   `se_diff`, `elpd`, `se_elpd`, stacking `weight`, and with loo 2.9 or later
#'   its `p_worse` and `diag_diff` (which flags comparisons on fewer than 100
#'   observations).
#' @references Sivula, T., Magnusson, M., Matamoros, A. A., & Vehtari, A.
#'   (2025). Uncertainty in Bayesian leave-one-out cross-validation based model
#'   comparison. *Bayesian Analysis*.
#'
#'   Yao, Y., Vehtari, A., Simpson, D., & Gelman, A. (2018). Using stacking to
#'   average Bayesian predictive distributions. *Bayesian Analysis*, 13(3),
#'   917-1007.
#' @family model comparison
#' @export
compare_lb_fits <- function(..., by = c("bag", "date")) {
  fits <- rlang::dots_list(..., .named = TRUE)
  by <- rlang::arg_match(by)
  if (length(unique(purrr::map_int(fits, \(fit) nrow(fit$data)))) > 1) {
    cli::cli_abort("All fits must use the same bags; check {.arg handling_bags} matches across fits.")
  }
  folds <- if (by == "bag") "loo" else as.integer(factor(fits[[1]]$data$days))
  cv <- purrr::map(fits, \(fit) suppressMessages(brms::kfold(fit, folds = folds, refresh = 0, silent = 2)))
  weights <- purrr::map(cv, \(x) x$pointwise[, "elpd_kfold"]) |>
    purrr::reduce(cbind) |>
    loo::stacking_weights() |>
    as.numeric() |>
    rlang::set_names(names(fits))

  comparison <- as.data.frame(loo::loo_compare(cv))
  # loo < 2.9 names models in the row names; later versions in a `model` column
  comparison$model <- comparison$model %||% rownames(comparison)
  comparison |>
    tibble::as_tibble() |>
    dplyr::select(
      form = "model", "elpd_diff", "se_diff", elpd = "elpd_kfold", se_elpd = "se_elpd_kfold",
      dplyr::any_of(c("p_worse", "diag_diff"))
    ) |>
    dplyr::mutate(weight = weights[.data$form])
}

#' Average a derived quantity over forms
#'
#' Pools one derived quantity (e.g. half-life) computed from several forms,
#' taking from each form a share of its draws equal to its weight, as
#' [brms::posterior_average()] does for parameters.
#'
#' @param ... Results of one derived-quantity function, one per form, named
#'   as in `weights`, e.g. `pow = half_life_pow, weibull = half_life_weibull`.
#' @param weights Named weights summing to 1, e.g. from [compare_lb_fits()]:
#'   `tibble::deframe(comparison[c("form", "weight")])`.
#' @return The inputs' rows for the kept draws, with a `form` column.
#' @family model comparison
#' @export
average_over_forms <- function(..., weights) {
  estimates <- rlang::dots_list(..., .named = TRUE)
  unweighted <- setdiff(names(estimates), names(weights))
  if (length(unweighted)) cli::cli_abort("No weight for {.val {unweighted}}; name the estimates as in {.arg weights}.")
  purrr::imap(estimates, \(estimate, form) {
    draws <- unique(estimate$draw)
    keep <- draws[round(seq(1, length(draws), length.out = round(weights[[form]] * length(draws))))]
    dplyr::filter(estimate, .data$draw %in% keep) |> dplyr::mutate(form = form)
  }) |>
    purrr::list_rbind() |>
    dplyr::relocate("form")
}
