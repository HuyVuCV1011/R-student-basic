# Lesson 1 — Introduction to Business Analytics

## Learning Objectives
By the end of this lesson, you will be able to:
* Explain the relationship between business decisions and business analytics.
* List and distinguish between the three primary types of business analytics: Descriptive, Predictive, and Prescriptive.
* Discuss real-world applications of business analytics across supply chain, healthcare, and marketing.
* Describe the interdisciplinary field of Data Science and its relationship to analytics and data mining.

---

## Key Concepts
1. **Fact-Based Decision Making**: Shifting business decisions from intuition or emotional attachments to structured, data-driven insights.
2. **Business Analytics (BA)**: The scientific process of transforming raw data into actionable insights to improve performance, increase revenue, reduce expenses, and meet customer expectations.
3. **The Analytics Continuum**:
   * *Descriptive*: "What has happened?" (Summarizing history)
   * *Predictive*: "What will happen?" (Forecasting the future)
   * *Prescriptive*: "What should we do?" (Determining optimal actions)
4. **Data Science**: A broader, interdisciplinary domain utilizing algorithms, scientific methods, and systems to extract knowledge from both structured and unstructured data.

---

## Detailed Explanations by Topic

### Topic 1: Business Decisions and Analytics
Making the right business decisions is critical to organizational survival and growth. History shows that relying solely on market research polls or intuition without understanding the underlying consumer sentiment can lead to disastrous failures.

#### Case Study: The "New Coke" Disaster (1985)
* **Context**: In 1985, Coca-Cola changed its nearly century-old secret formula to create "New Coke", aiming for a sweeter, smoother taste.
* **The Failure**: While pre-release taste tests and pollsters suggested a positive reception, the company ignored the deep emotional attachment consumers had to the original formula.
* **Outcome**: A national outcry and grassroots campaigns forced Coca-Cola to reintroduce the original formula as "Coca-Cola Classic" just 79 days later.
* **Takeaway**: Consumer research and data gathering are only effective if they measure the right variables (e.g., emotional connection vs. simple taste preferences). Proper business decision-making requires robust analytics that capture the full context of consumer behavior.

---

### Topic 2: Three Types of Business Analytics

```mermaid
graph TD
    A[Raw Data] --> B(Descriptive Analytics<br/>'What Happened?')
    B --> C(Predictive Analytics<br/>'What Will Happen?')
    C --> D(Prescriptive Analytics<br/>'What Should We Do?')
    D --> E[Data-Driven Actions]
```

#### 1. Descriptive Analytics
* **Definition**: The initial stage of data analysis that consolidates and summarizes historical data to describe past events.
* **Key Components & Techniques**:
  * Standard reports and queries.
  * Data visualization (graphs, charts, dashboards).
  * Descriptive statistics (mean, median, standard deviation).
  * Data mining for grouping/summarization.
* **Example**: Monthly sales reports showing which product lines generated the most revenue.

#### 2. Predictive Analytics
* **Definition**: Models constructed from historical data to predict future, unforeseen events, or to understand the statistical impact of one variable on another.
* **Key Components & Techniques**:
  * Regression analysis (linear, multiple).
  * Classification models (decision trees, random forests).
  * Forecasting models (time series analysis).
* **Example**: Predicting the future market share of a new product based on consumer survey responses and past purchasing cycles.

#### 3. Prescriptive Analytics
* **Definition**: The final, most advanced phase of analytics that identifies and prescribes the optimal course of action for a business activity.
* **Key Components & Techniques**:
  * Optimization models (linear programming).
  * Simulation models (Monte Carlo simulations).
  * Decision analysis rules.
* **Example**: Airline revenue management systems that dynamically calculate ticket prices based on seat availability, historical demands, and competitor pricing to maximize yield.

---

### Topic 3: Real-World Applications of Business Analytics

#### A. Supply Chain Management
* **Uses**: Optimizing logistics, sorting goods, vehicle and staff scheduling, routing, and inventory control.
* **Examples**:
  * *Bernard Chaus, Inc.*: Uses descriptive analytics to present real-time supply chain status and inventory levels to operations managers.
  * *ConAgra Foods*: Uses predictive and prescriptive analytics to manage capacity utilization while factoring in the volatility of commodities pricing.

