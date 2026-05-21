# 0. CÀI PACKAGE
############################################################
install.packages(c(
  "tidyverse", "lubridate", "caret", "e1071",
  "class", "randomForest", "rpart", "rpart.plot",
  "naivebayes", "pROC"
))

############################################################
# 1. NẠP THƯ VIỆN
############################################################
library(tidyverse)
library(lubridate)
library(caret)
library(e1071)
library(class)
library(randomForest)
library(rpart)
library(rpart.plot)
library(naivebayes)
library(pROC)


file_id <- "1Pwq5Wa78HDDO-3ZdzSDUO4rVoiq1I0Uo"
url <- paste0("https://drive.google.com/uc?export=download&id=", file_id)

results = list()
loan_data <- read.csv(url, stringsAsFactors = FALSE)
head(loan_data)
str(loan_data)

loan_data$effective_date <- mdy(loan_data$effective_date)
loan_data$due_date <- mdy(loan_data$due_date)

str(loan_data)
loan_data$loan_duration <- as.numeric(loan_data$due_date - loan_data$effective_date)

head(loan_data)

loan_data <- loan_data %>%
 select(-any_of(c("X","Unnamed..0","effective_date","due_date")))

head(loan_data)

loan_data$loan_status <- as.factor(loan_data$loan_status)
loan_data$education <- as.factor(loan_data$education)
loan_data$Gender <- as.factor(loan_data$Gender)

colSums(is.na(loan_data))
loan_data <- na.omit(loan_data)

set.seed(1)

train_index <- createDataPartition(loan_data$loan_status, p = 0.7, list = FALSE)

train_data <- loan_data[train_index,]
test_data <- loan_data[-train_index,]

cat("Train size:", nrow(train_data), "\n")
cat("Test size:", nrow(test_data), "\n")

# tao function danh gia mo hinh sẵn

evaluate_model <- function(true, pred, positive_class = NULL){
  true <- as.factor(true)
  pred <- as.factor(pred)
  cm <- confusionMatrix(pred, true, positive = positive_class)
  
  print(cm)
  return(cm)
}

# Logistic
if(length(levels(train_data$loan_status)) == 2){
  glm_model <- glm(loan_status ~ ., data = train_data, family = binomial)
  glm_prob <- predict(glm_model, newdata <- test_data, type = "response")
  
  positive_class <- levels(train_data$loan_status)[2]
  glm_pred <- ifelse(glm_prob>0.5,positive_class, levels(train_data$loan_status)[1])
  glm_pred <- factor(glm_pred, levels = levels(train_data$loan_status))
  
  cat("Logistic Regression")
  results$logistic <- evaluate_model(test_data$loan_status, glm_pred,positive_class)

  roc_obj <- roc(test_data$loan_status, glm_prob, levels = levels(train_data$loan_status))
  cat("AUC", auc(roc_obj),"\n")
  plot(roc_obj, main = "ROC - Logistic Regression", col = "blue")
}

#KNN
# scale - standard scaler
dummy_model <- dummyVars(loan_status ~ .,data = train_data)
train_x <- predict(dummy_model, newdata = train_data)
test_x <- predict(dummy_model, newdata = test_data)


preproc <- preProcess(train_x, method = c("center","scale"))
train_x_scaled <- predict(preproc, train_x)
test_x_scaled <- predict(preproc, test_x)

train_y <- train_data$loan_status
test_y <- test_data$loan_status

knn_pred <- knn(train = train_x_scaled, test = test_x_scaled, cl = train_y, k = 5)
cat("KNN")
results$knn <- evaluate_model(test_y, knn_pred)


# svm
svm_model <- svm(loan_status ~ ., data = train_data, kernel = "radial")
svm_pred <- predict(svm_model, newdata = test_data)

cat("SVM")
results$svm <- evaluate_model(test_data$loan_status, svm_pred)


# Naive Bayes
nb_model <- naive_bayes(loan_status ~ ., data = train_data)
nb_pred <- predict(nb_model, newdata = test_data)

cat("Naive Bayes")
results$naive_bayes <- evaluate_model(test_data$loan_status, nb_pred)


# Decision tree
tree_model <- rpart(loan_status ~ ., data = train_data, method = "class")
tree_pred <- predict(tree_model, newdata = test_data, type = "class")

cat("Tree model")
results$tree <- evaluate_model(test_data$loan_status, tree_pred)


# Random forest
rf_model <- randomForest(loan_status ~ ., data = train_data, ntree = 200)
rf_pred <- predict(rf_model, newdata = test_data)

cat("Random Forest model")
results$random_forest <- evaluate_model(test_data$loan_status, rf_pred)




[4/4/26 19:54] Vũ Trần: # 6.2 KNN
  # KNN cần dummy variables + scale
  dummy_model <- dummyVars(loan_status ~ ., data = train_data)
train_x <- predict(dummy_model, newdata = train_data)
test_x  <- predict(dummy_model, newdata = test_data)

preproc <- preProcess(train_x, method = c("center", "scale"))
train_x_scaled <- predict(preproc, train_x)
test_x_scaled  <- predict(preproc, test_x)

