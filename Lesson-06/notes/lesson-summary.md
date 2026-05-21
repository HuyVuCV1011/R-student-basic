# Lesson 6 — Statistics for Data Science – II

## Learning Objectives
By the end of this lesson, you will be able to:
* Differentiate between Parametric and Non-Parametric statistical tests based on distribution assumptions.
* Formulate hypotheses and perform Z-tests and T-tests for population means using R.
* Conduct and interpret One-Way Analysis of Variance (ANOVA) tests in R to compare means across multiple groups.
* Describe the assumptions required for One-Way and Two-Way ANOVA.
* Perform Chi-Square tests ($\chi^2$) in R for both Goodness-of-Fit and Independence of two categorical variables.
* Interpret statistical test outputs, including $p$-values, test statistics, and critical boundaries to make data-driven decisions.

---

## Key Concepts
1. **Parametric Tests**: Tests that assume the data follows a specific probability distribution (usually normal) and evaluate parameters like the mean ($\mu$) and variance ($\sigma^2$).
2. **Non-Parametric Tests**: "Distribution-free" tests used when data is skewed or ordinal, making no strict assumptions about the population shape.
3. **ANOVA (Analysis of Variance)**: Compares the means of three or more independent groups by partitioning total variance into:
   * *Between-Group Variance*: Spread between the group averages.
   * *Within-Group Variance (Residual)*: Spread of individual observations within their groups.
4. **Chi-Square Test of Independence**: Evaluates whether an association exists between two categorical variables using a contingency table.

---

## Detailed Explanations by Topic

### Topic 1: Parametric Tests (Z-Test, T-Test, ANOVA)

#### 1. Z-Test vs. T-Test for Means
* **Z-Test**: Used when the population standard deviation ($\sigma$) is known, and the sample size is large ($n \ge 30$).
  * *Formula*: $Z = \frac{\bar{X} - \mu_0}{\sigma / \sqrt{n}}$
  * *In R*: `pnorm(x, mean, sd)` finds cumulative normal probabilities.
* **T-Test**: Used when the population standard deviation ($\sigma$) is unknown (must be estimated using sample standard deviation $s$) or the sample size is small.
  * *Formula*: $t = \frac{\bar{X} - \mu_0}{s / \sqrt{n}}$
  * *In R*: `qt(p, df)` computes percentiles/quantiles of the Student's t-distribution. `t.test()` performs standard t-tests.

#### 2. One-Way ANOVA
* **Hypotheses**:
  * $H_0: \mu_1 = \mu_2 = \dots = \mu_k$ (All group means are equal).
  * $H_1$: At least one group mean is different.
* **The F-Ratio**:
  $$F = \frac{\text{Mean Square Between (MSB)}}{\text{Mean Square Within (MSW)}}$$
  Under $H_0$, this ratio follows an $F$-distribution with degrees of freedom:
  $$\text{df}_{\text{numerator}} = k - 1 \quad \text{and} \quad \text{df}_{\text{denominator}} = n - k$$
* **Assumptions**:
  1. Independence of observations.
  2. Normal distribution within each group.
  3. Homogeneity of variances (homoscedasticity across groups).

---

### Topic 2: Non-Parametric Tests (Chi-Square)

When data violates normality assumptions or is strictly categorical, we use non-parametric tests.

#### The Chi-Square ($\chi^2$) Test
Evaluates counts (frequencies) instead of continuous parameters:

```mermaid
graph TD
    A[Chi-Square Tests] --> B(Goodness of Fit:<br/>Compares sample distribution to assumed distribution)
    A --> C(Independence:<br/>Compares two categorical variables in contingency table)
```

1. **Goodness of Fit**:
   * Evaluates if a sample matches a theoretical distribution.
   * $\text{df} = k - 1$ (where $k$ is the number of categories).
2. **Test of Independence**:
   * Evaluates if two categorical variables (e.g., smoking habits and exercise levels) are related.
   * Uses contingency tables (cross-tabs).
   * $\text{df} = (r - 1)(c - 1)$ (where $r$ is rows, $c$ is columns).
   * Expected Frequency Formula for Cell $(i, j)$:
     $$E_{ij} = \frac{\text{Row } i \text{ Total} \times \text{Column } j \text{ Total}}{\text{Grand Total}}$$

---

