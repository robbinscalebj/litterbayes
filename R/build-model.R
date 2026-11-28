#' Check data for a fit
#'
#' Checks one series' data against a form and returns it ready to fit. [lb_fit()]
#' calls this for you; call it yourself to check many series before fitting.
#'
#' @section Columns:
#' One row per bag.
#' * A time column named for its unit: `days`, `weeks`, `months` or `years`.
#'   Other units are converted to `days`, which all priors assume.
#' * `mass`: dry mass remaining at retrieval, e.g. in grams. Don't correct for
#'   handling loss.
#' * `initial_mass`: the bag's starting dry mass, in the same unit as `mass`.
#'   See "Starting mass".
#' * `mesh` (`"fine"` and `"coarse"`) for [form_pow_frag()], `tea` (`"green"`
#'   and `"rooibos"`) for [form_tbi()].
#'
#' @section Starting mass:
#' Each bag's mass is modeled as
#' \deqn{m_i = s_i\, m_0\, M(t_i) + \varepsilon_i}
#' where \eqn{s_i} is the bag's starting mass (`initial_mass`), \eqn{m_0} the
#' share of it left at day 0, after handling, and \eqn{M(t)} the form's curve.
#' Derived quantities are relative to \eqn{s_i m_0}, so handling loss isn't
#' counted as decomposition.
#' * With each bag's own `initial_mass`, every bag starts from its own mass.
#' * With one starting mass for the whole series, give the same
#'   `initial_mass` for every bag: e.g. the nominal fill mass, or 1 when `mass`
#'   is already a proportion of starting mass.
#'
#' With gaussian error the error SDs scale with \eqn{s_i}, so `sigma`, `tau`
#' and `sf` are fractions of starting mass and the default priors apply in any
#' unit. This model has the same posterior as one fit to
#' `mass / initial_mass`, which is how it is fit (the `massfraction` column).
#'
#' @section Day-0 rows and handling bags:
#' With `handling_bags = FALSE`, day-0 rows must have `mass` equal to
#' `initial_mass` and are dropped, since they carry no information; \eqn{m_0}
#' rests on its prior and the retrievals. With `handling_bags = TRUE`, day-0
#' rows are handling bags: bags taken to the site and straight back, entered
#' with their measured mass, which inform \eqn{m_0}. Their spread can also
#' become a prior, with [lb_handling_priors()].
#'
#' @inheritParams lb_fit
#' @return `data` with its time column converted to `days`, plus
#'   `massfraction` (`mass / initial_mass`), the form's group indicator (e.g.
#'   `coarse`), and `field` (0 for day-0 rows, 1 otherwise), minus day-0 rows
#'   when `handling_bags = FALSE`. It can be passed to [lb_fit()] as is.
#' @family fitting
#' @export
#' @examples
#' bags <- data.frame(
#'   weeks = c(0, 0, 0, 1, 4, 8),
#'   initial_mass = c(3.02, 2.95, 3.10, 2.98, 3.05, 3.01),
#'   mass = c(2.93, 2.92, 2.98, 2.41, 1.89, 1.35)
#' )
#' lb_check_data(bags, "1exp", handling_bags = TRUE)
lb_check_data <- function(data, form, handling_bags = FALSE) {
  form <- as_lb_form(form)
  days_per_unit <- c(days = 1, weeks = 7, months = 365.25 / 12, years = 365.25)
  unit <- intersect(names(data), names(days_per_unit))
  if (length(unit) != 1) {
    cli::cli_abort("{.arg data} needs one time column named for its unit: {.or {.field {names(days_per_unit)}}}.")
  }
  if (!all(c("mass", "initial_mass") %in% names(data))) {
    cli::cli_abort(c(
      "{.arg data} needs {.field mass} and {.field initial_mass} columns, in the same unit.",
      i = "Use {.code initial_mass = 1} when {.field mass} is already a proportion of starting mass."
    ))
  }
  if (anyNA(data[c(unit, "mass", "initial_mass")])) {
    cli::cli_abort("{.field {unit}}, {.field mass} and {.field initial_mass} can't have missing values.")
  }
  if (any(data[[unit]] < 0) || any(data$initial_mass <= 0)) {
    cli::cli_abort("{.field {unit}} can't be negative and {.field initial_mass} must be positive.")
  }
  for (column in names(form$needs)) {
    if (!column %in% names(data) || !setequal(data[[column]], form$needs[[column]])) {
      cli::cli_abort("Form {.val {form$id}} needs a {.field {column}} column with both {.val {form$needs[[column]]}}.")
    }
  }

  if (unit != "days") {
    data$days <- data[[unit]] * days_per_unit[[unit]]
    data[[unit]] <- NULL
    cli::cli_inform("Converted {unit} to days.")
  }
  data$massfraction <- data$mass / data$initial_mass
  data$field <- as.numeric(data$days > 0)
  data <- add_indicator(data, form)

  retrieval_days <- unique(data$days[data$days > 0])
  if (length(retrieval_days) == 1 && !form$id %in% c("1exp", "tbi")) {
    cli::cli_warn(c(
      "With one retrieval date, only {.val 1exp} and {.val tbi} are identified.",
      i = "{.val {form$id}} will rest on its priors."
    ))
  }

  day0 <- data$days == 0
  if (handling_bags) {
    if (any(day0) && all(data$massfraction[day0] == 1)) {
      cli::cli_abort(c(
        "Every day-0 row has {.field mass} equal to {.field initial_mass}.",
        i = "Enter each handling bag's measured mass, or use {.code handling_bags = FALSE}."
      ))
    }
    if (!any(day0)) cli::cli_inform("No handling bags at day 0: {.field m0} rests on its prior and the retrievals.")
    return(data)
  }
  if (!all(data$massfraction[day0] == 1)) {
    cli::cli_abort(c(
      "Day-0 rows have {.field mass} different from {.field initial_mass}.",
      i = "If they are handling bags, set {.code handling_bags = TRUE}."
    ))
  }
  if (any(day0)) {
    cli::cli_inform(c(
      "Dropped {sum(day0)} day-0 row{?s} with {.field mass} equal to {.field initial_mass}.",
      i = "{.field m0} rests on its prior and the retrievals."
    ))
  }
  data[!day0, ]
}

