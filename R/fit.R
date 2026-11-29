#' Fit a mass-loss curve to one series
#'
#' Fits a form to one decomposition series with brms, using the package's
#' default priors unless you supply your own. The result is a regular
#' `brmsfit`, so brms functions such as `pp_check()`, `kfold()` and
#' `pp_average()` work on it; the derived-quantity functions
#' ([k_apparent()], [time_to_massfraction()], ...) use the form stored with it.
#'
#' @param data One series, one row per bag; see [lb_check_data()] for the
#'   columns and how starting mass enters the model.
#' @param form An `lb_form` or form id (see [lb_forms()]).
#' @param priors Prior rows, as from [lb_default_priors()].
#' @param family `"gaussian"` (default): normal error. `"lognormal"`:
#'   multiplicative error; the curve is then the median.
#' @param handling_bags Are the day-0 rows handling bags? See
#'   [lb_check_data()].
#' @param sigma `"constant"` (default): one residual SD for the series, a
#'   fraction of starting mass. `"split"`: handling error, a fraction
#'   \eqn{\tau} of each bag, plus field scatter \eqn{s_f} after day 0:
#'   \eqn{\sigma = \sqrt{(\tau\, m_0 M(t))^2 + s_f^2}}. Gaussian only.
#' @param backend `"rstan"` (default) or `"stanli"`, passed to [brms::brm()].
#'   With rstan, each model structure is compiled once per machine and reused
#'   (see [lb_cache_dir()]); stanli needs no compilation. Set
#'   `options(brms.backend = "stanli")` to use it everywhere.
#' @param ... Passed to [brms::brm()], e.g. `chains`, `iter`, `seed`, or
#'   `control` (default `list(adapt_delta = 0.99)`).
#' @return A `brmsfit`, with the form and fitting choices in `$litterbayes`.
#' @family fitting
#' @export
#' @examples
#' \dontrun{
#' bags <- data.frame(
#'   days = rep(c(3, 7, 14, 28, 56, 112), each = 3),
#'   initial_mass = 1,
#'   mass = c(0.93, 0.95, 0.94, 0.86, 0.88, 0.85, 0.79, 0.76, 0.80,
#'            0.62, 0.60, 0.65, 0.41, 0.44, 0.39, 0.20, 0.18, 0.23)
#' )
#' fit <- lb_fit(bags, "weibull", backend = "stanli")
#' time_to_massfraction(fit, massfraction = 0.5)
#' }
lb_fit <- function(data, form, priors = lb_default_priors(form), family = "gaussian",
                   handling_bags = FALSE, sigma = "constant",
                   backend = getOption("brms.backend", "rstan"), ...) {

  if (backend == "stanli" && !supports_stanli()) {
    stop(
      paste(
        "backend = 'stanli' requires a version of brms with stanli support.",
        "Install development brms with:",
        "remotes::install_github('paul-buerkner/brms')"
      ),
      call. = FALSE
    )
  }

  form <- as_lb_form(form)
  family <- rlang::arg_match(family, c("gaussian", "lognormal"))
  sigma <- rlang::arg_match(sigma, c("split", "constant"))
  data <- lb_check_data(data, form, handling_bags)
  prior <- as_brms_prior(priors, lb_model_pars(form, sigma))
  formula <- lb_formula(form, family, sigma)
  # sample_prior is always passed on: a cached model compiled for prior draws
  # has the same Stan code, and update() would otherwise keep its setting
  sampling <- utils::modifyList(list(control = list(adapt_delta = 0.99), sample_prior = "no"), list(...))

  fit <- if (backend == "rstan") {
    template <- compiled_template(formula, data, prior, sampling$sample_prior, form)
    rlang::exec(stats::update, template, newdata = data, stanvars = prior$stanvars, recompile = FALSE, !!!sampling)
  } else {
    rlang::exec(brms::brm, formula, data = data, prior = prior$prior, stanvars = prior$stanvars,
                backend = backend, !!!sampling)
  }
  fit$litterbayes <- list(
    form = form, family = family, handling_bags = handling_bags, sigma = sigma,
    initial_mass = mean(data$initial_mass)
  )
  fit
}

#' Where compiled models are cached
#'
#' With the rstan backend, each model structure (form, family, error model and
#' prior distributions) is compiled once and saved here; later fits reuse it.
#' `lb_cache_clear()` deletes the saved models, e.g. after updating brms or
#' rstan.
#'
#' @return `lb_cache_dir()`: the cache folder's path. `lb_cache_clear()`: the
#'   deleted files, invisibly.
#' @family fitting
#' @export
lb_cache_dir <- function() {
  path <- tools::R_user_dir("litterbayes", "cache")
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  path
}

#' @rdname lb_cache_dir
#' @export
lb_cache_clear <- function() {
  files <- list.files(lb_cache_dir(), full.names = TRUE)
  unlink(files)
  invisible(files)
}

# An unsampled rstan fit with the compiled model, keyed by its Stan code. Prior
# values are Stan data, so they don't change the code or trigger a compile.
compiled_template <- function(formula, data, prior, sample_prior, form) {
  code <- brms::stancode(formula, data = data, prior = prior$prior, stanvars = prior$stanvars,
                         sample_prior = sample_prior)
  path <- file.path(lb_cache_dir(), paste0(rlang::hash(code), ".rds"))
  if (file.exists(path)) return(readRDS(path))

  cli::cli_inform("Compiling the {.val {form$id}} model; later fits with this structure reuse it.")
  template <- suppressMessages(brms::brm(
    formula, data = data, prior = prior$prior, stanvars = prior$stanvars,
    sample_prior = sample_prior, chains = 0, backend = "rstan", silent = 2
  ))
  # Written under a temporary name and renamed, so an interrupted save never
  # leaves a broken file in the cache
  unfinished <- tempfile(tmpdir = lb_cache_dir(), fileext = ".partial")
  saveRDS(template, unfinished)
  file.rename(unfinished, path)
  template
}

# Check if current brms install supports stanli
supports_stanli <- function() {
  backend_choices <- utils::getFromNamespace("backend_choices", "brms")
  "stanli" %in% backend_choices()
}
