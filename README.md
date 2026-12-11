# confoundr

## Overview

`confoundr` is an R package designed to help researchers explore how covariate adjustment changes the estimated association between an exposure and an outcome in regression models.

The package supports both linear and logistic regression and provides tools for comparing, summarizing, and visualizing exposure estimates across different adjustment strategies.

## Rationale

In epidemiological and biostatistical analyses, researchers often fit multiple regression models to investigate the impact of adjusting for potential confounding variables.

Manually fitting these models, extracting coefficients, calculating percentage changes, and organizing results can be repetitive and time-consuming.

`confoundr` simplifies this process by automating two adjustment strategies:

- **Individual adjustment:** Each covariate is added separately to the unadjusted model.
- **Sequential adjustment:** Covariates are added cumulatively in the order specified by the user.

All models use the same complete-case analysis sample to ensure that changes in estimates are not attributable to differences in the observations included in each model.

## Installation

Install the package directly from GitHub:

```r
install.packages("devtools")

devtools::install_github("cynthiaminn/confoundR")

library(confoundr)
```

## Package Functions

| Function | Description |
|---|---|
| `confound_compare()` | Fits regression models and compares exposure estimates across adjustment strategies. |
| `confound_plot()` | Creates a forest plot displaying exposure estimates and 95% confidence intervals. |
| `confound_summary()` | Produces a formatted summary table of regression results. |

## Example Dataset

The package includes `health_data`, an example health dataset containing 1,000 observations and eight variables:

- `id`: Participant identifier
- `smoking`: Binary smoking status
- `diabetes`: Binary diabetes status
- `age`: Age
- `bmi`: Body mass index
- `income`: Income
- `sex`: Categorical sex variable
- `blood_pressure`: Continuous blood pressure measurement

To access the dataset:

```r
data(health_data)
head(health_data)
```

## Example 1: Logistic Regression

Suppose we are interested in examining the association between smoking and diabetes while adjusting for age, BMI, income, and sex.

### Compare regression models

```r
logistic_results <- confound_compare(
  data = health_data,
  outcome = "diabetes",
  exposure = "smoking",
  covariates = c("age", "bmi", "income", "sex"),
  family = "binomial",
  method = "both"
)

print(logistic_results)
```

The function returns regression coefficients, standard errors, odds ratios, 95% confidence intervals, sample sizes, and percentage changes in the exposure coefficient.

### Summarize results

```r
confound_summary(logistic_results)
```

Selected sequential adjustment results:

| Model adjustment | OR (95% CI) | Change from unadjusted |
|---|---|---:|
| Unadjusted | 3.72 (2.65, 5.21) | — |
| Age | 3.11 (2.19, 4.41) | -13.62% |
| Age + BMI | 2.54 (1.76, 3.68) | -28.96% |
| Age + BMI + Income | 1.92 (1.28, 2.87) | -50.39% |
| Age + BMI + Income + Sex | 1.86 (1.24, 2.78) | -52.87% |

The estimated odds ratio decreases from 3.72 in the unadjusted model to 1.86 in the fully adjusted model. This corresponds to a 52.87% reduction in the log-odds coefficient.

### Visualize results

```r
confound_plot(
  logistic_results,
  title = "Association Between Smoking and Diabetes"
)
```

![Logistic regression comparison](figures/logistic_comparison.png)

## Example 2: Linear Regression

The package can also be used to examine associations involving continuous outcomes.

```r
linear_results <- confound_compare(
  data = health_data,
  outcome = "blood_pressure",
  exposure = "smoking",
  covariates = c("age", "bmi", "income", "sex"),
  family = "gaussian",
  method = "both"
)

confound_summary(linear_results)

confound_plot(
  linear_results,
  title = "Association Between Smoking and Blood Pressure"
)
```

![Linear regression comparison](figures/linear_comparison.png)

## Customization

Users can select either adjustment strategy or both:

```r
method = "individual"
method = "sequential"
method = "both"
```

The number of decimal places in the summary table can also be customized:

```r
confound_summary(logistic_results, digits = 3)
```

## Statistical Considerations and Limitations

- Percentage changes are calculated on the regression coefficient scale, including the log-odds scale for logistic regression.
- Sequential adjustment results depend on the order in which covariates are specified.
- All models use a consistent complete-case analysis sample.
- Logistic regression confidence intervals are calculated using the Wald method.
- The exposure must be numeric, and binary outcomes must be coded as 0 and 1.
- Percentage changes may be unstable when the reference coefficient is close to zero.
- Changes in regression estimates do not necessarily establish causal confounding. In particular, odds ratios are non-collapsible and may change after adjustment even in the absence of confounding.

The package is intended as an exploratory tool rather than an automated method for identifying confounders.

## Testing

The package includes automated tests implemented using `testthat` to evaluate regression accuracy, adjustment strategies, confidence intervals, percentage changes, missing-data handling, input validation, plotting, and summary formatting.

Developers can run the tests using:

```r
devtools::test()
```

## Documentation

Help files and examples are available for each function:

```r
?confound_compare
?confound_plot
?confound_summary
?health_data
```

## Authors

Developed by Cynthia and Mona as part of CHL5233H: Statistical Programming and Computation in Health Data at the University of Toronto.