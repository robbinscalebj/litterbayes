test_that("every form starts at full mass", {
  for (id in lb_forms()$id) {
    values <- purrr::map(as_lb_form(id)$bounds, \(bounds) 0.5)
    mass <- do.call(lb_predict_form, c(list(form = id, days = 0, coarse = 1, rooibos = 1), values))
    expect_equal(mass, 1, info = id)
  }
})

test_that("closed forms match numerical solutions", {
  values <- list(k = 0.02, r = 0.2, k2 = 0.005, dk = 0.3, alpha = 0.8, beta = 120, k1 = 1, a = 0.7,
                 massfraction = 0.4)
  for (form in list(form_1exp(), form_2exp(), form_weibull(), form_pow(), form_asym())) {
    if (!is.na(form$time_to_massfraction)) {
      expect_equal(solve_days(form, values), evaluate_expression(form$time_to_massfraction, values),
                   tolerance = 1e-8, info = form$id)
    }
    expect_equal(integrate_mass(form, values), evaluate_expression(form$mean_residence_time, values),
                 tolerance = 1e-8, info = form$id)
  }
})

test_that("the asymptotic form never reaches mass below 1 - a", {
  values <- list(a = 0.6, k = 0.02, massfraction = 0.3)
  expect_true(is.na(solve_days(form_asym(), values)))
  expect_true(is.nan(suppressWarnings(evaluate_expression(form_asym()$time_to_massfraction, values))))
})

test_that("the fragmentation rate's closed forms match numerical ones", {
  fragmentation <- form_pow_frag()$fragmentation
  values <- list(delta = 0.6, kappa = 2, theta = 100)
  rates <- c(values, days = list(c(5, 50, 200)))
  expect_equal(fragmentation_hazard(fragmentation, rates, "closed"), fragmentation_hazard(fragmentation, rates, "numeric"),
               tolerance = 1e-6)
  rate_at <- \(days) fragmentation_hazard(fragmentation, c(values, days = days), "closed")
  expect_equal(evaluate_expression(fragmentation$peak, values), optimize(rate_at, c(0, 1000), maximum = TRUE)$maximum,
               tolerance = 1e-4)
})
