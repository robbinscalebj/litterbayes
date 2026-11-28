bags <- data.frame(
  weeks = c(0, 0, 0, 1, 4, 8),
  initial_mass = 1,
  mass = c(0.97, 0.99, 0.96, 0.81, 0.62, 0.45)
)

test_that("time is converted to days from the unit in the column name", {
  checked <- suppressMessages(lb_check_data(bags, "1exp", handling_bags = TRUE))
  expect_equal(checked$days, c(0, 0, 0, 7, 28, 56))
  expect_error(lb_check_data(data.frame(time = 1, initial_mass = 1, mass = 1), "1exp"), "named for its unit")
  expect_equal(names(lb_check_data(checked, "1exp", handling_bags = TRUE)), names(checked))
})

test_that("day-0 rows are handling bags only when declared", {
  expect_equal(nrow(suppressMessages(lb_check_data(bags, "1exp", handling_bags = TRUE))), 6)
  expect_error(suppressMessages(lb_check_data(bags, "1exp")), "handling_bags = TRUE")
  expect_message(dropped <- lb_check_data(data.frame(days = c(0, 7), initial_mass = 1, mass = c(1, 0.8)), "1exp"), "Dropped 1")
  expect_equal(dropped$days, 7)
  expect_error(lb_check_data(data.frame(days = c(0, 7), initial_mass = 1, mass = c(1, 0.8)), "1exp", handling_bags = TRUE), "measured mass")
})

test_that("paired forms need their group column", {
  mesh <- data.frame(days = c(10, 10, 30, 30), mesh = c("fine", "coarse"), initial_mass = 1, mass = 0.8)
  expect_equal(lb_check_data(mesh, "pow_frag")$coarse, c(0, 1, 0, 1))
  expect_error(lb_check_data(mesh, "tbi"), "tea")
  expect_error(lb_check_data(mesh[mesh$mesh == "fine", ], "pow_frag"), "both")
})

test_that("a single harvest warns for forms it can't identify", {
  one_date <- data.frame(days = 90, initial_mass = 1, mass = c(0.5, 0.52))
  expect_warning(lb_check_data(one_date, "weibull"), "one retrieval date")
  expect_no_warning(lb_check_data(one_date, "1exp"))
})

test_that("mass is taken relative to each bag's starting mass", {
  grams <- data.frame(days = c(7, 14), initial_mass = c(2, 4), mass = c(1.6, 3))
  expect_equal(lb_check_data(grams, "1exp")$massfraction, c(0.8, 0.75))
  expect_error(lb_check_data(grams[c("days", "mass")], "1exp"), "initial_mass")
})
