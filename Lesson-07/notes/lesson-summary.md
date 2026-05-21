# Lesson 7 — Regression Analysis

## Learning Objectives
By the end of this lesson, you will be able to:
* Describe the purpose of regression analysis and differentiate between simple and multiple regression models.
* Explain the Ordinary Least Squares (OLS) method for fitting linear models.
* Contrast $R^2$ (coefficient of determination) and Adjusted $R^2$ as measures of goodness-of-fit.
* Implement linear and stepwise regression models in R.
* Use cross-validation (training/testing splits) to assess model generalization.
* Define and compute key prediction error metrics: MAE, MAPE, and RMSE.
* Explain the concepts of dummy variables and interaction terms in multiple regression.
* Describe non-linear regression models (polynomial, logarithmic, exponential) and how to linearize them.
* Discuss Principal Component Analysis (PCA) and Factor Analysis (FA) as unsupervised dimensionality reduction techniques.

---

## Key Concepts
1. **Dependent ($Y$) vs. Independent ($X$) Variables**:
   * *Dependent*: The continuous target variable we wish to predict.
   * *Independent*: The features/predictors used to explain the target.
2. **Ordinary Least Squares (OLS)**: An optimization technique that minimizes the Sum of Squared Errors (SSE) between observed and predicted values.
3. **Overfitting**: A scenario where a regression model fits the training data too closely, capturing noise and failing to generalize to new, unseen testing data.
4. **Stepwise Regression**: An algorithmic approach that adds or removes variables based on information criteria (e.g., Akaike Information Criterion, AIC) to find the optimal subset of predictors.
5. **Dimensionality Reduction**: Shrinking the number of variables in a high-dimensional dataset while retaining the maximum amount of variance (PCA) or uncovering latent factors (Factor Analysis).

---

## Detailed Explanations by Topic

### Topic 1: Simple and Multiple Linear Regression

#### 1. Simple Linear Regression
Models the relationship between one quantitative independent variable $x$ and a dependent variable $y$:
$$Y = \beta_0 + \beta_1 x + \epsilon$$
* $\beta_0$: The intercept (value of $Y$ when $x = 0$).
* $\beta_1$: The slope (change in the average value of $y$ per 1-unit increase in $x$).
* $\epsilon$: The random error term.

#### 2. Multiple Linear Regression
Models the relationship using two or more independent variables:
$$Y = \beta_0 + \beta_1 x_1 + \beta_2 x_2 + \dots + \beta_p x_p + \epsilon$$

---

### Topic 2: Goodness-of-Fit Measures

We partition the total variation in $y$ (**SST**) into two components:
$$\text{SST} = \text{SSR} + \text{SSE}$$
* **SST (Total Sum of Squares)**: Measures total variation of observations around the mean $\bar{y}$.
* **SSR (Regression Sum of Squares)**: Variation explained by the regression model.
* **SSE (Sum of Squared Errors)**: Unexplained variation (residuals).

#### Coefficient of Determination ($R^2$)
* Represents the proportion of variance in $y$ explained by the features:
  $$R^2 = \frac{\text{SSR}}{\text{SST}} = 1 - \frac{\text{SSE}}{\text{SST}}$$
* *The Pitfall*: $R^2$ will **never decrease** when you add more independent variables, even if those variables are completely random noise.

#### Adjusted $R^2$
* Penalizes the addition of useless variables by accounting for degrees of freedom:
  $$\text{Adjusted } R^2 = 1 - \left( (1 - R^2) \frac{n - 1}{n - p - 1} \right)$$
  *(where $n$ is sample size and $p$ is the number of regressors).*

---

### Topic 3: Model Evaluation Metrics

Once predictions ($\hat{y}$) are generated on the test set, we evaluate accuracy:

| Metric | Formula | Description |
| :--- | :--- | :--- |
| **Mean Absolute Error (MAE)** | $\text{MAE} = \frac{1}{n} \sum \lvert y_i - \hat{y}_i \rvert$ | Average magnitude of the errors without direction. |
| **Mean Absolute Percentage Error (MAPE)** | $\text{MAPE} = \frac{1}{n} \sum \frac{\lvert y_i - \hat{y}_i \rvert}{y_i}$ | Average relative percentage error. Ideal for comparing across scales. |
| **Root Mean Squared Error (RMSE)** | $\text{RMSE} = \sqrt{\frac{1}{n} \sum (y_i - \hat{y}_i)^2}$ | Penalizes larger errors heavily due to the squaring term. |

