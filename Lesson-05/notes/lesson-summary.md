# Lesson 5 — Statistics for Data Science – I

## Learning Objectives
By the end of this lesson, you will be able to:
* Define a statistical hypothesis and distinguish between Null ($H_0$) and Alternative ($H_1$) hypotheses.
* Explain the purpose of data sampling and its role in making population-level inferences.
* Outline the four possible outcomes of a hypothesis test and construct a standard Decision Error Matrix.
* Differentiate between Type I error ($\alpha$) and Type II error ($\beta$), including their practical implications (Producer's vs. Consumer's risk).
* Calculate and interpret the Confidence Level, Significance Level ($\alpha$), and the Power of a Test ($1-\beta$).
* Analyze the factors that affect the statistical power of a hypothesis test.

---

## Key Concepts
1. **Statistical Hypothesis**: A statement or assertion about the true value of an unknown population parameter (e.g., population mean $\mu$ or proportion $p$).
2. **The Null Hypothesis ($H_0$)**: The hypothesis of "no effect," "no difference," or status quo. It is set up for possible rejection.
3. **The Alternative Hypothesis ($H_1$)**: The complementary hypothesis to the null, representing the effect or change we are testing for.
4. **Type I Error ($\alpha$)**: Rejecting the null hypothesis when it is actually true (False Positive).
5. **Type II Error ($\beta$)**: Failing to reject the null hypothesis when it is actually false (False Negative).
6. **Power of the Test ($1-\beta$)**: The probability of correctly rejecting the null hypothesis when it is false (True Positive rate).

---

## Detailed Explanations by Topic

### Topic 1: Statistical Hypotheses and Types

Hypothesis testing is a structured, scientific method used in business to make decisions under uncertainty (e.g., launching a new product only if the projected market share is $\ge 15\%$).

#### Statistical Definitions of Hypotheses
* **Null Hypothesis ($H_0$)**: Always written with an equality sign ($=$, $\ge$, or $\le$). It is assumed true until statistical evidence proves otherwise.
  * *Example*: $H_0: \mu = 100$ (The population average score is 100).
* **Alternative Hypothesis ($H_1$ or $H_a$)**: The complement of $H_0$, written with an inequality sign ($\ne$, $>$, or $<$ ). It dictates whether a test is one-tailed or two-tailed:
  * $H_1: \mu \ne 100$ (Two-tailed: checks for difference in both directions).
  * $H_1: \mu > 100$ (Right-tailed: checks for an increase).
  * $H_1: \mu < 100$ (Left-tailed: checks for a decrease).

---

### Topic 2: Data Sampling and Decision Making

Since studying an entire population is usually impossible or too expensive, we analyze a representative subset of data points (**Data Sampling**). We use the sample statistic to draw inferences about the unknown population parameter.

#### The Decision Error Matrix
Every hypothesis test has four possible outcomes depending on the true state of nature and our decision:

