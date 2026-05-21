# Code Review Notes — Lesson 3: Data Structures

## 1. Bugs Fixed

### A. Parameter Assignment vs. Global Variable Leak in `data.frame()`
* **Original Code**:
  ```R
  df2 <- data.frame(
    name <- c('Joe','John','Nancy'),
    sex <- c('M','M','F'),
    age <- c(27,26,26),
    StringsAsFactors = FALSE
  )
  ```
* **The Problem**: Using the assignment operator `<-` inside constructor calls (like `data.frame()`, `list()`, etc.) does not name the columns properly. R names the columns using the entire expression string: `name....c..Joe...`. In addition, this creates/overwrites the variables `name`, `sex`, and `age` in the current (parent) environment, causing side effects.
* **The Fix**: Changed `<-` to `=` for key-value argument binding inside function parameters.
  ```R
  df2 <- data.frame(
    name = c('Joe', 'John', 'Nancy'),
    sex = c('M', 'M', 'F'),
    age = c(27, 26, 26),
    stringsAsFactors = FALSE
  )
  ```
  *(Note: `stringsAsFactors` must also start with a lowercase `s` — original slides capitalized it as `StringsAsFactors` which R ignores as an invalid parameter.)*

### B. Short-Circuit Logical OR (`||`) inside `filter()`
* **Original Code**:
  ```R
  filter(mtcars, cyl == 4 || am == 1)
  ```
* **The Problem**: The operator `||` is a short-circuit logical OR, which is designed to evaluate a single value (commonly used in `if` structures to avoid evaluation of subsequent conditions). When used on vectors, it only inspects the first element. This causes `filter()` to evaluate either the entire table as `TRUE` or the entire table as `FALSE`, returning either all rows or zero rows.
* **The Fix**: Replaced `||` with the element-wise logical OR operator `|`.
  ```R
  filter(mtcars, cyl == 4 | am == 1)
  ```

---

## 2. Code Quality Improvements

### A. Conditionally Loading Packages
* **Original Code**:
  ```R
  install.packages("dplyr")
  library(dplyr)
  ```
* **Improvement**: Running `install.packages()` blindly causes unnecessary downloads, overwriting existing package files without asking, and is slow. We created a helper function `load_package()` that checks if the library is already installed before downloading.

### B. Replacing Java-Dependent Excel Exporters
* **Original Code**:
  ```R
  install.packages("xlsx")
  library(xlsx)
  write.xlsx(mydata, "c:/mydata.xlsx")
  ```
* **Improvement**: The `xlsx` package depends on `rJava`, which requires a system-level Java Development Kit (JDK) installed and configured. This regularly breaks across different systems. We replaced it with `writexl` (using `write_xlsx`), which is a fast, C-based, cross-platform Excel writer with zero Java dependencies.

### C. Replacing Slice Subsetting with Idiomatic `dplyr`
* **Original Code**:
  ```R
  filter(mtcars, wt < 3)[1:5, ]
  arrange(mtcars, wt)[1:10, ]
  ```
* **Improvement**: Mixing base R indexing brackets `[1:5, ]` with `dplyr` verbs breaks the visual flow of a data pipeline. We replaced this with `slice(1:5)` and `slice(1:10)` (or `head(10)`), which is more readable and matches the modern R programming style.

### B. Path Hardcoding and Interactive Dialogs
* We replaced interactive `file.choose()` prompts with robust check-and-load relative paths to automatically load the local `students.csv` file, enhancing script reproducibility.
