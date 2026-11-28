test_that("prior strings become Stan data, matched to the model's parameters", {
  pars <- lb_model_pars(form_1exp(), sigma = "split")
  prior <- as_brms_prior(lb_default_priors("1exp"), pars)
  expect_setequal(prior$prior$nlpar, c("k", "m0", "tau", "sf"))
  expect_equal(prior$stanvars$lbp_k_1$sdata, -5)
  expect_equal(prior$stanvars$lbp_k_2$sdata, 1.5)
  expect_match(prior$prior$prior[prior$prior$nlpar == "k"], "lognormal\\(lbp_k_1, lbp_k_2\\)")
})

test_that("every parameter needs exactly one prior", {
  pars <- lb_model_pars(form_1exp(), sigma = "constant")
  expect_error(as_brms_prior(dplyr::filter(lb_default_priors("1exp"), par != "k"), pars), "No prior")
  expect_error(lb_default_priors("tbi"), "no \"weak\" default priors")
})

test_that("handling bags summarize into m0 and tau priors", {
  handling <- c(0.97, 0.99, 0.96, 0.98, 0.95)
  rows <- lb_handling_priors(handling, initial_mass = 1)
  expect_equal(rows$par, c("m0", "tau"))
  expect_match(rows$prior[1], sprintf("normal\\(%.4g, ", mean(handling)))
})