train_y <- train_data$loan_status
test_y  <- test_data$loan_status

knn_pred <- knn(train = train_x_scaled, test = test_x_scaled, cl = train_y, k = 5)

cat("\n===== KNN =====\n")
results$knn <- evaluate_model(test_y, knn_pred)

# 6.3 SVM
svm_model <- svm(loan_status ~ ., data = train_data, kernel = "radial")
svm_pred <- predict(svm_model, newdata = test_data)

cat("\n===== SVM =====\n")
results$svm <- evaluate_model(test_data$loan_status, svm_pred)

# 6.4 Naive Bayes
nb_model <- naive_bayes(loan_status ~ ., data = train_data)
nb_pred <- predict(nb_model, newdata = test_data)

cat("\n===== Naive Bayes =====\n")
results$naive_bayes <- evaluate_model(test_data$loan_status, nb_pred)

# 6.5 Decision Tree
tree_model <- rpart(loan_status ~ ., data = train_data, method = "class")
tree_pred <- predict(tree_model, newdata = test_data, type = "class")

cat("\n===== Decision Tree =====\n")
results$tree <- evaluate_model(test_data$loan_status, tree_pred)

rpart.plot(tree_model, type = 2, extra = 104, fallen.leaves = TRUE)

# 6.6 Random Forest
rf_model <- randomForest(loan_status ~ ., data = train_data, ntree = 200)
rf_pred <- predict(rf_model, newdata = test_data)

cat("\n===== Random Forest =====\n")
results$random_forest <- evaluate_model(test_data$loan_status, rf_pred)

############################################################
# 7. CROSS VALIDATION + TUNE HYPERPARAMETER
############################################################

# Nếu nhị phân, có thể dùng ROC
if(length(levels(train_data$loan_status)) == 2) {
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

# caret thường yêu cầu tên level hợp lệ
levels(train_data$loan_status) <- make.names(levels(train_data$loan_status))
levels(test_data$loan_status)  <- make.names(levels(test_data$loan_status))

############################################################
# 7.1 Logistic Regression CV
############################################################
glm_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "glm",
  family = binomial,
  trControl = train_ctrl,
  metric = metric_name
)

print(glm_cv)

############################################################
# 7.2 KNN CV
############################################################
knn_grid <- expand.grid(k = c(3, 5, 7, 9, 11))

knn_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "knn",
  trControl = train_ctrl,
  tuneGrid = knn_grid,
  metric = metric_name
)

print(knn_cv)
plot(knn_cv)

############################################################
# 7.3 SVM CV
############################################################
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
  metric = metric_name
)

print(svm_cv)
plot(svm_cv)

############################################################
# 7.4 Naive Bayes CV
############################################################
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

print(nb_cv)
plot(nb_cv)

############################################################
# 7.5 Decision Tree CV
############################################################
tree_grid <- expand.grid(cp = seq(0.001, 0.05, by = 0.005))
[4/4/26 19:54] Vũ Trần: tree_cv <- train(
  loan_status ~ .,
  data = train_data,
  method = "rpart",
  trControl = train_ctrl,
  tuneGrid = tree_grid,
  metric = metric_name
)

print(tree_cv)
plot(tree_cv)

############################################################
# 7.6 Random Forest CV
############################################################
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

print(rf_cv)
plot(rf_cv)

############################################################
# 8. ĐÁNH GIÁ LẠI CÁC MÔ HÌNH SAU TUNE TRÊN TEST SET
############################################################

cat("\n================ FINAL EVALUATION ON TEST SET ================\n")

# Logistic
if(length(levels(train_data$loan_status)) == 2) {
  glm_final_pred <- predict(glm_cv, newdata = test_data)
  cat("\n--- Logistic Regression Tuned ---\n")
  evaluate_model(test_data$loan_status, glm_final_pred)
}

# KNN
knn_final_pred <- predict(knn_cv, newdata = test_data)
cat("\n--- KNN Tuned ---\n")
evaluate_model(test_data$loan_status, knn_final_pred)

# SVM
svm_final_pred <- predict(svm_cv, newdata = test_data)
cat("\n--- SVM Tuned ---\n")
evaluate_model(test_data$loan_status, svm_final_pred)

# Naive Bayes
nb_final_pred <- predict(nb_cv, newdata = test_data)
cat("\n--- Naive Bayes Tuned ---\n")
evaluate_model(test_data$loan_status, nb_final_pred)

# Decision Tree
tree_final_pred <- predict(tree_cv, newdata = test_data)
cat("\n--- Decision Tree Tuned ---\n")
evaluate_model(test_data$loan_status, tree_final_pred)

# Random Forest
rf_final_pred <- predict(rf_cv, newdata = test_data)
cat("\n--- Random Forest Tuned ---\n")
evaluate_model(test_data$loan_status, rf_final_pred)

############################################################
# 9. SO SÁNH KẾT QUẢ
############################################################
model_compare <- resamples(list(
  KNN = knn_cv,
  SVM = svm_cv,
  NB  = nb_cv,
  Tree = tree_cv,
  RF = rf_cv
))

summary(model_compare)
bwplot(model_compare)
dotplot(model_compare)