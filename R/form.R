# Model forms -------------------------------------------------------------------
#
# A form is math only: an expression for proportional mass remaining M(t),
# parameter bounds (support, not priors), optional closed forms, any extra data
# columns, and sampler defaults. The expression string is the single source of
# truth: it becomes the brms nonlinear formula and is evaluated in R by
# lb_curve(). Constructors are named form_<id>() and nothing else in the package
# may start with "form_": lb_forms() and string shorthand (form = "1exp") both
# rely on that convention.

#' Create a model form
#'
#' @param id Short identifier; the constructor must be named `form_<id>()`.
#' @param label Human-readable name.
#' @param expr String giving M(t) in terms of `time` and the parameters, valid
#'   in both R and a brms nonlinear formula. `NA` for planned forms.
#' @param bounds Named list of `c(lower, upper)` per parameter, `NA` = unbounded.
#'   Names define the parameters.
#' @param kapp,tx Optional closed forms as strings: apparent decay rate
#'   `-d ln M / dt` in terms of `time`, and time to reach mass fraction `x`.
#' @param needs Extra data columns the form uses, e.g. `"mesh"`.
#' @param sampler Default arguments passed on to brms when fitting.
#' @param status `"ready"` or `"planned"`.
#' @noRd
new_lb_form <- function(id, label, expr, bounds = list(), kapp = NA_character_,
                        tx = NA_character_, needs = character(), sampler = list(),
                        status = "ready") {
  pars <- as.character(names(bounds))
  if (status == "ready") {
    check_vars(expr, c(pars, "time", needs), require = pars)
    check_vars(kapp, c(pars, "time", needs))
    check_vars(tx, c(pars, "x"))
  }
  structure(
    list(
      id = id, label = label, expr = expr, pars = pars, bounds = bounds,
      kapp = kapp, tx = tx, needs = needs, sampler = sampler, status = status
    ),
    class = "lb_form"
  )
}

# Catches parameter-name drift between an expression and the declared bounds
check_vars <- function(string, allowed, require = character()) {
  if (is.na(string)) return(invisible())
  vars <- all.vars(str2lang(string))
  bad <- union(setdiff(vars, allowed), setdiff(require, vars))
  if (length(bad)) {
    cli::cli_abort("Variables in {.code {string}} don't match the form's parameters: {.val {bad}}.")
  }
  invisible()
}

# Form id or lb_form -> lb_form
as_lb_form <- function(form) {
  if (inherits(form, "lb_form")) return(form)
  ctor <- get0(paste0("form_", form), envir = topenv(), mode = "function")
  if (is.null(ctor)) {
    cli::cli_abort(c("Unknown form {.val {form}}.", i = "See {.fn lb_forms} for available forms."))
  }
  ctor()
}

# Evaluate a form string (expr, kapp, or tx) with tidyverse recycling; only the
# supplied values and base functions are visible, never the global environment
eval_form <- function(string, args) {
  eval(str2lang(string), vctrs::vec_recycle_common(!!!args), baseenv())
}

#' List available model forms
#'
#' @return A tibble with one row per form: `id` (what `form =` accepts),
#'   `label`, `pars`, and `status`. Forms with status `"planned"` are
#'   placeholders that can't be fit yet.
#' @family forms
#' @export
#' @examples
#' lb_forms()
lb_forms <- function() {
  ns <- topenv()
  ls(ns, pattern = "^form_") |>
    purrr::map(\(ctor) get(ctor, envir = ns)()) |>
    purrr::map(\(f) tibble::tibble(
      id = f$id, label = f$label, pars = paste(f$pars, collapse = ", "), status = f$status
    )) |>
    purrr::list_rbind()
}

#' Evaluate a mass-loss curve
#'
#' Proportional mass remaining for given parameter values, e.g. for simulation
#' or checking priors. Inputs follow tidyverse recycling rules: each must have
#' length 1 or the common length.
#'
#' @param form An `lb_form` or a form id from [lb_forms()].
#' @param time Time, in the units the parameters assume (days for the default
#'   priors).
#' @param ... <[`dynamic-dots`][rlang::dyn-dots]> Named parameter values, plus
#'   any columns in the form's `needs`. Splice a list with `!!!`.
#' @return Numeric vector of proportional mass remaining.
#' @family forms
#' @export
#' @examples
#' lb_curve("1exp", time = c(0, 30, 60), k = 0.02)
#' pars <- list(k = 0.02)
#' lb_curve("1exp", time = 0:5, !!!pars)
lb_curve <- function(form, time, ...) {
  form <- as_lb_form(form)
  if (form$status != "ready") {
    cli::cli_abort("Form {.val {form$id}} is {form$status} and can't be evaluated yet.")
  }
  args <- rlang::list2(time = time, ...)
  missing <- setdiff(c(form$pars, form$needs), names(args))
  if (length(missing)) {
    cli::cli_abort("Supply {.arg {missing}} for form {.val {form$id}}.")
  }
  eval_form(form$expr, args)
}

#' @export
print.lb_form <- function(x, ...) {
  bounds <- purrr::imap_chr(x$bounds, \(b, par) {
    b[is.na(b)] <- c(-Inf, Inf)[is.na(b)]
    sprintf("%s in [%s, %s]", par, b[1], b[2])
  })
  cat(
    sprintf("<lb_form> %s: %s%s\n", x$id, x$label,
            if (x$status == "ready") "" else sprintf(" [%s]", x$status)),
    if (!is.na(x$expr)) sprintf("  M(t)    = %s\n", x$expr),
    if (!is.na(x$kapp)) sprintf("  kapp(t) = %s\n", x$kapp),
    if (!is.na(x$tx))   sprintf("  t_x     = %s\n", x$tx),
    if (length(bounds)) sprintf("  pars:     %s\n", paste(bounds, collapse = ", ")),
    if (length(x$needs)) sprintf("  needs:    %s\n", paste(x$needs, collapse = ", ")),
    sep = ""
  )
  invisible(x)
}
