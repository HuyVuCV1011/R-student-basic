# Code Review Notes — Lesson 6: Statistics for Data Science – II

## 1. Bugs & Instabilities Addressed

### A. Typographical Errors in Vietnamese Print Outputs
* **Original Code**:
  * `volumn` instead of `volume` (English typo).
  * `cuar` instead of `của` (Vietnamese encoding/typo).
  * `chua du bang chung` instead of `chưa đủ bằng chứng`.
* **The Fix**: Replaced with clean, professionally written, and correctly spelled Vietnamese/English messages.

### B. Missing Slide Context (MASS Survey Chi-Square Test)
* **The Problem**: The slides discussed smoking vs. exercise levels in a student survey and printed a test summary, but the original R script completely omitted this example, which left students without a way to replicate the slide results.
* **The Fix**: Added a fully functional section to load the `MASS` library, generate the contingency table from `survey$Smoke` and `survey$Exer`, and execute the `chisq.test()`.

---

## 2. Refactoring & Code Quality Improvements

### A. Replacing Obscure Vector Manipulation with Stacking
* **Original Code**:
  ```R
  r <- c(t(as.matrix(df1)))
  f <- c("Item1","Item2","Item3")
  k <- 3
  n <- 6
  tm <- gl(k, 1 ,n*k ,labels = f)
  av <- aov(r ~ tm)
  ```
* **The Problem**: Converting a wide-format data frame to a matrix, transposing it, flattening it, and manually generating factor labels using the `gl` (generate levels) function is highly complex and confusing for students. It does not teach proper data frame practices in R.
* **The Fix**: Refactored the data preparation step using R's built-in `stack()` function:
  ```R
  df_long <- stack(df1)
  colnames(df_long) <- c("Sales", "Item")
  av <- aov(Sales ~ Item, data = df_long)
  ```
  This is the idiomatic R approach, mapping the formula `Sales ~ Item` directly to a clean long-format data frame.
