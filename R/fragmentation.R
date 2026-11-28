#' Fragmentation rate
#'
#' The fragmentation rate of the non-leachable pool in coarse-mesh bags, per
#' unit of that pool's mass and per day, from a [form_pow_frag()] fit. With
#' cumulative fragmentation \eqn{H(t)} (see [cumulative_fragmentation()]), the
#' instantaneous rate is
#' \deqn{H'(t) = \delta\,\frac{\kappa\,\theta^{\kappa}\,t^{\kappa - 1}}{(t^{\kappa} + \theta^{\kappa})^2}}
#' and the average rate from day \eqn{t_1} to \eqn{t_2} is
#' \deqn{\frac{H(t_2) - H(t_1)}{t_2 - t_1}}
#' With `method = "closed"`, \eqn{H'(t)} is the exact derivative from
#' [stats::D()]; with `"numeric"`, a central difference with a step of
#' \eqn{10^{-4}} days. The average needs no method.
#'
#' @inheritParams k_apparent
#' @param days Days at which to give the instantaneous rate. `NULL` gives 100
#'   days spanning the observed series.
#' @param from,to Start and end of a window, in days, to give the average rate
#'   over instead.
#' @return A tibble with `draw`, `days`, `fragmentation_rate` and `method`; or,
#'   with `from` and `to`, `draw`, `from`, `to` and `fragmentation_rate`.
#' @family fragmentation
#' @export
fragmentation_rate <- function(fit, days = NULL, from = NULL, to = NULL,
                               method = c("closed", "numeric"), ndraws = NULL) {
  fragmentation <- form_fragmentation(fit)
  method <- rlang::arg_match(method)
  draws <- parameter_posteriors(fit, ndraws)
  if (is.null(from) && is.null(to)) {
    grid <- tidyr::expand_grid(draws, days = days %||% observed_days(fit, from = 0))
    return(
      grid |>
        dplyr::mutate(fragmentation_rate = fragmentation_hazard(fragmentation, grid, method), method = method) |>
        dplyr::select("draw", "days", "fragmentation_rate", "method")
    )
  }
  if (!is.null(days) || is.null(from) || is.null(to)) {
    cli::cli_abort("For an average rate give both {.arg from} and {.arg to}, and no {.arg days}.")
  }
  cumulative_at <- \(at) evaluate_expression(fragmentation$cumulative, dplyr::mutate(draws, days = at))
  draws |>
    dplyr::mutate(from = from, to = to, fragmentation_rate = (cumulative_at(to) - cumulative_at(from)) / (to - from)) |>
    dplyr::select("draw", "from", "to", "fragmentation_rate")
}

#' Maximum fragmentation rate
#'
#' The highest instantaneous fragmentation rate \eqn{H'(t)} (see
#' [fragmentation_rate()]) and the day it occurs. With `method = "closed"` the
#' day is
#' \deqn{t_\mathrm{max} = \theta \left(\frac{\kappa - 1}{\kappa + 1}\right)^{1/\kappa}}
#' which is day 0 when \eqn{\kappa = 1}. With `"numeric"` it is found with
#' [stats::optimize()] between day 0 and ten times the last retrieval day, and
#' the rate there is a central difference.
#'
#' @inheritParams k_apparent
#' @return A tibble with `draw`, `days`, `fragmentation_rate` and `method`.
#' @family fragmentation
#' @export
max_fragmentation_rate <- function(fit, method = c("closed", "numeric"), ndraws = NULL) {
  fragmentation <- form_fragmentation(fit)
  method <- rlang::arg_match(method)
  draws <- parameter_posteriors(fit, ndraws)
  peak <- if (method == "closed") {
    evaluate_expression(fragmentation$peak, draws)
  } else {
    purrr::map_dbl(seq_len(nrow(draws)), \(row) {
      rate <- \(days) fragmentation_hazard(fragmentation, c(draws[row, ], days = days), "numeric")
      stats::optimize(rate, c(0, 10 * max(fit$data$days)), maximum = TRUE)$maximum
    })
  }
  peaks <- dplyr::mutate(draws, days = peak)
  peaks |>
    dplyr::mutate(fragmentation_rate = fragmentation_hazard(fragmentation, peaks, method), method = method) |>
    dplyr::select("draw", "days", "fragmentation_rate", "method")
}

