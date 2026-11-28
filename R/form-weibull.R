#' Weibull
#'
#' Mass remaining follows a Weibull survival curve (Cornwell & Weedon 2014):
#' \deqn{M(t) = e^{-(t/\beta)^\alpha}}
#' where \eqn{\beta} is a scale in days (mass remaining is \eqn{e^{-1}} at
#' \eqn{t = \beta}) and \eqn{\alpha} a shape: below 1 decay slows over time,
#' above 1 it speeds up. The time to reach mass fraction \eqn{x} is
#' \eqn{\beta(-\ln x)^{1/\alpha}} and the mean residence time is
#' \eqn{\beta\,\Gamma(1 + 1/\alpha)}.
#'
#' @return An `lb_form`.
#' @references Cornwell, W. K., & Weedon, J. T. (2014). Decomposition
#'   trajectories of diverse litter types: a model selection analysis.
#'   *Methods in Ecology and Evolution*, 5(2), 173-182.
#' @family forms
#' @export
#' @examples
#' lb_predict_form(form_weibull(), days = c(0, 30, 120), alpha = 0.8, beta = 150)
form_weibull <- function() {
  new_lb_form(
    id = "weibull",
    label = "Weibull",
    mass = "exp(-(days / beta)^alpha)",
    bounds = list(alpha = c(0, NA), beta = c(0, NA)),
    time_to_massfraction = "beta * (-log(massfraction))^(1 / alpha)",
    mean_residence_time = "beta * gamma(1 + 1 / alpha)"
  )
}
