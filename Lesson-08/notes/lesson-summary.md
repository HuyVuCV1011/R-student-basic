# Lesson 8 — Classification

## Learning Objectives
By the end of this lesson, you will be able to:
* Differentiate between classification (predicting categorical labels) and regression (predicting continuous values).
* Describe the mathematical principles behind Logistic Regression, Support Vector Machines (SVM), K-Nearest Neighbors (KNN), Naive Bayes, Decision Trees, and Random Forests.
* Formulate and interpret a Confusion Matrix and its associated evaluation metrics.
* Implement and tune classification models in R using the `caret` package.
* Explain the Bias-Variance Trade-off and how it affects model generalization.
* Use K-Fold Cross Validation to prevent overfitting and select optimal hyperparameters.

---

## Key Classification Algorithms

```mermaid
graph TD
    A[Classification Algorithms] --> B(Linear Models)
    A --> C(Non-Linear Models)
    B --> B1(Logistic Regression)
    B --> B2(Linear SVM)
    C --> C1(K-Nearest Neighbors KNN)
    C --> C2(Naive Bayes)
    C --> C3(Decision Trees)
    C --> C4(Random Forests)
```

### 1. Logistic Regression
* Used for binary classification (can be extended to multi-class).
* Models the probability of class $Y=1$ using the **Sigmoid (Logistic) function**:
  $$P(Y=1 \mid X) = \sigma(\theta^T X) = \frac{1}{1 + e^{-\theta^T X}}$$
* Maps any real-valued input to a probability between $0$ and $1$.
* Solved using **Maximum Likelihood Estimation (MLE)** rather than Ordinary Least Squares.

### 2. Support Vector Machines (SVM)
* Finds an optimal decision boundary (**hyperplane**) that maximizes the **margin** (distance between the hyperplane and the closest data points, called **support vectors**).
* **Linear SVM**: Uses a linear boundary.
* **Kernel SVM**: Uses the "kernel trick" (e.g., Radial Basis Function - RBF) to map non-linearly separable data into a higher-dimensional space where it becomes linearly separable.

### 3. K-Nearest Neighbors (KNN)
* A lazy learner that makes predictions on-the-fly based on similarity.
* Classifies a new point by a majority vote of its $k$ nearest neighbors.
* Distance is typically computed using **Euclidean Distance**:
  $$d(p, q) = \sqrt{\sum (p_i - q_i)^2}$$
* *Scale Sensitivity*: KNN is highly sensitive to features with large scales. Preprocessing (centering and scaling) is mandatory.

### 4. Naive Bayes Classifier
* A probabilistic classifier based on **Bayes' Theorem**:
  $$P(C \mid X) = \frac{P(X \mid C)P(C)}{P(X)}$$
* The "Naive" assumption is that all features are **conditionally independent** given the class label. This simplifies calculation, reducing a high-dimensional probability space to simple univariate products:
  $$P(X \mid C) = \prod_{i=1}^n P(x_i \mid C)$$

### 5. Decision Trees & Random Forests
* **Decision Tree**: Splitting data recursively based on questions that maximize **Information Gain** (reduction in **Entropy**).
  * *Entropy*: A measure of impurity/disorder:
    $$H(S) = - \sum p_i \log_2(p_i)$$
* **Random Forest**: An ensemble method that constructs a forest of uncorrelated decision trees using **Bootstrap Aggregation (Bagging)** and random feature selection. It aggregates predictions using majority voting to reduce variance.

---

## Evaluating Classifier Models

### 1. Confusion Matrix Layout

| | Predicted Negative (0) | Predicted Positive (1) |
| :--- | :--- | :--- |
| **Actual Negative (0)** | True Negative (TN) | False Positive (FP) *(Type I Error)* |
| **Actual Positive (1)** | False Negative (FN) *(Type II Error)* | True Positive (TP) |

### 2. Performance Metrics
* **Accuracy**: Overall correctness of the model:
  $$\text{Accuracy} = \frac{\text{TP} + \text{TN}}{\text{TP} + \text{TN} + \text{FP} + \text{FN}}$$
* **Precision (Positive Predictive Value)**: Accuracy of positive predictions:
  $$\text{Precision} = \frac{\text{TP}}{\text{TP} + \text{FP}}$$
* **Recall (Sensitivity / True Positive Rate)**: Coverage of actual positives:
  $$\text{Recall} = \frac{\text{TP}}{\text{TP} + \text{FN}}$$
* **Specificity (True Negative Rate)**: Coverage of actual negatives:
  $$\text{Specificity} = \frac{\text{TN}}{\text{TN} + \text{FP}}$$
* **AUC - ROC**:
  * **ROC Curve**: Plots Sensitivity vs. $1 - \text{Specificity}$ across all classification thresholds.
  * **AUC (Area Under the Curve)**: Ranges from $0.5$ (random guessing) to $1.0$ (perfect classification).

---

## Bias-Variance Trade-off

* **Bias**: Error introduced by approximating a complex real-world problem with a simple model (leads to **underfitting**).
* **Variance**: Error introduced by a model being too sensitive to fluctuations in the training set (leads to **overfitting**).
* **Total Error**: $\text{Bias}^2 + \text{Variance} + \text{Irreducible Error (Noise)}$.

---

## R Syntax and Examples
```R
# Train a model using caret with K-Fold Cross Validation
library(caret)
train_ctrl <- trainControl(method = "cv", number = 5)

# Tuning Random Forest
rf_model <- train(
  loan_status ~ ., 
  data = train_data, 
  method = "rf", 
  trControl = train_ctrl,
  preProcess = c("center", "scale")
)
```

---

## Common Mistakes / Pitfalls (Slide Critiques)

### 1. Conflicting Type I / II Error Phrasing (Slide Page 67)
* **The Slide Error**: The slide describes False Positives and False Negatives but places them under incorrect headers, and the text layout for the $2 \times 2$ grid lacks row/column labels for Predicted and Actual.
* **The Correction**: Standard statistical notation dictates:
  * **Type I Error** = False Positive (Predicting $1$ when actual is $0$).
  * **Type II Error** = False Negative (Predicting $0$ when actual is $1$).

### 2. Missing Preprocessing Context for KNN (Slide Page 31)
* **The Slide Error**: The slides explain the Euclidean distance formula but omit the warning that unscaled variables will bias the distance calculation.
* **The Correction**: Since KNN calculates distance, features with larger ranges (e.g., Income) will dominate features with smaller ranges (e.g., Age). Centering and scaling features before training is required.

---

## Suggested Review Questions
1. Why is the Naive Bayes assumption called "naive"? If two features are highly correlated, how does this affect the model's predictions?
2. Given a dataset of rare fraud cases (99% normal, 1% fraud), why is Accuracy a poor metric? What metrics should you use instead?
3. Explain the difference between Prepruning and Postpruning in Decision Trees.
4. Draw a diagram showing how K-Fold Cross Validation works for $K=5$.
