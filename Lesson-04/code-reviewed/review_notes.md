# Code Review Notes — Lesson 4: Data Visualization

## 1. Bugs & Instabilities Addressed

### A. Implicit Factor Level Mapping in `airquality$Month`
* **Original Code**:
  ```R
  airquality$Month <- factor(airquality$Month, labels = c("May", "Jun", "Jul", "Aug","Sep"))
  ```
* **The Problem**: In R, converting a numeric variable to a factor without specifying `levels` tells R to sort the unique values alphanumerically (or numerically) and bind the labels in that exact order. While this works here because the months are already sorted (5, 6, 7, 8, 9), it is highly dangerous. If the dataset had missing months or was sorted differently, the labels would map to the wrong months.
* **The Fix**: Added explicit `levels` to bind the correct months to labels.
  ```R
  airquality$Month <- factor(airquality$Month, levels = 5:9, labels = c("May", "Jun", "Jul", "Aug", "Sep"))
  ```

### B. Blind Package Installation
* Checked package installations by utilizing the custom `load_package()` helper to avoid re-installing existing modules.

---

## 2. Code Quality & Educational Enhancements

### A. Demonstrating File Export Options
* **Original Code**: Had no commands demonstrating how to save plots, even though the slides introduced file devices.
* **Enhancement**: Added two fully functional file export examples:
  1. Saving a base R plot using `jpeg()` device and `dev.off()`.
  2. Saving a ggplot2 object using `ggsave()`, which automatically handles opening/closing graphics devices and handles scaling.

### B. Color Vector Consistency in Bar Plots
* Realigned custom colors to match categories exactly to avoid recycling visual styles.

### C. Clean Output Warnings
* Noted that `airquality` contains missing value `NA` records in the `Ozone` column. When calling `geom_boxplot`, ggplot2 prints a warning: `Removed 37 rows containing non-finite values (stat_boxplot)`. This is normal behavior, but we annotated this in the code so learners do not mistake it for a program crash.