#' Cumulative fragmentation
#'
#' How much of the coarse-mesh bags' non-leachable pool fragmentation has
#' removed by each day, from a [form_pow_frag()] fit, in two forms:
#' * `cumulative_fragmentation`, on the log scale,
#'   \deqn{H(t) = \delta\,\frac{t^{\kappa}}{t^{\kappa} + \theta^{\kappa}}}
#'   The coarse non-leachable pool is the fine one times \eqn{e^{-H(t)}}, and
#'   \eqn{H(t)} approaches \eqn{\delta}.
#' * `fragmented_mass`, the mass fragmentation has removed, as a fraction of
#'   the mass at day 0,
#'   \deqn{\int_0^t H'(u)\,(1 - r)\,e^{-(u/\beta)^\alpha - H(u)}\,du}
#'   computed with [stats::integrate()].
#'
#' @inheritParams k_apparent
#' @param days Days at which to evaluate. `NULL` gives the retrieval days.
#' @return A tibble with `draw`, `days`, `cumulative_fragmentation` and
#'   `fragmented_mass`.
#' @family fragmentation
#' @export
cumulative_fragmentation <- function(fit, days = NULL, ndraws = NULL) {
  fragmentation <- form_fragmentation(fit)
  retrieval_days <- sort(unique(fit$data$days[fit$data$days > 0]))
  grid <- tidyr::expand_grid(parameter_posteriors(fit, ndraws), days = days %||% retrieval_days)
  fragmented <- purrr::map_dbl(seq_len(nrow(grid)), \(row) {
    values <- as.list(grid[row, ])
    flux <- \(u) {
      at <- utils::modifyList(values, list(days = u))
      fragmentation_hazard(fragmentation, at, "closed") * evaluate_expression(fragmentation$pool, at)
    }
    stats::integrate(flux, 0, values$days)$value
  })
  grid |>
    dplyr::mutate(
      cumulative_fragmentation = evaluate_expression(fragmentation$cumulative, grid),
      fragmented_mass = fragmented
    ) |>
    dplyr::select("draw", "days", "cumulative_fragmentation", "fragmented_mass")
}

form_fragmentation <- function(fit) {
  fit$litterbayes$form$fragmentation %||%
    cli::cli_abort("Fragmentation needs a paired-mesh fit (form {.val pow_frag}).")
}

# Instantaneous fragmentation rate H'(t) for parameter values and days
fragmentation_hazard <- function(fragmentation, values, method) {
  if (method == "closed") {
    return(evaluate_expression(deparse1(stats::D(str2lang(fragmentation$cumulative), "days")), values))
  }
  lower <- pmax(values$days - 1e-4, 0)
  upper <- values$days + 1e-4
  cumulative_at <- \(at) {
    evaluate_expression(fragmentation$cumulative, utils::modifyList(as.list(values), list(days = at)))
  }
  (cumulative_at(upper) - cumulative_at(lower)) / (upper - lower)
}

#' Lecerf's mean fragmentation rate
#'
#' The mean litter fragmentation rate of Lecerf (2017), from single negative
#' exponential fits ([form_1exp()]) to the fine- and coarse-mesh bags of the
#' same litter, fit separately. With their rates \eqn{k_f} and \eqn{k_c}, per
#' draw:
#' \deqn{\bar{\lambda}_F = k_c - \frac{k_f - k_c}{\ln k_f - \ln k_c}}
#' which is the mean of Lecerf's instantaneous rate
#' \eqn{\lambda_F(t) = k_c - k_f e^{(k_c - k_f)t}} from day 0 to
#' \deqn{t^* = \frac{\ln k_f - \ln k_c}{k_f - k_c}}
#' the day \eqn{\lambda_F(t)} reaches zero. Draws of the two fits are paired in
#' order.
#'
#' @param fine,coarse [form_1exp()] fits from [lb_fit()] to the fine- and
#'   coarse-mesh bags.
#' @param ndraws Number of draws, evenly spaced. `NULL` uses as many as the
#'   fit with fewer draws has.
#' @return A tibble with `draw`, `t_star` and `lecerf_lambda`.
#' @references Lecerf, A. (2017). Methods for estimating the effect of
#'   litterbag mesh size on decomposition. *Ecological Modelling*, 362, 65-68.
#' @family fragmentation
#' @export
lecerf_lambda <- function(fine, coarse, ndraws = NULL) {
  fits <- list(fine = fine, coarse = coarse)
  if (!all(purrr::map_lgl(fits, \(fit) identical(fit$litterbayes$form$id, "1exp")))) {
    cli::cli_abort("{.fn lecerf_lambda} needs {.val 1exp} fits to the fine and coarse bags.")
  }
  ndraws <- ndraws %||% min(purrr::map_int(fits, posterior::ndraws))
  k_f <- parameter_posteriors(fine, ndraws)$k
  k_c <- parameter_posteriors(coarse, ndraws)$k
  tibble::tibble(
    draw = seq_len(ndraws),
    t_star = (log(k_f) - log(k_c)) / (k_f - k_c),
    lecerf_lambda = k_c - (k_f - k_c) / (log(k_f) - log(k_c))
  )
}
