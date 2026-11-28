#' Single negative exponential
#'
#' Decay at a constant rate (Olson 1963):
#' \deqn{M(t) = e^{-kt}}
#' where \eqn{k} is the decay rate per day. Apparent k is constant and equal to
#' \eqn{k}, the time to reach mass fraction \eqn{x} is \eqn{-\ln(x)/k}, and the
#' mean residence time is \eqn{1/k}.
#'
#' @return An `lb_form`.
#' @references Olson, J. S. (1963). Energy storage and the balance of producers
#'   and decomposers in ecological systems. *Ecology*, 44(2), 322-331.
#' @family forms
#' @export
#' @examples
#' form_1exp()
#' lb_predict_form(form_1exp(), days = c(0, 30, 60), k = 0.02)
form_1exp <- function() {
  new_lb_form(
    id = "1exp",
    label = "Single negative exponential",
    mass = "exp(-k * days)",
    bounds = list(k = c(0, NA)),
    time_to_massfraction = "-log(massfraction) / k",
    mean_residence_time = "1 / k"
  )
}
