# ==============================================================================
# Lesson 7: Regression Analysis - Reviewed & Improved Code
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Package Initialization & Directory Setup
# ------------------------------------------------------------------------------
load_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE)) {
    install.packages(package_name, dependencies = TRUE)
    library(package_name, character.only = TRUE)
  }
}

load_package("dplyr")
load_package("ggplot2")
load_package("MASS") # Required for step() stepwise selection

# Ensure assets directory exists
dir.create("../assets", showWarnings = FALSE)


# ------------------------------------------------------------------------------
# 2. Consolidated Model Evaluation Metrics (DRY Principle)
# ------------------------------------------------------------------------------
# Calculates Mean Absolute Error
mae <- function(actual, predicted) {
  mean(abs(actual - predicted))
}

# Calculates Mean Absolute Percentage Error
mape <- function(actual, predicted) {
  mean(abs(actual - predicted) / actual)
}

# Calculates Root Mean Squared Error
rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

# Print metrics helper
print_metrics <- function(actual, predicted, prefix = "") {
  cat(prefix, "MAE  :", round(mae(actual, predicted), 2), "\n")
  cat(prefix, "MAPE :", round(mape(actual, predicted) * 100, 2), "%\n")
  cat(prefix, "RMSE :", round(rmse(actual, predicted), 2), "\n\n")
}


# ------------------------------------------------------------------------------
# 3. Simple & Multiple Linear Regression: Students Dataset
# ------------------------------------------------------------------------------
# Relative path to students.csv (from Lesson 3)
students_csv_path <- "../../Lesson-03/code-original/students.csv"

if (file.exists(students_csv_path)) {
  # Read dataset
  students_df <- read.csv(students_csv_path, stringsAsFactors = FALSE)
  
  # Clean and encode categorical column
  # We convert sex to factor with explicit labels for clean regression summaries
  students_df$sex <- factor(students_df$sex, levels = c("M", "F"), labels = c("Male", "Female"))
  
  # Reproducible train/test split (70% train, 30% test)
  set.seed(1)
  n_obs <- nrow(students_df)
  train_index <- sample(1:n_obs, size = 0.7 * n_obs)
  
  train_students <- students_df[train_index, ]
  test_students  <- students_df[-train_index, ]
  
  # Build multiple linear regression model
  # Predicting weight based on height, age, and sex
  model_lin <- lm(weight ~ height + age + sex, data = train_students)
  print("--- Students Weight Regression Model Summary ---")
  print(summary(model_lin))
  
  # Generate predictions on the test set
  test_students$pred_weight <- predict(model_lin, newdata = test_students)
  
  # Evaluate predictions
  print("Students Weight Model - Test Performance:")
  print_metrics(test_students$weight, test_students$pred_weight)
  
  # [NEW IMPROVEMENT] Visualize regression fit
  # Scatter plot of weight vs. height colored by sex, with the regression fit line
  p_students <- ggplot(students_df, aes(x = height, y = weight, color = sex)) +
    geom_point(size = 3, alpha = 0.8) +
    geom_smooth(method = "lm", se = FALSE, linetype = "dashed") +
    labs(title = "Student Weight vs. Height with Regression Fits",
         x = "Height (inches)",
         y = "Weight (lbs)",
         color = "Gender") +
    theme_minimal()
  
  # Save the plot
  ggsave("../assets/students_regression_fit.png", plot = p_students, width = 8, height = 6)
  print("Saved regression plot to ../assets/students_regression_fit.png")
  
} else {
  warning(paste("Could not find students.csv at", students_csv_path))
}


# ------------------------------------------------------------------------------
# 4. Multiple Regression & Stepwise Selection: Exercise Bonus Dataset
# ------------------------------------------------------------------------------
# Relative path to exercise bonus CSV
bonus_csv_path <- "../code-original/LinearRegression Exercise Bonus.csv"

if (file.exists(bonus_csv_path)) {
  # Read dataset
  bonus_df <- read.csv(bonus_csv_path, stringsAsFactors = FALSE)
  
  # Reproducible train/test split (70% train, 30% test)
  set.seed(123)
  n_obs_bonus <- nrow(bonus_df)
  train_index_bonus <- sample(1:n_obs_bonus, size = 0.7 * n_obs_bonus)
  
  train_bonus <- bonus_df[train_index_bonus, ]
  test_bonus  <- bonus_df[-train_index_bonus, ]
  
  # Model 1: Linear model with all 7 independent variables (x1 to x7)
  model_1 <- lm(y ~ x1 + x2 + x3 + x4 + x5 + x6 + x7, data = train_bonus)
  print("\n--- Model 1: All Predictors Summary ---")
  print(summary(model_1))
  
  # Model 2: Stepwise Selection (direction = both)
  # Uses AIC to iteratively add/remove features to optimize performance & limit overfitting
  print("\n--- Model 2: Stepwise Selection Process (AIC-based) ---")
  model_2 <- step(model_1, direction = "both", trace = FALSE)
  print(summary(model_2))
  
  # Generate predictions on the test set for both models
  test_bonus$pred_y_model1 <- predict(model_1, newdata = test_bonus)
  test_bonus$pred_y_model2 <- predict(model_2, newdata = test_bonus)
  
  # Compare model performance
  print("Model 1 (All Variables) - Test Performance:")
  print_metrics(test_bonus$y, test_bonus$pred_y_model1)
  
  print("Model 2 (Stepwise Optimized) - Test Performance:")
  print_metrics(test_bonus$y, test_bonus$pred_y_model2)
  
  # Interpret which features were selected by the stepwise process
  selected_coefs <- names(coef(model_2))[-1] # Remove Intercept
  cat("Stepwise selection kept features:", paste(selected_coefs, collapse = ", "), "\n")
  
} else {
  warning(paste("Could not find LinearRegression Exercise Bonus.csv at", bonus_csv_path))
}
