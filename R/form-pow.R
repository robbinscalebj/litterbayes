#' Parallel Olson-Weibull
#'
#' A fast leachable pool decaying exponentially, in parallel with a Weibull
#' curve for the rest of the litter:
#' \deqn{M(t) = r e^{-k_1 t} + (1 - r) e^{-(t/\beta)^\alpha}}
#' where \eqn{r} is the leachable share of initial mass, \eqn{k_1} the leaching
#' rate per day, and \eqn{\alpha} and \eqn{\beta} as in [form_weibull()]. The
#' mean residence time is \eqn{r/k_1 + (1 - r)\,\beta\,\Gamma(1 + 1/\alpha)};
#' time to a mass fraction has no closed form.
#'
#' @return An `lb_form`.
#' @family forms
#' @export
#' @examples
#' lb_predict_form(form_pow(), days = c(0, 3, 60), r = 0.15, k1 = 1, alpha = 0.9, beta = 150)
form_pow <- function() {
  new_lb_form(
    id = "pow",
    label = "Parallel Olson-Weibull",
    mass = "r * exp(-k1 * days) + (1 - r) * exp(-(days / beta)^alpha)",
    bounds = list(r = c(0, 1), k1 = c(0, NA), alpha = c(0, NA), beta = c(0, NA)),
    mean_residence_time = "r / k1 + (1 - r) * beta * gamma(1 + 1 / alpha)"
  )
}
