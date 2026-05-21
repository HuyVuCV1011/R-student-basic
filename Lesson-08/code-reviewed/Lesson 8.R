# ==============================================================================
# Lesson 8: Classification - Reviewed & Improved Code
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Package Initialization & Setup
# ------------------------------------------------------------------------------
load_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE)) {
    install.packages(package_name, dependencies = TRUE)
    library(package_name, character.only = TRUE)
  }
}

# Required packages
load_package("tidyverse")
load_package("lubridate")
load_package("caret")
load_package("e1071")
load_package("class")
load_package("randomForest")
load_package("rpart")
load_package("rpart.plot")
load_package("naivebayes")
load_package("pROC")

# Ensure assets directory exists
dir.create("../assets", showWarnings = FALSE)


# ------------------------------------------------------------------------------
# 2. Data Loading & Preprocessing
# ------------------------------------------------------------------------------
# Load dataset locally
loan_csv_path <- "../code-original/loan_data.csv"

if (file.exists(loan_csv_path)) {
  loan_data <- read.csv(loan_csv_path, stringsAsFactors = FALSE)
  print("Raw dataset head:")
  print(head(loan_data))
  
  # Parse dates using lubridate
  # The dataset contains columns effective_date and due_date in format M/D/YYYY
  loan_data$effective_date <- mdy(loan_data$effective_date)
  loan_data$due_date <- mdy(loan_data$due_date)
  
  # Feature Engineering: compute loan duration
  loan_data$loan_duration <- as.numeric(loan_data$due_date - loan_data$effective_date)
  
  # Drop row indexing, raw dates, and helper columns to prevent leaking data
  loan_data <- loan_data %>%
    select(-any_of(c("X", "Unnamed..0", "Unnamed._0", "Unnamed..0.1", "effective_date", "due_date")))
  
  # Encode categorical columns
  loan_data$loan_status <- as.factor(loan_data$loan_status)
  loan_data$education <- as.factor(loan_data$education)
  loan_data$Gender <- as.factor(loan_data$Gender)
  
  # Drop any rows containing missing values (NAs)
  loan_data <- na.omit(loan_data)
  
  # Reproducible train/test split (70% train, 30% test)
  set.seed(1)
  train_index <- createDataPartition(loan_data$loan_status, p = 0.7, list = FALSE)
  train_data <- loan_data[train_index, ]
  test_data  <- loan_data[-train_index, ]
  
  cat("Train set size:", nrow(train_data), "\n")
  cat("Test set size :", nrow(test_data), "\n\n")
  
} else {
  stop(paste("Could not find loan_data.csv at", loan_csv_path))
}


# ------------------------------------------------------------------------------
# 3. Model Evaluation Helper Function
# ------------------------------------------------------------------------------
evaluate_model <- function(true_labels, predicted_labels, positive_class = NULL) {
  true_labels <- as.factor(true_labels)
  predicted_labels <- as.factor(predicted_labels)
  
  # Use Caret's confusionMatrix
  cm <- confusionMatrix(predicted_labels, true_labels, positive = positive_class)
  print(cm)
  return(cm)
}

results <- list()


# ------------------------------------------------------------------------------
# 4. Standard Base Classifier Implementations (Manual Split)
# ------------------------------------------------------------------------------

# --- 4.1 Logistic Regression ---
if (length(levels(train_data$loan_status)) == 2) {
  # Fit Model
  glm_model <- glm(loan_status ~ ., data = train_data, family = binomial)
  
  # [BUG FIX] Replaced newdata <- test_data with newdata = test_data
  # In R, using <- inside a function argument assigns globally instead of passing it as a parameter
  glm_prob <- predict(glm_model, newdata = test_data, type = "response")
  
  positive_class <- levels(train_data$loan_status)[2] # Typically PAIDOFF or COLLECTION
  glm_pred <- ifelse(glm_prob > 0.5, positive_class, levels(train_data$loan_status)[1])
  glm_pred <- factor(glm_pred, levels = levels(train_data$loan_status))
  
  cat("\n===== LOGISTIC REGRESSION =====\n")
  results$logistic <- evaluate_model(test_data$loan_status, glm_pred, positive_class)
  
  # Compute AUC and save ROC plot
  roc_obj <- roc(test_data$loan_status, glm_prob, levels = levels(train_data$loan_status))
  cat("AUC:", auc(roc_obj), "\n")
  
  png("../assets/logistic_roc.png", width = 800, height = 600)
  plot(roc_obj, main = "ROC - Logistic Regression", col = "blue")
  dev.off()
}

# --- 4.2 K-Nearest Neighbors (KNN) ---
# [BEST PRACTICE] KNN is distance-based, so features must be center-scaled.
# We create dummy variables for categorical features and scale the continuous ones.
dummy_model <- dummyVars(loan_status ~ ., data = train_data)
train_x <- predict(dummy_model, newdata = train_data)
test_x  <- predict(dummy_model, newdata = test_data)

preproc <- preProcess(train_x, method = c("center", "scale"))
train_x_scaled <- predict(preproc, train_x)
test_x_scaled  <- predict(preproc, test_x)

train_y <- train_data$loan_status
test_y  <- test_data$loan_status

knn_pred <- knn(train = train_x_scaled, test = test_x_scaled, cl = train_y, k = 5)
cat("\n===== KNN (k=5, Manual Scale) =====\n")
results$knn <- evaluate_model(test_y, knn_pred)

# --- 4.3 Support Vector Machines (SVM) ---
svm_model <- svm(loan_status ~ ., data = train_data, kernel = "radial")
svm_pred  <- predict(svm_model, newdata = test_data)
cat("\n===== SVM (Radial, Manual Fit) =====\n")
results$svm <- evaluate_model(test_data$loan_status, svm_pred)

