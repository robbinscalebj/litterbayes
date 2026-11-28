#' Asymptotic (limit-value) exponential
#'
#' Only a fraction \eqn{a} of the litter decomposes, at rate \eqn{k} per day;
#' the rest stays:
#' \deqn{M(t) = 1 - a(1 - e^{-kt})}
#' Mass never falls below \eqn{1 - a}, so the time to reach a lower mass
#' fraction is undefined (`NA`) and the mean residence time is infinite. Above
#' \eqn{1 - a}, the time to reach mass fraction \eqn{x} is
#' \eqn{-\ln(1 - (1 - x)/a)/k}.
#'
#' @return An `lb_form`.
#' @family forms
#' @export
#' @examples
#' lb_predict_form(form_asym(), days = c(0, 90, 1000), a = 0.6, k = 0.02)
form_asym <- function() {
  new_lb_form(
    id = "asym",
    label = "Asymptotic exponential",
    mass = "1 - a * (1 - exp(-k * days))",
    bounds = list(a = c(0, 1), k = c(0, NA)),
    time_to_massfraction = "-log(1 - (1 - massfraction) / a) / k",
    mean_residence_time = "Inf"
  )
}
