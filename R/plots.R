#' Plot a fit
#'
#' The fitted curve (posterior median and 95% interval) over the bag masses,
#' in the unit of `mass`, including handling loss. The curve is for a bag with
#' the series' mean starting mass, and each bag's mass is rescaled to that
#' starting mass.
#'
#' @inheritParams predict_mass
#' @return A ggplot.
#' @family plots
#' @export
plot_lb_fit <- function(fit, ndraws = 200) {
  form <- fit$litterbayes$form
  group <- names(form$needs)
  curve <- predict_mass(fit, normalize = FALSE, ndraws = ndraws) |>
    dplyr::summarise(
      median = stats::median(.data$mass),
      lower = stats::quantile(.data$mass, 0.025),
      upper = stats::quantile(.data$mass, 0.975),
      .by = dplyr::all_of(c(group, "days"))
    )
  bags <- fit$data
  bags$mass <- bags$massfraction * fit$litterbayes$initial_mass
  if (length(group)) {
    levels <- form$needs[[1]]
    bags[[group]] <- ifelse(bags[[levels[2]]] == 1, levels[2], levels[1])
  }

  ggplot2::ggplot(curve, ggplot2::aes(.data$days)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$lower, ymax = .data$upper), alpha = 0.25) +
    ggplot2::geom_line(ggplot2::aes(y = .data$median)) +
    ggplot2::geom_point(ggplot2::aes(y = .data$mass), data = bags) +
    (if (length(group)) ggplot2::aes(colour = .data[[group]], fill = .data[[group]])) +
    ggplot2::labs(x = "Days", y = "Mass remaining")
}

#' Plot prior curves
#'
#' Mass-loss curves drawn from the priors, to see what a set of priors implies
#' before fitting (see [lb_prior_draws()]).
#'
#' @inheritParams lb_prior_draws
#' @param n Number of curves.
#' @param days Days spanned by each curve.
#' @return A ggplot.
#' @family plots
#' @export
plot_priors <- function(form, priors = lb_default_priors(form), n = 100, days = 0:365,
                        backend = getOption("brms.backend", "rstan")) {
  form <- as_lb_form(form)
  curves <- lb_prior_draws(form, priors, n, days, backend)
  ggplot2::ggplot(curves, ggplot2::aes(.data$days, .data$mass, group = .data$draw)) +
    ggplot2::geom_line(alpha = 0.2) +
    (if (length(form$needs)) ggplot2::facet_wrap(names(form$needs))) +
    ggplot2::labs(x = "Days", y = "Mass remaining (fraction of day-0 mass)")
}