# --- 4.4 Naive Bayes ---
nb_model <- naive_bayes(loan_status ~ ., data = train_data)
nb_pred  <- predict(nb_model, newdata = test_data)
cat("\n===== NAIVE BAYES (Manual Fit) =====\n")
results$naive_bayes <- evaluate_model(test_data$loan_status, nb_pred)

# --- 4.5 Decision Tree ---
tree_model <- rpart(loan_status ~ ., data = train_data, method = "class")
tree_pred  <- predict(tree_model, newdata = test_data, type = "class")
cat("\n===== DECISION TREE (Manual Fit) =====\n")
results$tree <- evaluate_model(test_data$loan_status, tree_pred)

# Save Decision Tree Plot
png("../assets/decision_tree.png", width = 1000, height = 800)
rpart.plot(tree_model, type = 2, extra = 104, fallen.leaves = TRUE, main = "Decision Tree Model")
dev.off()
print("Saved decision tree plot to ../assets/decision_tree.png")

# --- 4.6 Random Forest ---
rf_model <- randomForest(loan_status ~ ., data = train_data, ntree = 200)
rf_pred  <- predict(rf_model, newdata = test_data)
cat("\n===== RANDOM FOREST (Manual Fit) =====\n")
results$random_forest <- evaluate_model(test_data$loan_status, rf_pred)


# ------------------------------------------------------------------------------
# 5. Cross-Validation and Hyperparameter Tuning using Caret
# ------------------------------------------------------------------------------
# To tune hyper-parameters safely, level names must be valid R identifiers.
levels(train_data$loan_status) <- make.names(levels(train_data$loan_status))
levels(test_data$loan_status)  <- make.names(levels(test_data$loan_status))

# CV Control setup (5-fold CV using ROC as selection metric)
if (length(levels(train_data$loan_status)) == 2) {
  train_ctrl <- trainControl(
    method = "cv",
    number = 5,
    classProbs = TRUE,
    summaryFunction = twoClassSummary
  )
  metric_name <- "ROC"
} else {
  train_ctrl <- trainControl(
    method = "cv",
    number = 5
  )
  metric_name <- "Accuracy"
}

# --- 5.1 Logistic Regression CV ---
glm_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "glm",
  family = binomial,
  trControl = train_ctrl,
  preProcess = c("center", "scale"), # Preprocessing inside CV loop
  metric = metric_name
)

# --- 5.2 KNN CV ---
knn_grid <- expand.grid(k = c(3, 5, 7, 9, 11))
knn_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "knn",
  trControl = train_ctrl,
  tuneGrid = knn_grid,
  preProcess = c("center", "scale"), # Critical for KNN
  metric = metric_name
)

# --- 5.3 SVM CV ---
svm_grid <- expand.grid(
  sigma = c(0.001, 0.01, 0.1),
  C = c(0.5, 1, 2, 5)
)
svm_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "svmRadial",
  trControl = train_ctrl,
  tuneGrid = svm_grid,
  preProcess = c("center", "scale"),
  metric = metric_name
)

# --- 5.4 Naive Bayes CV ---
nb_grid <- expand.grid(
  laplace = c(0, 1),
  usekernel = c(TRUE, FALSE),
  adjust = c(1)
)
nb_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "naive_bayes",
  trControl = train_ctrl,
  tuneGrid = nb_grid,
  metric = metric_name
)

# --- 5.5 Decision Tree CV ---
tree_grid <- expand.grid(cp = seq(0.001, 0.05, by = 0.005))
tree_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "rpart",
  trControl = train_ctrl,
  tuneGrid = tree_grid,
  metric = metric_name
)

# --- 5.6 Random Forest CV ---
rf_grid <- expand.grid(mtry = c(1, 2, 3, 4, 5))
rf_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "rf",
  trControl = train_ctrl,
  tuneGrid = rf_grid,
  metric = metric_name,
  ntree = 300
)


# ------------------------------------------------------------------------------
# 6. Final Evaluation on Test Set & Model Comparison
# ------------------------------------------------------------------------------
cat("\n================ FINAL TUNED MODEL EVALUATION ON TEST SET ================\n")

# Evaluate tuned models
cat("\n--- Logistic Regression Tuned ---\n")
evaluate_model(test_data$loan_status, predict(glm_cv, newdata = test_data))

cat("\n--- KNN Tuned ---\n")
evaluate_model(test_data$loan_status, predict(knn_cv, newdata = test_data))

cat("\n--- SVM Tuned ---\n")
evaluate_model(test_data$loan_status, predict(svm_cv, newdata = test_data))

cat("\n--- Naive Bayes Tuned ---\n")
evaluate_model(test_data$loan_status, predict(nb_cv, newdata = test_data))

cat("\n--- Decision Tree Tuned ---\n")
evaluate_model(test_data$loan_status, predict(tree_cv, newdata = test_data))

cat("\n--- Random Forest Tuned ---\n")
evaluate_model(test_data$loan_status, predict(rf_cv, newdata = test_data))

# Resampling results for comparison
model_compare <- resamples(list(
  Logistic = glm_cv,
  KNN      = knn_cv,
  SVM      = svm_cv,
  NB       = nb_cv,
  Tree     = tree_cv,
  RF       = rf_cv
))

print("\n--- Cross-Validation Performance Comparison Summary ---")
print(summary(model_compare))

# Save Caret Model Comparison Boxplot
png("../assets/caret_model_comparison.png", width = 800, height = 600)
bwplot(model_compare, main = "Classifier Comparison (ROC / Sensitivity / Specificity)")
dev.off()
print("Saved comparison boxplot to ../assets/caret_model_comparison.png")
