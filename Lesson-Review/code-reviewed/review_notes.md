# Code Review and Refactoring Notes: Airline Passenger Satisfaction Analysis

## 1. Critiques of the Original Code

* **Out-of-Memory (OOM) Crash Risk (Critical)**:
  * In the KMeans clustering section, the script attempts to calculate the silhouette width using `silhouette(..., dist(X_cluster_scaled))`.
  * Since the full dataset contains **129,882 rows**, a full pairwise distance matrix `dist(...)` would contain $\approx 8.4$ billion entries, consuming **over 135 GB of RAM**. This causes R to crash with a memory allocation error on typical computers.
* **Data Leakage in Feature Scaling (Critical Machine Learning Bug)**:
  * The original code scales the dataset globally (`X_scaled <- scale(X)`) *before* splitting the data into train and test sets.
  * This leaks information from the test set (mean and standard deviation) into the training set, violating machine learning validation standards.
* **Fragile Column Dropping**:
  * The original script used `df <- df %>% select(-1, -id)` to drop the row index and user ID.
  * Since the downloaded CSV starts directly with `"id"` (without an unnamed row index), dropping column `-1` removes the `id` column, making the subsequent `-id` raise a `Can't subset columns that don't exist` error in newer versions of `dplyr`.
* **No Image Persistence**:
  * The script generated 17 plots (EDA, model comparison, elbow curves, silhouettes, cluster PCAs, profiles) but did not save them, forcing the user to run the code interactively to see them.
* **Interactive/Manual Dependencies**:
  * Lacked safeguard package loading, which could fail if libraries like `factoextra`, `corrplot`, or `randomForest` were missing.

---

## 2. Refactoring & Enhancements

* **Sampled Analysis for Memory Sanity**:
  * Set a reproducible seed (`123`) and sampled **5,000 rows** from the raw dataset. This keeps execution speed fast (SVM and Random Forest complete in seconds) and prevents `dist()` from crashing the system.
* **Data Leakage Fix**:
  * Refactored the scaling step to calculate the mean and standard deviation of `X_train_raw` first, then centered and scaled both `X_train` and `X_test` using these train-set parameters.
* **Robust Column Dropping**:
  * Used `cols_to_drop <- intersect(names(df), c("id", "X", ""))` and `df %>% select(-all_of(cols_to_drop))` to safely drop index and ID columns only if they exist in the column headers.
* **Automated Visual and CSV Output Exports**:
  * Added `png()` and `dev.off()` wrappers to save 17 distinct charts to `../assets/`.
  * Exported the processed dataset with cluster labels, model comparisons, and cluster statistics to CSV files.
* **Safeguard Package Loading**:
  * Replaced manual library loading with a robust `load_package()` helper that checks, installs, and loads packages dynamically.

---

## 3. Results Summary

### Supervised Classification Accuracy Comparison

| Rank | Model | Accuracy |
| :--- | :--- | :---: |
| 1 | **Random Forest** | **92.80%** |
| 2 | **K-Nearest Neighbors (k=11)** | **89.00%** |
| 3 | **Decision Tree** | **86.00%** |
| 4 | **Logistic Regression** | **84.13%** |
| 5 | **Support Vector Machine (Linear)** | **84.13%** |
| 6 | **Naive Bayes** | **81.73%** |

* **Random Forest** achieved the highest performance (92.80%), demonstrating its power in handling complex non-linear interactions among survey ratings.

### Unsupervised KMeans Clustering Profiles ($k=2$)

* **Cluster 1 (44.5% of passengers) — "Dissatisfied Travelers"**
  * **Satisfaction Rate**: **15.6%** (84.4% dissatisfied)
  * **Key Features**: Below-average ratings for `Inflight_entertainment`, `Cleanliness`, and `Seat_comfort`. Tends to fly shorter distances (`Flight_Distance` average of 993 miles).
  * **Class distribution**: Mostly Economy (Eco) class.
* **Cluster 2 (55.5% of passengers) — "Satisfied Business Class"**
  * **Satisfaction Rate**: **65.2%**
  * **Key Features**: Above-average ratings for `Inflight_entertainment`, `Cleanliness`, and `Seat_comfort`. Tends to fly longer distances (`Flight_Distance` average of 1,342 miles).
  * **Class distribution**: Mostly Business class.