#' Parameters of a fitted model
#'
#' Every parameter the model will have, with its brms class and bounds: the
#' form's own, `m0`, and `sigma`, or `tau` and `sf` when the error is split.
#' Priors are matched to these by name.
#' @noRd
lb_model_pars <- function(form, sigma) {
  bounds <- c(
    form$bounds,
    list(m0 = c(0, NA)),
    if (sigma == "split") list(tau = c(0, NA), sf = c(0, NA))
  )
  tibble::tibble(
    par = names(bounds),
    class = "b",
    lb = purrr::map_dbl(bounds, 1),
    ub = purrr::map_dbl(bounds, 2)
  ) |>
    dplyr::bind_rows(if (sigma == "constant") tibble::tibble(par = "sigma", class = "sigma", lb = 0, ub = NA))
}

#' The brms formula for a form
#'
#' Models each bag's mass as a fraction of its starting mass (`massfraction`,
#' see [lb_check_data()]); the curve is multiplied by `m0`, the share left at
#' day 0. Lognormal error models log mass, so the curve is the median. Split
#' error gives each bag \eqn{\sigma = \sqrt{(\tau\, m_0 M(t))^2 + s_f^2}}, with
#' the field term switched off for day-0 bags.
#' @noRd
lb_formula <- function(form, family, sigma) {
  if (sigma == "split" && family != "gaussian") {
    cli::cli_abort("{.code sigma = \"split\"} needs {.code family = \"gaussian\"}.")
  }
  curve <- paste0("m0 * (", form$mass, ")")
  nlpars <- dplyr::filter(lb_model_pars(form, sigma), .data$class == "b")$par
  formula <- brms::bf(
    stats::as.formula(paste("massfraction ~", if (family == "lognormal") paste0("log(", curve, ")") else curve)),
    stats::as.formula(paste(paste(nlpars, collapse = " + "), "~ 1")),
    nl = TRUE
  )
  if (sigma == "constant") return(formula + brms::brmsfamily(family))

  formula +
    brms::nlf(stats::as.formula(paste0("sigma ~ sqrt((tau * ", curve, ")^2 + field * sf^2)"))) +
    brms::brmsfamily("gaussian", link_sigma = "identity")
}
