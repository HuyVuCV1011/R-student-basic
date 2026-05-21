# Code Review Notes — Lesson 7: Regression Analysis

## 1. Issues & Redundancies Addressed

### A. Removal of Interactive File Dialogs (`file.choose()`)
* **Original Code**:
  ```R
  df <- read.csv(file.choose())
  ```
* **The Problem**: Prompting the user twice with file dialogue boxes breaks scripting pipelines and prevents non-interactive batch running (e.g. `Rscript Lesson 7.R` would hang or fail).
* **The Fix**: Replaced with robust relative paths to find `students.csv` in Lesson 3's folder and `LinearRegression Exercise Bonus.csv` in the local `code-original` folder. Added safety checks (`file.exists()`) to prevent runtime crashes if paths are misaligned.

### B. DRY Refactoring of Metric Functions
* **Original Code**: Defined `mae()`, `mape()`, and `rmse()` functions at lines 27–37, and then re-declared the exact same functions at lines 76–86.
* **The Fix**: Consolidated them into a single definition block at the top of the file and created a clean helper print function `print_metrics()` to format the console summaries.

### C. Factor Labeling & Coding
* Cleaned up the conversion of `sex` into factors by explicitly specifying the levels and labels (`Male`/`Female`), which improves the readability of the regression model coefficient outputs.

---

## 2. Refactoring & Code Quality Improvements

### A. Addition of Diagnostic Regression Plotting
* **Enhancement**: Added a data visualization step using `ggplot2` to render a scatter plot of student `weight` against `height` colored by `sex`, adding regression lines to demonstrate linear modeling visually. The plot is exported automatically to `../assets/students_regression_fit.png`.

### B. Clarifying Stepwise Model Feature Selection
* Added summary code to print the exact subset of variables selected by the AIC-based stepwise regression method, showing how to programmatically extract kept features.
