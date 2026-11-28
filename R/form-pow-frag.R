#' Parallel Olson-Weibull with fragmentation
#'
#' Fits paired fine- and coarse-mesh bags together. Fine-mesh bags follow
#' [form_pow()]. In coarse-mesh bags the non-leachable pool also loses mass to
#' fragmentation, which accumulates as a Hill function of time:
#' \deqn{M(t) = r e^{-k_1 t} + (1 - r) \exp\left[-\left(\frac{t}{\beta}\right)^{\alpha} - c\,\delta\,\frac{t^{\kappa}}{t^{\kappa} + \theta^{\kappa}}\right]}
#' where \eqn{c} is 1 for coarse-mesh bags and 0 for fine-mesh bags,
#' \eqn{\delta} is the maximum fragmentation loss on the log scale (the coarse
#' non-leachable pool approaches \eqn{e^{-\delta}} of the fine one),
#' \eqn{\theta} the days to half that maximum, and \eqn{\kappa \ge 1} the Hill
#' coefficient. The leachable pool is the same in both meshes. See
#' [fragmentation_rate()], [max_fragmentation_rate()] and
#' [cumulative_fragmentation()].
#'
#' Data need a `mesh` column with values `"fine"` and `"coarse"`.
#'
#' @return An `lb_form`.
#' @family forms
#' @export
#' @examples
#' lb_predict_form(form_pow_frag(), days = 60, coarse = c(0, 1),
#'                 r = 0.15, k1 = 1, alpha = 0.9, beta = 150, delta = 0.5, kappa = 2, theta = 120)
form_pow_frag <- function() {
  new_lb_form(
    id = "pow_frag",
    label = "Parallel Olson-Weibull with fragmentation",
    mass = "r * exp(-k1 * days) + (1 - r) * exp(-(days / beta)^alpha - coarse * delta * days^kappa / (days^kappa + theta^kappa))",
    bounds = list(
      r = c(0, 1), k1 = c(0, NA), alpha = c(0, NA), beta = c(0, NA),
      delta = c(0, NA), kappa = c(1, NA), theta = c(0, NA)
    ),
    needs = list(mesh = c("fine", "coarse")),
    fragmentation = list(
      cumulative = "delta * days^kappa / (days^kappa + theta^kappa)",
      pool = "(1 - r) * exp(-(days / beta)^alpha - delta * days^kappa / (days^kappa + theta^kappa))",
      peak = "theta * ((kappa - 1) / (kappa + 1))^(1 / kappa)"
    )
  )
}