## Important Formulas or Functions
* **Chi-Square Test Statistic**:
  $$\chi^2 = \sum \frac{(O_i - E_i)^2}{E_i}$$
  *(Where $O_i$ is the observed frequency and $E_i$ is the expected frequency).*
* **Degrees of Freedom ($df$)**:
  * T-Distribution: $df = n - 1$
  * One-Way ANOVA: $df_B = k - 1$, $df_W = n - k$
  * Chi-Square Test of Independence: $df = (r - 1)(c - 1)$

---

## R Syntax and Examples

### 1. Running Z-Test Probabilities
```R
# Finding percentage of scores >= 84 (Mean = 72, SD = 15.2)
pnorm(84, mean = 72, sd = 15.2, lower.tail = FALSE)
```

### 2. Performing One-Way ANOVA
```R
# Long format data frame
sales_data <- data.frame(
  Sales = c(22, 42, 44, 52, 45, 37, 52, 33, 8, 47, 43, 32),
  Group = factor(rep(c("Item1", "Item2"), each = 6))
)

# Run ANOVA
fit <- aov(Sales ~ Group, data = sales_data)
summary(fit)
```

### 3. Performing Chi-Square Test
```R
# Create matrix contingency table
contingency_table <- matrix(c(9, 10, 7, 11, 9, 31, 12, 8, 3), nrow = 3, byrow = TRUE)
chisq.test(contingency_table)
```

---

## Common Mistakes / Pitfalls (Slide Critiques)

### 1. Confusing Parameter Labeling in T-Test Formula (Slide Page 13)
* **The Slide Error**: The slide lists $\sigma$ as "Standard Deviation" under the T-test section, but prints the formula with $s$.
* **The Correction**: By definition, a T-test is used because the population standard deviation $\sigma$ is **unknown**. In the formula $t = \frac{\bar{X} - \mu}{s/\sqrt{n}}$, $s$ represents the **sample** standard deviation. Using $\sigma$ in this context is a conceptual error.

### 2. Broken Code / Missing Package Context (Slide Page 46)
* **The Slide Error**: The slide displays garbage text for the contingency table command: `OiErar\(M$66) OoaGtKHM$66paFNaJH KHaG(VXrYH\)`.
* **The Correction**: The code intended to load the student survey dataset from the `MASS` package. The correct syntax is:
  ```R
  library(MASS)
  tbl <- table(survey$Smoke, survey$Exer)
  chisq.test(tbl)
  ```

### 3. Outdated ANOVA Reshaping Practices (Slide Pages 25–27)
* **The Slide Error**: The slides teach ANOVA by reading wide data, transposing it as a matrix, collapsing it into a vector, and manually generating factor levels using `gl()`.
* **The Correction**: This method is complex and error-prone. Modern R practices use tidy, long data frames. Reshaping wide data using base R's `stack()` or `tidyr::pivot_longer()` makes the code much cleaner and easier to understand.

---

## Practical Takeaways
* Always check the assumptions of parametric tests first (e.g., using Shapiro-Wilk's test for normality and Levene's test for homoscedasticity). If these assumptions are violated, switch to non-parametric equivalents (like Mann-Whitney for t-test, or Kruskal-Wallis for ANOVA).
* When interpreting a test output in R, look at the $p$-value:
  * If $p$-value $< \alpha$ (typically $0.05$): Reject $H_0$ (statistically significant effect).
  * If $p$-value $\ge \alpha$: Fail to reject $H_0$ (no significant difference).

---

## Suggested Review Questions
1. When is a Chi-Square test of independence preferred over a t-test? Compare the types of variables analyzed.
2. Given $F_{\text{calc}} = 2.54$ with $df_1 = 2$ and $df_2 = 15$. Find the $p$-value using R's `pf()` distribution function.
3. Why does violating the equal variance assumption invalidate a One-way ANOVA? What test can be used if variances are unequal?
4. Explain how to compute the expected frequencies for a $3 \times 3$ contingency table manually.

---

## Short Glossary of Important Terms
* **Parametric**: Statistical methods assuming data follows a specific distribution.
* **Non-Parametric**: Distribution-free statistical methods.
* **Contingency Table**: A grid showing the frequency distribution of categorical variables.
* **F-Distribution**: The continuous probability distribution of the ratio of two independent chi-square variables.
* **gl()**: A base R function used to generate factor levels by specifying pattern repetitions.
* **aov()**: The base R function used to fit Analysis of Variance models.
