#' Parallel double negative exponential
#'
#' Two pools decaying in parallel:
#' \deqn{M(t) = r e^{-k_1 t} + (1 - r) e^{-k_2 t}, \quad k_1 = k_2 + \Delta k}
#' where \eqn{r} is the fast pool's share of initial mass, \eqn{k_2} the slow
#' pool's rate per day, and \eqn{\Delta k > 0} how much faster the fast pool
#' decays. Writing \eqn{k_1} this way keeps the fast pool fast, so the two
#' pools can't swap labels between draws. The mean residence time is
#' \eqn{r/k_1 + (1 - r)/k_2}; time to a mass fraction has no closed form.
#'
#' @return An `lb_form`.
#' @family forms
#' @export
#' @examples
#' lb_predict_form(form_2exp(), days = c(0, 7, 90), r = 0.2, k2 = 0.005, dk = 0.3)
form_2exp <- function() {
  new_lb_form(
    id = "2exp",
    label = "Parallel double negative exponential",
    mass = "r * exp(-(k2 + dk) * days) + (1 - r) * exp(-k2 * days)",
    bounds = list(r = c(0, 1), k2 = c(0, NA), dk = c(0, NA)),
    mean_residence_time = "r / (k2 + dk) + (1 - r) / k2"
  )
}
