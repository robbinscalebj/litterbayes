#' Mass-loss forms
#'
#' A form is the math of one mass-loss curve: an expression for the
#' proportion of initial mass remaining after `days`, its parameters and their
#' bounds, and closed-form expressions for derived quantities where they exist.
#' Pass a form, or its id, to [lb_fit()] and the other functions.
#'
#' @return A tibble with one row per form: `id` (what `form =` accepts),
#'   `label`, `mass` (the expression for mass remaining), `parameters`, and
#'   `needs` (the extra data column a form uses, if any).
#' @family forms
#' @export
#' @examples
#' lb_forms()
lb_forms <- function() {
  available_forms() |>
    purrr::map(\(form) tibble::tibble(
      id = form$id,
      label = form$label,
      mass = form$mass,
      parameters = paste(names(form$bounds), collapse = ", "),
      needs = paste(names(form$needs), collapse = ", ")
    )) |>
    purrr::list_rbind()
}

#' Evaluate a form's mass-loss curve
#'
#' Proportion of initial mass remaining for given parameter values, without
#' fitting anything. Useful for seeing how parameters shape a curve.
#'
#' @param form An `lb_form` or a form id from [lb_forms()].
#' @param days Days since deployment.
#' @param ... Named parameter values. Forms with a group column also take its
#'   0/1 indicator, e.g. `coarse = 1` for coarse-mesh bags.
#' @return Numeric vector of proportional mass remaining.
#' @family forms
#' @export
#' @examples
#' lb_predict_form("1exp", days = c(0, 30, 60), k = 0.02)
#' lb_predict_form("weibull", days = 0:5, alpha = 0.8, beta = 120)
lb_predict_form <- function(form, days, ...) {
  evaluate_expression(as_lb_form(form)$mass, list(days = days, ...))
}

new_lb_form <- function(id, label, mass, bounds, time_to_massfraction = NA_character_,
                        mean_residence_time = NA_character_, needs = list(), fragmentation = NULL) {
  structure(
    list(
      id = id, label = label, mass = mass, bounds = bounds,
      time_to_massfraction = time_to_massfraction,
      mean_residence_time = mean_residence_time,
      needs = needs,
      fragmentation = fragmentation
    ),
    class = "lb_form"
  )
}

available_forms <- function() {
  list(form_1exp(), form_2exp(), form_weibull(), form_pow(), form_pow_frag(), form_asym(), form_tbi())
}

as_lb_form <- function(form) {
  if (inherits(form, "lb_form")) return(form)
  forms <- available_forms()
  ids <- purrr::map_chr(forms, "id")
  if (!rlang::is_string(form) || !form %in% ids) {
    cli::cli_abort("{.arg form} must be one of {.val {ids}}, not {.val {form}}.")
  }
  forms[[match(form, ids)]]
}

# Expressions see only the supplied values and base R, never the global environment
evaluate_expression <- function(expression, values) {
  eval(str2lang(expression), values, baseenv())
}

# Forms like pow_frag and tbi model two groups of bags in one fit, coded in the
# expression by a 0/1 indicator named after the second level (coarse, rooibos)
add_indicator <- function(data, form) {
  if (length(form$needs) == 0) return(data)
  levels <- form$needs[[1]]
  dplyr::mutate(data, !!levels[2] := as.numeric(.data[[names(form$needs)]] == levels[2]))
}

#' @export
print.lb_form <- function(x, ...) {
  cat(x$label, " (", x$id, ")\n  mass = ", x$mass, "\n", sep = "")
  invisible(x)
}
