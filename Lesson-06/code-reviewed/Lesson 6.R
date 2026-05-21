# ==============================================================================
# Lesson 6: Statistics for Data Science - II - Reviewed & Improved Code
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Package Loading Helper
# ------------------------------------------------------------------------------
load_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE)) {
    install.packages(package_name, dependencies = TRUE)
    library(package_name, character.only = TRUE)
  }
}

# Load MASS library (contains the student survey dataset)
load_package("MASS")


# ------------------------------------------------------------------------------
# 2. One-Way ANOVA: Fast Food Sales Analysis
# ------------------------------------------------------------------------------
# Original wide format data
df1 <- data.frame(
  item1 = c(22, 42, 44, 52, 45, 37),
  item2 = c(52, 33, 8, 47, 43, 32),
  item3 = c(16, 24, 19, 18, 34, 39),
  stringsAsFactors = FALSE
)

# Hypothesis:
# H0: The mean sales volumes of all 3 menu items are equal (mu1 = mu2 = mu3).
# H1: At least one menu item has a different mean sales volume.
alpha_anova <- 0.05

# [IMPROVEMENT] Modern Tidy Reshaping
# Instead of transposing matrices and manually generating factor levels with gl(),
# we use the standard stack() function to reshape the data frame into long format.
df_long <- stack(df1)
colnames(df_long) <- c("Sales", "Item")

print("Reshaped long data format (first few rows):")
print(head(df_long))

# Run the Analysis of Variance (ANOVA)
av <- aov(Sales ~ Item, data = df_long)
result_anova <- summary(av)
print("ANOVA Test Results:")
print(result_anova)

# Extract the p-value programmatically
p_value_anova <- result_anova[[1]][["Pr(>F)"]][1]
cat("\nANOVA p-value =", p_value_anova, "\n")

# Decision making and printing (with corrected Vietnamese spelling)
if (p_value_anova < alpha_anova) {
  cat("Kết luận: Bác bỏ H0. Doanh thu trung bình của các món ăn (menu items) KHÔNG bằng nhau.\n")
} else {
  cat("Kết luận: Không bác bỏ H0. Chưa đủ bằng chứng thống kê để kết luận doanh thu trung bình của các món ăn khác nhau.\n")
}


# ------------------------------------------------------------------------------
# 3. Chi-Square Test: Service Quality vs. Table Waiter Salaries
# ------------------------------------------------------------------------------
# Contingency table representation
# Rows: Service Quality (Excellent, Good, Poor)
# Columns: Waiter Salary (Low, Medium, High)
tbl_service <- matrix(c(
  9,  10, 7,
  11, 9,  31,
  12, 8,  3
), nrow = 3, byrow = TRUE)

rownames(tbl_service) <- c("Excellent", "Good", "Poor")
colnames(tbl_service) <- c("Low", "Medium", "High")

print("\n--- Contingency Table for Service Quality vs Salaries ---")
print(tbl_service)

# Hypothesis:
# H0: Service quality is independent of the waiter's salary.
# H1: Service quality depends on the waiter's salary.
alpha_chisq <- 0.05

# Perform Chi-Square Test of Independence
result_chisq <- chisq.test(tbl_service)
print(result_chisq)

p_value_chisq <- result_chisq$p.value
cat("Chi-Square p-value =", p_value_chisq, "\n")

# Decision making and printing (with corrected Vietnamese spelling)
if (p_value_chisq < alpha_chisq) {
  cat("Kết luận: Bác bỏ H0. Chất lượng phục vụ PHỤ THUỘC vào mức lương của nhân viên.\n")
} else {
  cat("Kết luận: Không bác bỏ H0. Chưa đủ bằng chứng thống kê để kết luận chất lượng phục vụ phụ thuộc vào mức lương.\n")
}


# ------------------------------------------------------------------------------
# 4. Slide Connection: Chi-Square Test on Student Survey Dataset
# ------------------------------------------------------------------------------
# [NEW EXAMPLE] Performing Chi-Square Test on the MASS 'survey' dataset.
# Testing whether students' smoking habits are independent of their exercise levels.
print("\n--- MASS Survey Dataset: Smoking Habits vs Exercise Levels ---")

# Inspect the contingency table
tbl_survey <- table(survey$Smoke, survey$Exer)
print("Contingency Table:")
print(tbl_survey)

# Perform Chi-Square Test
result_survey <- chisq.test(tbl_survey)
print(result_survey)

if (result_survey$p.value < 0.05) {
  cat("Kết luận: Bác bỏ H0. Thói quen hút thuốc phụ thuộc vào mức độ tập thể dục.\n")
} else {
  cat("Kết luận: Không bác bỏ H0. Thói quen hút thuốc độc lập với mức độ tập thể dục.\n")
}