#### B. Healthcare
* **Uses**: Controlling treatment costs while maintaining patient outcomes, improving scheduling (patients, staff, operating rooms), and optimizing flow.
* **Impact**: A McKinsey study showed that the US healthcare system could save more than **$300 billion annually** by adopting advanced analytics.

#### C. Marketing & Pricing
* **Uses**: Analyzing customer behavior across social media and checkout scanners to optimize advertising spend, design pricing structures, and forecast demand.
* **Example**: *Chrysler* teamed with J.D. Power to develop predictive pricing models to simulate the impact of promotional discounts, saving an estimated **$500 million annually**.

#### Case Study: Walmart's Pre-Hurricane Demand Forecasting (2004)
* **Problem**: In 2004, Hurricane Frances threatened the Atlantic coast of Florida.
* **Methodology**: Walmart analyzed huge volumes of transactional data stored in its data warehouse, looking specifically at shopping patterns from Hurricane Charley, which had hit weeks earlier.
* **Findings**: Predictive analytics revealed that pre-hurricane demand spiked dramatically for:
  1. *Strawberry Pop-Tarts* (7x sales increase).
  2. *Beer* (top-selling pre-hurricane item).
* **Action**: Walmart proactively shipped truckloads of these specific items to Florida stores before the storm made landfall, ensuring inventory matched local emergency needs.

#### Case Study: Amazon's Promotion Response Curve
* **Problem**: Amazon faced dropping market share for iPhone 6 sales due to aggressive competitor discounts.
* **Methodology**: Amazon analyzed visit-to-purchase ratios (conversion rates) across different discount levels.
* **Findings**: The promotion response curve showed a flat threshold. Discounts beyond 13% did not generate any incremental sales volume or increase success rates.
* **Action**: Amazon set the discount at the optimal 13% mark, maximizing profit margins while remaining competitive.

---

### Topic 4: Data Science Overview
* **Definition**: An interdisciplinary field combining scientific methods, processes, algorithms, and computer systems to extract structured or unstructured knowledge from big data.
* **Intersection**:
  * Applied mathematics & probability.
  * Applied statistics.
  * Computer science & machine learning.
  * Domain expertise.

---

## Important Formulas or Functions
No mathematical formulas or R functions are introduced in this introductory lesson.

---

## R Syntax and Examples
> [!NOTE]
> No R code is introduced in this lesson as it focuses entirely on the theoretical foundations of Business Analytics and Data Science. Practical R programming begins in Lesson 2.

---

## Common Mistakes / Pitfalls
* **Ignoring Context and Emotion**: The "New Coke" failure illustrates how relying on raw survey scores (e.g., "Do you like this sweeter taste?") without measuring emotional attachments or behavioral resistance can lead to bad decisions.
* **Confounding Prediction with Prescription**: Predicting a drop in sales (Predictive Analytics) is not the same as knowing what discount to offer (Prescriptive Analytics). Businesses must move past prediction to optimization.
* **Data without Actions**: Collecting vast amounts of data is useless unless the analytics system integrates directly with operational decision-support systems (e.g., Walmart's distribution chain).

---

## Practical Takeaways
* Business analytics is a progressive journey starting with historical records (Descriptive), moving to future insights (Predictive), and concluding with optimization strategies (Prescriptive).
* Modern businesses must build decision support systems, rather than relying on gut feel, to manage risk and resources effectively.

---

## Suggested Review Questions
1. If a retail company wants to know why sales fell last quarter, which type of analytics should they use? What if they want to know next quarter's sales?
2. Explain why the "New Coke" launch failed despite extensive taste-test surveys.
3. How did Walmart predict that strawberry Pop-Tarts would be in high demand before Hurricane Frances hit?
4. What is the main difference between Predictive Analytics and Prescriptive Analytics? Provide an example of each.

---

## Short Glossary of Important Terms
* **Business Analytics (BA)**: The scientific process of transforming data into insights for making better, fact-based business decisions.
* **Descriptive Analytics**: Techniques that summarize historical data to answer "what has happened?".
* **Predictive Analytics**: The use of historical data and statistical models to answer "what will happen?".
* **Prescriptive Analytics**: Optimization and simulation models used to identify the best action, answering "what should we do?".
* **Data Science**: An interdisciplinary field that extracts knowledge from structured and unstructured data using algorithms, data mining, and machine learning.
* **Optimization Model**: A mathematical model used in prescriptive analytics to find the best possible choice among a set of alternatives.
