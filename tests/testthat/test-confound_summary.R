
test_that("Logistic regression summaries are formatted correctly", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = c("age", "bmi"),
    family = "binomial",
    method = "both"
  )

  output <- confound_summary(results)

  expect_s3_class(output, "data.frame")

  expect_equal(nrow(output), nrow(results))

  expect_true("OR (95% CI)" %in% names(output))

  expect_equal(output$N, results$n)

  expect_equal(
    output[["Change from unadjusted"]][1],
    "-"
  )
})


test_that("Linear regression summaries use the correct label", {

  results <- confound_compare(
    data = health_data,
    outcome = "blood_pressure",
    exposure = "smoking",
    covariates = "age",
    family = "gaussian"
  )

  output <- confound_summary(results)

  expect_true(
    "Coefficient (95% CI)" %in% names(output)
  )
})


test_that("Decimal places can be customized", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = "age",
    family = "binomial"
  )

  output <- confound_summary(results, digits = 3)

  expected <- sprintf(
    "%.3f (%.3f, %.3f)",
    results$estimate[1],
    results$conf_low[1],
    results$conf_high[1]
  )

  expect_equal(output[["OR (95% CI)"]][1], expected)
})


test_that("Summary function rejects invalid inputs", {

  expect_error(
    confound_summary(data.frame(x = 1:10)),
    "Provide results"
  )

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = "age",
    family = "binomial"
  )

  expect_error(
    confound_summary(results, digits = -1),
    "digits must be"
  )

  expect_error(
    confound_summary(results, digits = 1.5),
    "digits must be"
  )
})