#' Compare exposure estimates across regression models
#'
#' Explores changes in exposure estimates through individual and
#' sequential covariate adjustment using a consistent complete-case
#' analysis sample.
#'
#' @param data A data frame containing the analysis variables.
#' @param outcome Character string specifying the numeric outcome.
#'   Binary outcomes must be coded as 0 and 1.
#' @param exposure Character string specifying the numeric exposure.
#' @param covariates Character vector of adjustment variables.
#' @param family Regression family: "gaussian" or "binomial".
#' @param method Adjustment method: "individual", "sequential",
#'   or "both".
#'
#' @return A data frame containing exposure coefficients, estimates,
#'   standard errors, confidence intervals, sample sizes and
#'   percentage changes in coefficients.
#'
#' @details Percentage changes are calculated on the coefficient
#'   scale. For logistic regression, displayed estimates and
#'   confidence intervals are exponentiated to odds ratios.
#'   Changes in estimates do not establish causal confounding.
#'   All models use the same complete-case analysis sample.
#'   Sequential adjustment follows the order of the supplied covariates.
#'   Logistic regression confidence intervals use the Wald method.
#'   Odds ratios are non-collapsible, so changes after adjustment
#'   may occur even in the absence of confounding.
#' 
#'#' @examples
#' # Logistic regression with both adjustment strategies
#' results <- confound_compare(
#'   data = health_data,
#'   outcome = "diabetes",
#'   exposure = "smoking",
#'   covariates = c("age", "bmi", "income", "sex"),
#'   family = "binomial",
#'   method = "both"
#' )
#' print(results)
#'
#' # Linear regression with sequential adjustment
#' confound_compare(
#'   data = health_data,
#'   outcome = "blood_pressure",
#'   exposure = "smoking",
#'   covariates = c("age", "bmi"),
#'   family = "gaussian",
#'   method = "sequential"
#' )
#'
#' @export

