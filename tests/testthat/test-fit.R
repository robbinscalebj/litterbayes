test_that("closed and numeric derived quantities agree on a fit", {
  skip_on_cran()
  skip_if_not_installed("stanli")
  skip_if_not(
    supports_stanli(),
    "Installed brms does not support the stanli backend."
  )
  bags <- data.frame(
    days = c(0, 0, 0, rep(c(3, 7, 14, 28, 56, 112), each = 2)),
    initial_mass = 1,
    mass = c(0.97, 0.99, 0.96, 0.93, 0.95, 0.86, 0.88, 0.79, 0.76, 0.62, 0.60, 0.41, 0.44, 0.20, 0.18)
  )
  fit <- suppressMessages(lb_fit(bags, "weibull", handling_bags = TRUE, backend = "stanli", seed = 1, refresh = 0))

  closed <- time_to_massfraction(fit, ndraws = 50)
  numeric <- time_to_massfraction(fit, method = "numeric", ndraws = 50)
  expect_equal(names(closed), names(numeric))
  expect_equal(closed$days, numeric$days, tolerance = 1e-8)
  expect_equal(k_apparent(fit, massfraction = 0.5, ndraws = 50)$k_apparent,
               k_apparent(fit, massfraction = 0.5, method = "numeric", ndraws = 50)$k_apparent,
               tolerance = 1e-6)
  expect_equal(mean_residence_time(fit, ndraws = 50)$mean_residence_time,
               mean_residence_time(fit, method = "numeric", ndraws = 50)$mean_residence_time,
               tolerance = 1e-8)
  expect_equal(unique(predict_mass(fit, days = 0, ndraws = 10)$mass), 1)
})

test_that("the prior sensitivity check adds one flag column and the full table", {
  skip_on_cran()
  skip_if_not_installed("stanli")
  skip_if_not(
    supports_stanli(),
    "Installed brms does not support the stanli backend."
  )
  skip_if_not_installed("priorsense")
  bags <- data.frame(days = rep(c(3, 7, 14, 28, 56, 112), each = 2), initial_mass = 1,
                     mass = c(0.93, 0.95, 0.86, 0.88, 0.79, 0.76, 0.62, 0.60, 0.41, 0.44, 0.20, 0.18))
  fit <- lb_fit(bags, "1exp", backend = "stanli", seed = 1, refresh = 0)
  checks <- check_lb_fit(fit, prior_sensitivity = TRUE)
  expect_equal(nrow(checks), 1)
  expect_type(checks$sensitivity_flags, "character")
  expect_equal(checks$sensitivity[[1]]$quantity, c("k", "m0", "sigma", "half_life", "mean_residence_time", "k_average"))
})
