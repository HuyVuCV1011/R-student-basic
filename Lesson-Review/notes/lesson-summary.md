# Lesson Review — Airline Passenger Satisfaction Analysis

## Learning Objectives
This comprehensive review session consolidates the statistical and machine learning concepts from the entire course through an end-to-end case study on **Airline Passenger Satisfaction**:
* **Data Processing & Preprocessing**: Outlier handling, missing value imputation, column normalization, factor encoding, and data scaling.
* **Supervised Learning**: Training, validating, and comparing multiple classification algorithms (Logistic Regression, Decision Trees, Random Forests, Naive Bayes, K-Nearest Neighbors, and Support Vector Machines).
* **Unsupervised Learning**: Applying KMeans clustering, determining the optimal number of clusters ($k$), and visualizing clusters via PCA projection.
* **Cluster Profiling & Statistical Synthesis**: Constructing customer personas using cluster aggregation, Z-scores, and categorical cross-tabulations.

---

## The End-to-End Analytical Workflow

```mermaid
graph TD
    A[Raw Survey Data] --> B[Data Cleaning & Imputation]
    B --> C[Feature Selection & Scaling]
    C --> D[Supervised Learning: Classification]
    C --> E[Unsupervised Learning: KMeans]
    D --> D1[Compare Accuracies:<br/>Logit, DT, RF, NB, KNN, SVM]
    E --> E1[PCA Visualization & Z-score Profiling]
```

### 1. Data Cleaning and Imputation
* **Column Normalization**: Cleaning column headers by stripping whitespace and replacing special characters (like dots/spaces) with underscores.
* **Missing Value Imputation**:
  * Numeric variables are imputed using the **median** value to avoid bias from outliers.
  * Categorical variables are imputed using the **mode** (most frequent value).
* **Binary Target Construction**: Creating a binary indicator for the target variable `satisfaction` ($1 = \text{satisfied}$, $0 = \text{neutral or dissatisfied}$).

### 2. Supervised Classification Algorithms

| Algorithm | Strengths | Weaknesses | Parameter Tuning in R |
| :--- | :--- | :--- | :--- |
| **Logistic Regression** | Highly interpretable, fast training, baseline model. | Assumes linearity between log-odds and predictors. | `glm(..., family = binomial)` |
| **Decision Tree** | Captures non-linear relations, easy to visualize. | High variance, prone to overfitting. | `rpart(..., method = "class")` |
| **Random Forest** | High accuracy, reduces overfitting via bagging. | Slow training, "black box" model. | `randomForest(..., ntree = 100)` |
| **Naive Bayes** | Very fast, performs well with high dimensions. | Assumes strong independence between features. | `naiveBayes(...)` |
| **KNN** | Non-parametric, adapts easily to new data. | Computationally expensive during inference, sensitive to scale. | `knn(...)` with grid search for $k$ |
| **SVM** | Effective in high-dimensional spaces, clear margin separation. | Slow on large datasets, sensitive to kernel choice. | `svm(..., kernel = "linear")` |

### 3. Customer Segmentation (KMeans)
* **Feature Selection**: Using passenger age, flight distance, and 14 distinct service ratings (Wi-Fi, comfort, cleanliness, etc.) as clustering inputs.
* **Determining Optimal Clusters ($k$)**:
  * **Elbow Method**: Finding the point of diminishing returns in Total Within-Cluster Sum of Squares (WSS).
  * **Silhouette Method**: Finding the $k$ that maximizes the Average Silhouette Width.
* **Visualization**: Projecting the high-dimensional clusters onto a 2D plane using Principal Component Analysis (PCA).

### 4. Cluster Profiling and Personas
To translate mathematical clusters into business insights, we analyze:
* **Cluster Size**: The proportion of customers belonging to each segment.
* **Z-score Profiling**: Standardizing the cluster means to see which criteria are significantly higher or lower than the overall average:
  $$Z = \frac{\bar{X}_{\text{cluster}} - \mu}{\sigma}$$
* **Satisfaction Rate**: The percentage of satisfied passengers in each cluster to identify which service areas drive loyalty versus frustration.