confound_compare <- function(
    data,
    outcome,
    exposure,
    covariates,
    family = "gaussian",
    method = "both"
) {

  # 1. Validate inputs ----------------------------------------

  family <- match.arg(family, c("gaussian", "binomial"))

  method <- match.arg(
    method,
    c("both", "individual", "sequential")
  )

  if (!is.data.frame(data)) {
    stop("data must be a data frame.")
  }

  if (!is.character(outcome) || length(outcome) != 1 ||
      !is.character(exposure) || length(exposure) != 1 ||
      !is.character(covariates) || length(covariates) == 0) {
    stop("Specify one outcome, one exposure and at least one covariate.")
  }

  variables <- c(outcome, exposure, covariates)

  if (anyNA(variables) ||
      !all(variables %in% names(data))) {
    stop("One or more specified variables do not exist.")
  }

  if (anyDuplicated(variables)) {
    stop("Outcome, exposure and covariates must be distinct.")
  }

  if (any(make.names(variables) != variables) ||
      any(variables == ".")) {
    stop("Please use standard R variable names.")
  }

  # 2. Create consistent analysis sample ---------------------

  analysis_data <- as.data.frame(data)[, variables, drop = FALSE]

  analysis_data <- analysis_data[
    stats::complete.cases(analysis_data), ,
    drop = FALSE
  ]

  analysis_data <- droplevels(analysis_data)

  n_removed <- nrow(data) - nrow(analysis_data)

  if (nrow(analysis_data) == 0) {
    stop("No complete observations are available.")
  }

  if (n_removed > 0) {
    warning(n_removed, " incomplete observations removed.")
  }

  if (!is.numeric(analysis_data[[outcome]]) ||
      !is.numeric(analysis_data[[exposure]])) {
    stop("Outcome and exposure must be numeric.")
  }

  if (length(unique(analysis_data[[exposure]])) < 2) {
    stop("Exposure must have variation.")
  }

  if (family == "binomial" &&
      !setequal(unique(analysis_data[[outcome]]), c(0, 1))) {
    stop("Binary outcome must contain both 0 and 1.")
  }

  # 3. Helper function for fitting models ---------------------

  fit_model <- function(adjustment = character(0)) {

    model_formula <- stats::reformulate(
      c(exposure, adjustment),
      response = outcome
    )

    if (family == "gaussian") {

      model <- stats::lm(
        model_formula,
        data = analysis_data
      )

    } else {

      model <- stats::glm(
        model_formula,
        data = analysis_data,
        family = stats::binomial()
      )

      if (!model$converged) {
        stop("Logistic regression failed to converge.")
      }
    }

    if (model$rank < length(stats::coef(model)) ||
        model$df.residual <= 0) {
      stop("Model parameters cannot be reliably estimated.")
    }

    # Extract exposure coefficient and standard error

    coefficients <- stats::coef(summary(model))

    beta <- coefficients[exposure, "Estimate"]
    se <- coefficients[exposure, "Std. Error"]

    # Calculate 95% confidence interval

    critical <- if (family == "gaussian") {
      stats::qt(0.975, df = model$df.residual)
    } else {
      stats::qnorm(0.975)
    }

    lower <- beta - critical * se
    upper <- beta + critical * se

    # Convert logistic regression results to odds ratios

    if (family == "binomial") {
      estimate <- exp(beta)
      lower <- exp(lower)
      upper <- exp(upper)
    } else {
      estimate <- beta
    }

    # Create a results row

    data.frame(
      model = if (length(adjustment) == 0) {
        "Unadjusted"
      } else {
        paste(adjustment, collapse = " + ")
      },
      beta = beta,
      se = se,
      estimate = estimate,
      conf_low = lower,
      conf_high = upper,
      n = stats::nobs(model),
      measure = if (family == "binomial") {
        "OR"
      } else {
        "Coefficient"
      }
    )
  }

  # 4. Fit the unadjusted model -------------------------------

  unadjusted <- fit_model()

  results <- list()

  # 5. Individual adjustment ---------------------------------

  if (method %in% c("individual", "both")) {

    individual <- do.call(
      rbind,
      c(list(unadjusted),
        lapply(covariates, fit_model))
    )

    individual$method <- "individual"

    results$individual <- individual
  }

  # 6. Sequential adjustment ---------------------------------

  if (method %in% c("sequential", "both")) {

    sequential_models <- lapply(
      seq_along(covariates),
      function(i) {
        fit_model(covariates[seq_len(i)])
      }
    )

    sequential <- do.call(
      rbind,
      c(list(unadjusted), sequential_models)
    )

    sequential$method <- "sequential"

    results$sequential <- sequential
  }

  # 7. Calculate percentage changes --------------------------

  percent_change <- function(current, reference) {

    change <- rep(NA_real_, length(current))
    reference <- rep_len(reference, length(current))

    valid <- is.finite(current) &
      is.finite(reference) &
      abs(reference) >= 1e-8

    change[valid] <- 100 *
      (current[valid] - reference[valid]) /
      reference[valid]

    return(change)
  }

  if (abs(unadjusted$beta) < 1e-8) {
    warning("Unadjusted coefficient is near zero.")
  }

  results <- lapply(results, function(x) {

    # Change relative to unadjusted model

    x$pct_change <- percent_change(
      x$beta,
      unadjusted$beta
    )

    x$pct_change[1] <- NA_real_

    # Change relative to preceding sequential model

    x$pct_change_previous <- NA_real_

    if (x$method[1] == "sequential") {

      previous_beta <- c(NA_real_, utils::head(x$beta, -1))

      x$pct_change_previous <- percent_change(
        x$beta,
        previous_beta
      )
    }

    return(x)
  })

  # 8. Combine and return results ----------------------------

  final_results <- do.call(rbind, results)

  rownames(final_results) <- NULL

  return(final_results)
}