# Lesson 10 — Association Rules

## Learning Objectives
By the end of this lesson, you will be able to:
* Define Market Basket Analysis and identify practical business use cases.
* Formulate mathematical representations of Association Rules.
* Contrast subjective measures (unexpectedness, actionability) with objective measures of rule quality.
* Calculate and interpret key objective metrics: **Support**, **Confidence**, and **Lift**.
* Explain the step-by-step logic of the **Apriori Algorithm**, including the join and prune candidate generation steps.
* Implement association rule mining in R using the `arules` and `arulesViz` packages.

---

## What is Association Rule Mining?
Association Rule Mining is an unsupervised data mining technique that discovers interesting relationships or patterns in large datasets (typically transactional purchase records).

### The Mathematical Setup
* Let $I = \{i_1, i_2, \dots, i_m\}$ be a set of items.
* Let $T = \{t_1, t_2, \dots, t_n\}$ be a set of transactions, where each transaction $t$ contains a subset of items ($t \subseteq I$).
* An **association rule** is represented as an implication:
  $$X \implies Y$$
  *(where $X, Y \subset I$, and $X \cap Y = \emptyset$. $X$ is the antecedent, and $Y$ is the consequent).*

---

## Evaluating Rule Quality

```mermaid
graph TD
    A[Association Rule Metrics] --> B(Support:<br/>Frequency of itemset)
    A --> C(Confidence:<br/>Conditional probability)
    A --> D(Lift:<br/>Strength of association)
    B --> B1(sup = P(X U Y))
    C --> C1(conf = P(Y | X))
    D --> D1(lift = P(Y | X) / P(Y))
```

### 1. Subjective Measures
Subjective measures are user-centric and vary depending on business context:
* **Unexpectedness**: The rule contradicts user beliefs or presents information previously unknown.
* **Actionability**: The user can exploit the rule to achieve a business advantage (e.g., cross-product placement, pricing strategies).

### 2. Objective Measures
Objective measures are statistics computed directly from the transaction database:
* **Support**: The proportion of transactions that contain the itemset $\{X \cup Y\}$:
  $$\text{Support}(X \implies Y) = \frac{\text{Count}(X \cup Y)}{N} = P(X \cap Y)$$
* **Confidence**: The probability of finding $Y$ in transactions given that they contain $X$:
  $$\text{Confidence}(X \implies Y) = \frac{\text{Support}(X \implies Y)}{\text{Support}(X)} = P(Y \mid X)$$
* **Lift**: Measures how much more often $X$ and $Y$ occur together than expected if they were statistically independent:
  $$\text{Lift}(X \implies Y) = \frac{\text{Confidence}(X \implies Y)}{\text{Support}(Y)} = \frac{P(X \cap Y)}{P(X)P(Y)}$$
  * $\text{Lift} = 1$: $X$ and $Y$ are independent; no association.
  * $\text{Lift} > 1$: Positive association (items occur together more frequently than random chance).
  * $\text{Lift} < 1$: Negative association (items are substitutes; buying $X$ decreases probability of buying $Y$).

---

## The Apriori Algorithm

Apriori uses a **downward-closure property** of support:
> **The Apriori Principle**: Any subset of a frequent itemset must also be frequent. Conversely, if an itemset is infrequent, all of its supersets will also be infrequent and can be immediately pruned.

### Two-Step Process:
1. **Frequent Itemset Generation**: Find all itemsets with support $\ge minsup$. This is done iteratively by size $k$:
   * **Join Step**: Merge frequent $(k-1)$-itemsets to form candidate $k$-itemsets ($C_k$).
   * **Prune Step**: Remove any candidate itemset containing a $(k-1)$-subset that is not frequent.
2. **Rule Generation**: Extract high-confidence rules from the frequent itemsets.

---

## R Syntax and Examples
```R
library(arules)
library(arulesViz)

# Convert list of baskets into transaction format
trans <- as(basket_list, "transactions")

# Run Apriori
rules <- apriori(
  trans, 
  parameter = list(supp = 0.05, conf = 0.6, minlen = 2)
)

# Visualize Rules
plot(rules, method = "graph", engine = "htmlwidget")
```

---

## Common Mistakes / Pitfalls (Slide Critiques)

### 1. Inconsistent Confidence Formula Definition (Slide Page 16)
* **The Slide Error**: The slide text states: *"The confidence for the rule {X} ➞ {Y} is defined as support({X, Y})/support({Y})"*.
* **The Correction**: This is mathematically incorrect. The denominator must be the support of the antecedent $X$, not the consequent $Y$:
  $$\text{Confidence}(X \implies Y) = \frac{\text{Support}(X \cup Y)}{\text{Support}(X)}$$
  Dividing by $\text{Support}(Y)$ calculates the confidence of $Y \implies X$ instead.

### 2. Disregarding Lift (Slide Page 16)
* **The Slide Error**: The slides describe Support and Confidence but omit the Lift metric entirely from the core mathematical definitions, despite it being the most critical measure for filtering out trivial or coincidental associations (like milk and bread, which are bought frequently on their own).
* **The Correction**: High confidence can be misleading if the consequent is extremely popular. Lift accounts for the base popularity of $Y$, ensuring that the rule represents a genuine relationship.
