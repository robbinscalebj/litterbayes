# The default priors. This table is the only place default prior values live:
# change a default by editing its row. `prior` is a brms prior in Stan's
# parameterization, e.g. lognormal(mu, sigma) on the log scale and
# gamma(shape, rate). Parameter bounds come from each form, not this table.
# Rows with form "all" apply to every form. Units are days, so rates are per
# day. Rows marked "working value" are placeholders until the priors are
# rebuilt from the synthesis. Tea Bag Index (tbi) priors are deliberately
# absent until then.
default_priors <- tibble::tribble(
  ~form,      ~set,          ~par,      ~prior,                ~note,
  "all",      "all",         "sigma",   "normal(0, 0.1)",      "residual SD, fraction of starting mass (log scale for lognormal); working value",
  "all",      "all",         "m0",      "normal(1, 0.05)",     "share of starting mass left at day 0, after handling; working value",
  "all",      "all",         "tau",     "normal(0, 0.05)",     "handling error as a fraction of the bag, split error; working value",
  "all",      "all",         "sf",      "normal(0, 0.1)",      "field residual SD after day 0, split error; working value",

  "1exp",     "weak",        "k",       "lognormal(-5, 1.5)",  "median 0.0067/d, half-life ~103 d; working value",

  "2exp",     "weak",        "r",       "beta(1.5, 8)",        "fast pool share; working value",
  "2exp",     "weak",        "k2",      "lognormal(-5, 1.5)",  "slow pool rate, as 1exp k; working value",
  "2exp",     "weak",        "dk",      "lognormal(-1, 1)",    "fast minus slow rate, median 0.37/d; working value",

  "weibull",  "weak",        "alpha",   "gamma(1, 0.2)",       "working value",
  "weibull",  "weak",        "beta",    "lognormal(5.5, 1)",   "median 245 d; working value",

  "pow",      "weak",        "r",       "beta(1.5, 8)",        "leachable share > 0.5 very unlikely",
  "pow",      "weak",        "k1",      "lognormal(-1, 0.5)",  "median 0.37/d; working value",
  "pow",      "weak",        "alpha",   "gamma(1, 0.2)",       "working value",
  "pow",      "weak",        "beta",    "lognormal(5, 1.5)",   "median 148 d; working value",

  "pow",      "informative", "r",       "beta(1.5, 8)",        "leachable share > 0.5 very unlikely",
  "pow",      "informative", "k1",      "lognormal(0.2, 0.1)", "95% of leachable mass gone in ~2.5 d",
  "pow",      "informative", "alpha",   "gamma(1, 0.2)",       "working value",
  "pow",      "informative", "beta",    "lognormal(5, 1.5)",   "median 148 d; working value",

  "pow_frag", "weak",        "r",       "beta(1.5, 8)",        "as pow",
  "pow_frag", "weak",        "k1",      "lognormal(-1, 0.5)",  "as pow; working value",
  "pow_frag", "weak",        "alpha",   "gamma(1, 0.2)",       "as pow; working value",
  "pow_frag", "weak",        "beta",    "lognormal(5, 1.5)",   "as pow; working value",
  "pow_frag", "weak",        "delta",   "normal(0, 1)",        "maximum fragmentation loss, log scale; half-normal, median 0.67; working value",
  "pow_frag", "weak",        "kappa",   "lognormal(0.5, 0.5)", "Hill coefficient, at least 1; median ~1.8 after truncation; working value",
  "pow_frag", "weak",        "theta",   "lognormal(5, 1)",     "days to half the maximum, median 148 d; working value",

  "asym",     "weak",        "a",       "beta(8, 2)",          "decomposable share, mean 0.8; working value",
  "asym",     "weak",        "k",       "lognormal(-4, 1.5)",  "median 0.018/d; working value"
)
