#' Tea Bag Index, both teas in one fit
#'
#' Green and rooibos tea bags from one site, fit jointly so a single harvest
#' is enough (Keuskamp et al. 2013). Each tea's labile fraction is its
#' hydrolysable fraction \eqn{H} minus the part stabilized, \eqn{H(1 - S)}:
#' \deqn{M_\mathrm{green}(t) = 1 - H_g (1 - S)(1 - e^{-k_g t})}
#' \deqn{M_\mathrm{rooibos}(t) = 1 - H_r (1 - S)(1 - e^{-k t})}
#' \eqn{S} is the stabilization factor and \eqn{k} the TBI decomposition rate
#' (rooibos). With one harvest, the green-tea rate \eqn{k_g} and the
#' hydrolysable fractions \eqn{H_g} and \eqn{H_r} rest on their priors; with
#' several harvests the data inform them too. See [teabag_index()].
#'
#' Data need a `tea` column with values `"green"` and `"rooibos"`. There are no
#' default priors yet: supply them to [lb_fit()].
#'
#' @return An `lb_form`.
#' @references Keuskamp, J. A., Dingemans, B. J. J., Lehtinen, T., Sarneel,
#'   J. M., & Hefting, M. M. (2013). Tea Bag Index: a novel approach to collect
#'   uniform decomposition data across ecosystems. *Methods in Ecology and
#'   Evolution*, 4(11), 1070-1075.
#' @family forms
#' @export
#' @examples
#' lb_predict_form(form_tbi(), days = 90, rooibos = c(0, 1),
#'                 S = 0.3, k = 0.01, kg = 0.1, Hg = 0.842, Hr = 0.552)
form_tbi <- function() {
  new_lb_form(
    id = "tbi",
    label = "Tea Bag Index, green and rooibos jointly",
    mass = "1 - (Hg + (Hr - Hg) * rooibos) * (1 - S) * (1 - exp(-(kg + (k - kg) * rooibos) * days))",
    bounds = list(S = c(0, 1), k = c(0, NA), kg = c(0, NA), Hg = c(0, 1), Hr = c(0, 1)),
    mean_residence_time = "Inf",
    needs = list(tea = c("green", "rooibos"))
  )
}
