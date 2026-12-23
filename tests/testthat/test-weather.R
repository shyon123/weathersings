
test_that("get_forecast returns documented columns and types", {
  skip_if_offline()
  f <- get_forecast(37.87, -122.27)
  expect_named(f, c("date", "high", "low"))
  expect_s3_class(f$date, "Date")
  expect_type(f$high, "double")
  expect_type(f$low, "double")
})
test_that("one row per requested day, consecutive dates", {
  skip_if_offline()
  f <- get_forecast(37.87, -122.27, days = 5)
  expect_equal(nrow(f), 5)
  expect_true(all(diff(f$date) == 1))
})
test_that("daily high is never below daily low", {
  skip_if_offline()
  f <- get_forecast(37.87, -122.27)
  expect_true(all(f$high >= f$low))
})
#step 4
test_that("days = 1 returns a single row", {
  skip_if_offline()
  f <- get_forecast(37.87, -122.27, days = 1)
  expect_equal(nrow(f), 1)
  expect_named(f, c("date", "high", "low"))
})
#step 5
test_that("get_forecast errors clearly on bad input", {
  expect_error(get_forecast("37.87", -122.27), "`latitude` must be a single number")
  expect_error(get_forecast(c(37, 38), -122.27), "`latitude` must be a single number")
  expect_error(get_forecast(37.87, "west"), "`longitude` must be a single number")
})

#step 6
test_that("days outside 1-16 gives a clear error, not HTTP 400", {
  expect_error(get_forecast(37.87, -122.27, days = 17), "between 1 and 16")
  expect_error(get_forecast(37.87, -122.27, days = 0), "between 1 and 16")
})

# Plot function: steps 2-5
fake <- data.frame(date = as.Date("2026-11-15") + 0:2,
                   high = c(60, 62, 58), low = c(45, 47, 44))

test_that("plot_forecast returns a ggplot of the chosen column", {
  p <- plot_forecast(fake, "low")
  expect_true(inherits(p, "ggplot"))
  expect_equal(nrow(p$data), 3)
})

test_that("plot_forecast works with a single row", {
  expect_true(inherits(plot_forecast(fake[1, ], "high"), "ggplot"))
})

test_that("plot_forecast errors on a bad column", {
  expect_error(plot_forecast(fake, "rain"), "`column` must be the name of one column")
})