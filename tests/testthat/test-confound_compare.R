# Test 1: Logistic regression accuracy -----------------------

test_that("Logistic regression estimates match manual models", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = c("age", "bmi"),
    family = "binomial",
    method = "individual"
  )

  manual <- glm(
    diabetes ~ smoking + age,
    data = health_data,
    family = binomial()
  )

  expected_beta <- unname(coef(manual)["smoking"])

  actual_beta <- results$beta[results$model == "age"]

  expect_equal(actual_beta, expected_beta)

  expect_equal(
    results$estimate[results$model == "age"],
    exp(expected_beta)
  )
})


# Test 2: Linear regression accuracy -------------------------

test_that("Linear regression estimates match manual models", {

  results <- confound_compare(
    data = health_data,
    outcome = "blood_pressure",
    exposure = "smoking",
    covariates = c("age", "bmi"),
    family = "gaussian",
    method = "sequential"
  )

  manual <- lm(
    blood_pressure ~ smoking + age + bmi,
    data = health_data
  )

  expected_beta <- unname(coef(manual)["smoking"])

  actual_beta <- results$beta[
    results$model == "age + bmi"
  ]

  expect_equal(actual_beta, expected_beta)
})


# Test 3: Adjustment methods --------------------------------

test_that("Adjustment methods produce the correct models", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = c("age", "bmi", "income"),
    family = "binomial",
    method = "both"
  )

  expect_equal(nrow(results), 8)

  expect_equal(
    results$model[results$method == "individual"],
    c("Unadjusted", "age", "bmi", "income")
  )

  expect_equal(
    results$model[results$method == "sequential"],
    c("Unadjusted", "age", "age + bmi",
      "age + bmi + income")
  )
})


# Test 4: Percentage change calculations ---------------------

test_that("Percentage changes are calculated correctly", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = c("age", "bmi"),
    family = "binomial",
    method = "sequential"
  )

  expected_change <- 100 *
    (results$beta[3] - results$beta[1]) /
    results$beta[1]

  expect_equal(
    results$pct_change[3],
    expected_change
  )

  expected_previous <- 100 *
    (results$beta[3] - results$beta[2]) /
    results$beta[2]

  expect_equal(
    results$pct_change_previous[3],
    expected_previous
  )
})


# Test 5: Missing data handling ------------------------------

test_that("All models use the same complete-case sample", {

  missing_data <- health_data

  missing_data$age[1:10] <- NA

  expect_warning(
    results <- confound_compare(
      data = missing_data,
      outcome = "diabetes",
      exposure = "smoking",
      covariates = c("age", "bmi"),
      family = "binomial",
      method = "both"
    ),
    "incomplete observations removed"
  )

  expect_true(all(results$n == nrow(health_data) - 10))
})


# Test 6: Invalid inputs -------------------------------------

test_that("Invalid inputs produce informative errors", {

  expect_error(
    confound_compare(
      data = health_data,
      outcome = "nonexistent_variable",
      exposure = "smoking",
      covariates = "age"
    ),
    "do not exist"
  )

  expect_error(
    confound_compare(
      data = health_data,
      outcome = "diabetes",
      exposure = "smoking",
      covariates = "age",
      family = "poisson"
    )
  )

  expect_error(
    confound_compare(
      data = health_data,
      outcome = "blood_pressure",
      exposure = "smoking",
      covariates = "age",
      family = "binomial"
    ),
    "Binary outcome"
  )
})


# Test 7: Confidence intervals ------------------------------

test_that("Confidence intervals are calculated correctly", {

  results <- confound_compare(
    data = health_data,
    outcome = "diabetes",
    exposure = "smoking",
    covariates = "age",
    family = "binomial",
    method = "individual"
  )

  manual <- glm(
    diabetes ~ smoking + age,
    data = health_data,
    family = binomial()
  )

  beta <- coef(summary(manual))["smoking", "Estimate"]
  se <- coef(summary(manual))["smoking", "Std. Error"]

  expected_lower <- exp(beta - qnorm(0.975) * se)
  expected_upper <- exp(beta + qnorm(0.975) * se)

  expect_equal(results$conf_low[2], expected_lower)
  expect_equal(results$conf_high[2], expected_upper)
})