---

### Topic 4: Non-Linear Regression Models

When relationships are curved, we model them using non-linear parameters:
1. **Polynomial**: $Y = \beta_0 + \beta_1 x + \beta_2 x^2 + \epsilon$
2. **Logarithmic**: $Y = \beta_0 + \beta_1 \ln(x) + \epsilon$ (models rapid initial growth that slows down).
3. **Exponential**: $Y = \beta_0 e^{\beta_1 x} \epsilon$ (models compounding growth).
   * *Linearization*: Take the natural logarithm of both sides:
     $$\ln(Y) = \ln(\beta_0) + \beta_1 x + \ln(\epsilon)$$

---

### Topic 5: Unsupervised Dimensionality Reduction

#### 1. Principal Component Analysis (PCA)
* Transforms a set of correlated variables into a smaller set of uncorrelated variables called **Principal Components (PCs)**.
* **PC1** captures the maximum possible variance in the dataset. **PC2** is orthogonal (uncorrelated) to PC1 and captures the next highest variance.
* Since it does not use a target variable $Y$, PCA is an **unsupervised** method.

#### 2. Factor Analysis (FA)
* Focuses on identifying underlying, unobserved latent variables (**factors**) that explain the correlations among observed variables (e.g., grouping test scores into a latent "intelligence" factor).

---

## Important Formulas or Functions
* **Standard Error of the Estimate**:
  $$S_{y.x} = \sqrt{\frac{\text{SSE}}{n - k}}$$
  *(where $k$ is the total number of coefficients in the model, including the intercept).*

---

## R Syntax and Examples
```R
# Fitting a Multiple Linear Regression model
model <- lm(weight ~ height + age + sex, data = train_data)
summary(model)

# Running stepwise model selection
library(MASS)
optimal_model <- step(model, direction = "both")

# Evaluating predictions
y_true <- test_data$weight
y_pred <- predict(optimal_model, newdata = test_data)

mae <- mean(abs(y_true - y_pred))
rmse <- sqrt(mean((y_true - y_pred)^2))
```

---

## Common Mistakes / Pitfalls (Slide Critiques)

### 1. Mathematical Typo in Adjusted $R^2$ Formula (Slide Page 22)
* **The Slide Error**: The slide lists the formula as: `Adj R2 = 1 - (1 - R2)(n-1/n-p-1)`.
* **The Correction**: Written this way, the formula has incorrect order of operations. The correct formula requires parentheses around the division terms:
  $$\text{Adj } R^2 = 1 - (1 - R^2) \frac{n - 1}{n - p - 1}$$

### 2. Confused SSE Formula (Slide Page 18)
* **The Slide Error**: The slide lists: `SSE (Sum of squared errors) = ∑ (y - ŷ)`.
* **The Correction**: This is incorrect. The simple sum of residuals $\sum(y_i - \hat{y}_i)$ in an OLS model is always exactly $0$. The sum of squared errors must square the residuals:
  $$\text{SSE} = \sum (y_i - \hat{y}_i)^2$$

### 3. Syntax Errors in R Function Definitions (Slide Page 43)
* **The Slide Error**: The slide displays error functions containing syntax issues: `mae<-function(a,b){round(abs(a-b)),2)}` (misplaced parenthesis and missing `mean()`).
* **The Correction**: The correct definitions are:
  ```R
  mae  <- function(a, b) { round(mean(abs(a - b)), 2) }
  mape <- function(a, b) { round(mean(abs(a - b) / a), 4) }
  rmse <- function(a, b) { round(sqrt(mean((a - b)^2)), 2) }
  ```

---

## Practical Takeaways
* Stepwise regression based on AIC (`step()`) is an excellent starting point for feature selection, but must be checked for multicollinearity (using Variance Inflation Factor, `vif()` from the `car` package).
* Do not trust a high $R^2$ value blindly on the training set. Always evaluate the model on the test set using MAE and RMSE to ensure the model generalizes.

---

## Suggested Review Questions
1. If you add 5 completely random variables to a multiple linear regression model, what will happen to the $R^2$? What will happen to the Adjusted $R^2$? Explain.
2. Given $Y = \beta_0 + \beta_1 X_1 + \beta_2 X_2 + \beta_3 X_1 X_2$. Explain how to interpret the effect of $X_1$ on $Y$ in the presence of the interaction term.
3. Compare the behavior of MAE vs. RMSE. In what situations is RMSE preferred?
4. Explain the difference between PCA and Factor Analysis.
