
test_that("Logistic regression results produce a valid plot", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = c("age", "bmi"),
    family = "binomial",
    method = "both"
  )

  p <- confound_plot(results)

  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
})


test_that("Linear regression results produce a valid plot", {

  results <- confound_compare(
    data = health_data,
    outcome = "blood_pressure",
    exposure = "smoking",
    covariates = c("age", "bmi"),
    family = "gaussian",
    method = "both"
  )

  p <- confound_plot(results)

  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
})


test_that("Plot titles can be customized", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = "age",
    family = "binomial"
  )

  p <- confound_plot(
    results,
    title = "Custom Title"
  )

  expect_equal(p$labels$title, "Custom Title")
})


test_that("Plot function rejects invalid inputs", {

  expect_error(
    confound_plot(data.frame(x = 1:10)),
    "Provide results"
  )
})