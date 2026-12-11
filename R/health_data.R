#' Example Health Dataset
#'
#' An example dataset for demonstrating individual and sequential
#' covariate adjustment in linear and logistic regression models.
#'
#' @format A data frame with 1000 observations and 8 variables:
#' \describe{
#'   \item{id}{Participant identifier.}
#'   \item{smoking}{Binary smoking status, coded as 0 or 1.}
#'   \item{diabetes}{Binary diabetes status, coded as 0 or 1.}
#'   \item{age}{Numeric age variable.}
#'   \item{bmi}{Body mass index.}
#'   \item{income}{Numeric income variable.}
#'   \item{sex}{Categorical variable with Male and Female categories.}
#'   \item{blood_pressure}{Continuous blood pressure measurement.}
#' }
#'
#' @details
#' Diabetes can be used as a binary outcome for logistic regression,
#' while blood pressure can be used as a continuous outcome for
#' linear regression. Smoking serves as an example exposure.
#'
#' The dataset is intended to demonstrate the functionality of
#' confoundr.
#'
#' @examples
#' data(health_data)
#' head(health_data)
"health_data"