| Decision / State of Nature | $H_0$ is Actually TRUE | $H_0$ is Actually FALSE |
| :--- | :--- | :--- |
| **Fail to Reject $H_0$ (Accept)** | **Correct Decision**<br/>Probability: $1 - \alpha$ (Confidence Level) | **Type II Error ($\beta$)**<br/>(False Negative / Consumer's Risk) |
| **Reject $H_0$** | **Type I Error ($\alpha$)**<br/>(False Positive / Producer's Risk) | **Correct Decision**<br/>Probability: $1 - \beta$ (Power of Test) |

#### Types of Errors
1. **Type I Error (Alpha, $\alpha$)**:
   * *Definition*: Rejecting $H_0$ when it is true.
   * *Analogy*: Convicting an innocent person.
   * *Business Context*: **Producer's Risk** (e.g., a factory rejects a good batch of parts, wasting money).
2. **Type II Error (Beta, $\beta$)**:
   * *Definition*: Accepting/failing to reject $H_0$ when it is false.
   * *Analogy*: Letting a guilty person go free.
   * *Business Context*: **Consumer's Risk** (e.g., a factory accepts a defective batch, sending bad products to customers).

---

### Topic 3: Confidence, Significance, and Power

#### 1. Level of Significance ($\alpha$)
* The probability of committing a Type I error.
* Set *prior* to data collection. Typically set to $5\%$ ($0.05$) or $1\%$ ($0.01$).
* Choosing a lower significance level (e.g., $1\%$ instead of $5\%$) reduces the risk of a false positive but increases the risk of a false negative ($\beta$).

#### 2. Confidence Level ($1 - \alpha$)
* The probability that the test correctly concludes $H_0$ should not be rejected when it is indeed true.
* Expressed as a percentage: $(1-\alpha) \times 100\%$. E.g., a $95\%$ confidence level.

#### 3. Power of a Test ($1 - \beta$)
* The probability of correctly rejecting the null hypothesis when it is false.
* It measures the sensitivity of the test in detecting a true effect.

```mermaid
graph LR
    A[Power of Test 1-beta] --> B(Directly Proportional to:<br/>Sample Size n)
    A --> C(Directly Proportional to:<br/>Significance Level alpha)
    A --> D(Inversely Proportional to:<br/>Population Variance sigma)
    A --> E(Directly Proportional to:<br/>Effect Size)
```

#### Factors Affecting the Power of a Test
* **Sample Size ($n$)**: *Directly Proportional*. Increasing the sample size decreases sampling error, raising the test power.
* **Significance Level ($\alpha$)**: *Directly Proportional*. A larger $\alpha$ expands the critical rejection region, making it easier to reject $H_0$, thereby increasing power (but also increasing Type I error risk).
* **Population Standard Deviation ($\sigma$)**: *Inversely Proportional*. Higher population variance/noise obscures the true effect, decreasing power.
* **Effect Size**: *Directly Proportional*. A large true difference between the hypothesized and actual parameter values is easier to detect, raising power.

---

## Important Formulas or Functions
* **Probability of Type I Error**:
  $$P(\text{Reject } H_0 \mid H_0 \text{ is true}) = \alpha$$
* **Probability of Type II Error**:
  $$P(\text{Fail to Reject } H_0 \mid H_0 \text{ is false}) = \beta$$
* **Power of the Test**:
  $$\text{Power} = 1 - \beta = P(\text{Reject } H_0 \mid H_0 \text{ is false})$$
* **Mathematical Set Relation of Sample Space ($S$)**:
  $$W \cup W^c = S \quad \text{and} \quad W \cap W^c = \emptyset$$
  *(Where $W$ is the critical/rejection region, and $W^c$ is the acceptance region.)*

---

## R Syntax and Examples
> [!NOTE]
> Lesson 5 is a purely theoretical module establishing the mathematical and logical foundations of hypothesis testing. R code for executing statistical tests (t-tests, ANOVA, Chi-Square) is introduced in Lesson 6.

---

## Common Mistakes / Pitfalls (Slide Critiques)

### 1. Typo in Type II Error Formula (Slide Page 23)
* **The Slide Error**: The slide states: $P(t \in w \mid H_1) = \beta$.
* **The Correction**: This is mathematically incorrect. $w$ is the critical (rejection) region. The probability of $t$ falling in the rejection region when the alternative hypothesis $H_1$ is true is actually $1-\beta$ (the Power of the Test). The correct formula for $\beta$ is:
  $$P(t \notin w \mid H_1) = \beta \quad \text{or} \quad P(t \in w^c \mid H_1) = \beta$$
  *(where $w^c$ is the acceptance region).*

### 2. Contradiction in Decision Making Terminology (Slide Page 20)
* **The Slide Error**: The slide states: *"Incorrect Decision: If sample test statistic falls in the rejection region, accept $H_0$."*
* **The Correction**: This phrasing is highly confusing. If a test statistic falls in the rejection region, the rule mandates rejecting $H_0$. An incorrect decision (Type I Error) occurs when we reject $H_0$ *even though* $H_0$ is true in reality. To prevent confusion, refer to the **Decision Error Matrix** table provided in Topic 2.

### 3. Non-Standard Definitions of Simple vs. Complex Hypotheses (Slide Pages 8 & 9)
* **The Slide Error**: The slides describe "Simple" and "Complex" hypotheses based on the number of variables (cause/effect) in the research design.
* **The Correction**: In statistical theory, these are called **Simple** and **Composite** hypotheses:
  * **Simple Hypothesis**: Completely specifies the population distribution (e.g., $H_0: \mu = 50$, assuming a known variance).
  * **Composite (Complex) Hypothesis**: Does not specify the distribution completely (e.g., $H_0: \mu > 50$, or $H_0: \mu = 50$ where the variance $\sigma^2$ is unknown and must be estimated).

---

## Practical Takeaways
* Before running any database test or marketing experiment, define the significance level ($\alpha$) and sample size ($n$) to avoid tweaking parameters mid-experiment to achieve statistical significance (known as *p-hacking*).
* Keep in mind the trade-off: decreasing Type I error ($\alpha$) automatically increases Type II error ($\beta$) unless you increase the sample size.

---

## Suggested Review Questions
1. An inspection system checks computer microchips. Explain the physical meaning of Type I and Type II errors for this system. Which error is worse for the chip manufacturer? Which is worse for the buyer?
2. If you change your alpha level from $0.05$ to $0.01$, what happens to the probability of committing a Type II error? What happens to the power of the test?
3. State the correct probability equations for $\alpha$, $\beta$, and the Power of a Test using the critical region $w$.
4. Under what conditions would you use a one-tailed test instead of a two-tailed test?

---

## Short Glossary of Important Terms
* **Null Hypothesis ($H_0$)**: The assertion that there is no difference, effect, or relationship.
* **Alternative Hypothesis ($H_1$)**: The statement that there is a difference or effect, tested against $H_0$.
* **Type I Error ($\alpha$)**: Rejecting the null hypothesis when it is true.
* **Type II Error ($\beta$)**: Failing to reject the null hypothesis when it is false.
* **Power of a Test ($1 - \beta$)**: The probability of correctly rejecting the null hypothesis when it is false.
* **Critical Region (Rejection Region)**: The set of test statistic values that leads to the rejection of the null hypothesis.
* **Producer's Risk**: The business consequence of a Type I error.
* **Consumer's Risk**: The business consequence of a Type II error.
