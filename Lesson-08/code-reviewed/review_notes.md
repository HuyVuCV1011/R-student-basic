# Code Review Notes — Lesson 8: Classification

## 1. Bugs & Instabilities Addressed

### A. Removal of Chat Log Fragments & Code Duplication
* **Original Code**:
  * Line 143: contained raw chat message metadata: `[4/4/26 19:54] Vũ Trần: # 6.2 KNN`.
  * Lines 143–190 were a complete duplicate of the model training code previously defined in lines 90–139.
* **The Fix**: Completely deleted the copy-pasted chat artifacts and removed the redundant model definitions to restore standard coding practices.

### B. Global Assignment Operator Bug in `predict()`
* **Original Code**:
  ```R
  glm_prob <- predict(glm_model, newdata <- test_data, type = "response")
  ```
* **The Problem**: Using the `<-` operator inside function arguments performs a global variable assignment instead of standard argument naming. In this specific case, it assigned `test_data` to a variable named `newdata` in the global environment, which pollutes the namespace and can cause issues if arguments are out of order.
* **The Fix**: Replaced with the correct argument assignment syntax: `newdata = test_data`.

### C. Local Dataset Reference
* **Original Code**:
  ```R
  loan_data <- read.csv("https://drive.google.com/uc?export=download&id=1Pwq5Wa78HDDO-3ZdzSDUO4rVoiq1I0Uo", ...)
  ```
* **The Problem**: The script downloaded the CSV from Google Drive on every run, which makes the script slow and dependent on an active internet connection.
* **The Fix**: Saved the file locally as `loan_data.csv` inside `code-original` and changed the path in `code-reviewed/Lesson 8.R` to `../code-original/loan_data.csv`.

---

## 2. Refactoring & Code Quality Improvements

### A. Automated scaling in Caret Cross-Validation
* **Enhancement**: KNN and Support Vector Machines are distance-based algorithms, meaning that unscaled variables (like `Principal` or `age`) can bias results. The original Caret CV block omitted scaling.
* **The Fix**: Integrated `preProcess = c("center", "scale")` directly into the Caret `train()` calls to ensure data scaling is handled inside the cross-validation folds.

### B. Visual Outputs Saved to Assets
* **Enhancement**: The original script plotting commands printed to the active graphics window, but did not persist them.
* **The Fix**: Saved the output plots as files in the `../assets` folder:
  1. `logistic_roc.png` (ROC Curve for Logistic Regression).
  2. `decision_tree.png` (Decision Tree branching map).
  3. `caret_model_comparison.png` (Boxplot comparing cross-validation performance metrics across all models).
