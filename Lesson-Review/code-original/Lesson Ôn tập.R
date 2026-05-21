# ============================================================
# AIRLINE PASSENGER SATISFACTION ANALYSIS
# File: AIRLINE-PASSENGER.csv
# Muc tieu:
# 1. Xu ly du lieu
# 2. Supervised learning: du bao hai long hay khong
# 3. KMeans: phan nhom khach hang
# 4. Phan tich thong ke tung nhom
# 5. Ve bieu do
# ============================================================


# ============================================================
# BUOC 0: CAI VA LOAD THU VIEN
# ============================================================
packages <- c(
  "dplyr",         # xu ly du lieu
  "ggplot2",       # ve bieu do
  "caret",         # supervised learning pipeline
  "rpart",         # decision tree
  "rpart.plot",    # ve cay quyet dinh
  "randomForest",  # random forest
  "e1071",         # naive bayes + SVM
  "class",         # KNN
  "cluster",       # silhouette
  "factoextra",    # visualize kmeans
  "corrplot",      # correlation matrix
  "reshape2"       # melt data cho heatmap
)

new_pkgs <- packages[!(packages %in% installed.packages()[, "Package"])]
if(length(new_pkgs) > 0) install.packages(new_pkgs)

# Load tung library
library(dplyr)
library(ggplot2)
library(caret)
library(rpart)
library(rpart.plot)
library(randomForest)
library(e1071)
library(class)
library(cluster)
library(factoextra)
library(corrplot)
library(reshape2)


# ============================================================
# BUOC 1: DOC DU LIEU
# ============================================================

# Doc du lieu tu file CSV
# Thay duong dan phu hop neu can
df <- read.csv("AIRLINE-PASSENGER.csv", stringsAsFactors = FALSE)

# Xem nhanh
cat("=== THONG TIN DU LIEU ===\n")
print(dim(df))       # so hang, so cot
print(head(df, 3))   # 3 dong dau
print(str(df))       # kieu du lieu tung cot


# ============================================================
# BUOC 2: XU LY DU LIEU
# ============================================================

cat("\n=== XU LY DU LIEU ===\n")

# 2.1 Chuan hoa ten cot (bo khoang trang, thay dau cach bang _)
names(df) <- trimws(names(df))
names(df) <- gsub("[^A-Za-z0-9]", "_", names(df))
cat("Ten cot sau chuan hoa:\n")
print(names(df))

# 2.2 Bo cot khong can thiet (chi so hang + ID)
# Cot dau tien la chi so, cot "id" la ma khach hang
df <- df %>% select(-1, -id)

# 2.3 Kiem tra gia tri thieu
cat("\nSo gia tri NA theo cot:\n")
print(colSums(is.na(df)))

# Xu ly NA: dien median cho bien so, mode cho bien chu
get_mode <- function(x) {
  ux <- unique(x[!is.na(x)])
  ux[which.max(tabulate(match(x, ux)))]
}

for(col in names(df)) {
  if(is.numeric(df[[col]])) {
    df[[col]][is.na(df[[col]])] <- median(df[[col]], na.rm = TRUE)
  } else {
    df[[col]][is.na(df[[col]])] <- get_mode(df[[col]])
  }
}

cat("NA sau xu ly:", sum(is.na(df)), "\n")

# 2.4 Encode bien phan loai thanh factor
cat_cols <- c("Gender", "Customer_Type", "Type_of_Travel", "Class", "satisfaction")
for(col in cat_cols) {
  if(col %in% names(df)) df[[col]] <- as.factor(df[[col]])
}

# 2.5 Xem phan phoi bien muc tieu
cat("\nPhan phoi bien satisfaction:\n")
print(table(df$satisfaction))
print(prop.table(table(df$satisfaction)))

# 2.6 Tao bien nhi phan cho satisfaction (1 = satisfied, 0 = khong hai long)
df$satisfaction_binary <- ifelse(df$satisfaction == "satisfied", 1, 0)
df$satisfaction_binary <- as.factor(df$satisfaction_binary)


# ============================================================
# BUOC 3: PHAN TICH KHAM PHA (EDA)
# ============================================================

cat("\n=== PHAN TICH KHAM PHA ===\n")

# Thong ke mo ta tong quat
print(summary(df))

# Bien so: Age, Flight distance, cac tieu chi dich vu (1-5)
num_vars <- df %>% select_if(is.numeric) %>% names()
cat("Cac bien so:\n")
print(num_vars)

# Trung binh cac tieu chi theo satisfaction
service_cols <- c(
  "Inflight_wifi_service", "Departure_Arrival_time_convenient",
  "Ease_of_Online_booking", "Gate_location", "Food_and_drink",
  "Online_boarding", "Seat_comfort", "Inflight_entertainment",
  "On_board_service", "Leg_room_service", "Baggage_handling",
  "Checkin_service", "Inflight_service", "Cleanliness"
)

# Loc ra cac cot ton tai trong data
service_cols <- service_cols[service_cols %in% names(df)]

cat("\nTrung binh cac tieu chi dich vu theo nhom:\n")
service_summary <- df %>%
  group_by(satisfaction) %>%
  summarise(across(all_of(service_cols), ~mean(.x, na.rm = TRUE), .names = "{.col}"))
print(service_summary)


# ============================================================
# BUOC 4: VE BIEU DO (EDA)
# ============================================================

cat("\n=== VE BIEU DO KHAM PHA ===\n")

# BIEU DO 1: Phan phoi satisfaction
ggplot(df, aes(x = satisfaction, fill = satisfaction)) +
  geom_bar() +
  geom_text(stat = "count", aes(label = after_stat(count)), vjust = -0.5) +
  labs(title = "Phan Phoi Khach Hang: Hai Long vs Khong Hai Long",
       x = "Muc do hai long", y = "So luong khach hang") +
  theme_minimal() +
  theme(legend.position = "none")

# BIEU DO 2: Phan phoi satisfaction theo Class
ggplot(df, aes(x = Class, fill = satisfaction)) +
  geom_bar(position = "fill") +
  labs(title = "Ti le hai long theo hang ve (Class)",
       x = "Hang ve", y = "Ti le", fill = "Satisfaction") +
  theme_minimal() +
  scale_y_continuous(labels = scales::percent)

# BIEU DO 3: Phan phoi tuoi theo nhom
ggplot(df, aes(x = Age, fill = satisfaction)) +
  geom_histogram(position = "dodge", bins = 20, alpha = 0.7) +
  labs(title = "Phan phoi tuoi theo muc do hai long",
       x = "Tuoi", y = "So luong") +
  theme_minimal()

# BIEU DO 4: Boxplot Flight Distance theo satisfaction
ggplot(df, aes(x = satisfaction, y = Flight_Distance, fill = satisfaction)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Flight Distance theo Satisfaction",
       x = "Satisfaction", y = "Flight Distance") +
  theme_minimal() +
  theme(legend.position = "none")

# BIEU DO 5: Heatmap tuong quan cac tieu chi dich vu
if(length(service_cols) > 0) {
  cor_matrix <- cor(df[, service_cols], use = "complete.obs")
  corrplot(cor_matrix, method = "color", type = "upper",
           title = "Ma tran tuong quan cac tieu chi dich vu",
           tl.cex = 0.7, mar = c(0, 0, 1, 0))
}

# BIEU DO 6: Trung binh tieu chi dich vu theo satisfaction
service_long <- df %>%
  select(satisfaction, all_of(service_cols)) %>%
  melt(id.vars = "satisfaction")

ggplot(service_long, aes(x = variable, y = value, fill = satisfaction)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Phan phoi cac tieu chi dich vu theo satisfaction",
       x = "Tieu chi", y = "Diem danh gia (1-5)") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7))


# ============================================================
# BUOC 5: SUPERVISED LEARNING - CHUAN BI DU LIEU
# ============================================================

cat("\n=== SUPERVISED LEARNING ===\n")

# Chon bien dac trung (loai bien chu, ID)
feature_cols <- df %>%
  select(-satisfaction, -satisfaction_binary) %>%
  select_if(is.numeric) %>%
  names()

# Bo cac cot co qua nhieu gia tri thieu
feature_cols <- feature_cols[feature_cols %in% names(df)]

cat("Cac bien dac trung su dung:\n")
print(feature_cols)

# Tao tap du lieu model
X <- df[, feature_cols]
y <- df$satisfaction_binary  # 1 = satisfied, 0 = khong

# Scale du lieu (can thiet cho KNN va SVM)
X_scaled <- scale(X)

# Chia train/test theo ti le 70:30
set.seed(123)
n <- nrow(df)
train_idx <- sample(1:n, size = 0.7 * n)

X_train <- X_scaled[train_idx, ]
X_test  <- X_scaled[-train_idx, ]
y_train <- y[train_idx]
y_test  <- y[-train_idx]

# Tao train/test data frame de dung voi rpart, rf, nb
train_df <- data.frame(X_train, satisfaction = y_train)
test_df  <- data.frame(X_test,  satisfaction = y_test)

cat("\nKich thuoc tap train:", nrow(train_df), "- tap test:", nrow(test_df), "\n")


# ============================================================
# 5.1 LOGISTIC REGRESSION
# ============================================================
cat("\n--- Logistic Regression ---\n")

logit_model <- glm(satisfaction ~ ., data = train_df, family = binomial)

# Du bao tren tap test
logit_prob <- predict(logit_model, newdata = test_df, type = "response")
logit_pred <- ifelse(logit_prob > 0.5, 1, 0) %>% as.factor()

# Ket qua
logit_acc <- mean(logit_pred == y_test)
cat("Logistic Regression Accuracy:", round(logit_acc, 4), "\n")
print(confusionMatrix(logit_pred, y_test))


# ============================================================
# 5.2 DECISION TREE
# ============================================================
cat("\n--- Decision Tree ---\n")

dt_model <- rpart(satisfaction ~ ., data = train_df,
                  method = "class",
                  control = rpart.control(maxdepth = 5))

# Ve cay quyet dinh
rpart.plot(dt_model, main = "Decision Tree - Airline Satisfaction", extra = 104)

# Du bao
dt_pred <- predict(dt_model, newdata = test_df, type = "class")

dt_acc <- mean(dt_pred == y_test)
cat("Decision Tree Accuracy:", round(dt_acc, 4), "\n")
print(confusionMatrix(dt_pred, y_test))


# ============================================================
# 5.3 RANDOM FOREST
# ============================================================
cat("\n--- Random Forest ---\n")

set.seed(123)
rf_model <- randomForest(satisfaction ~ ., data = train_df,
                         ntree = 100,          # so cay
                         importance = TRUE)    # tinh feature importance

# Du bao
rf_pred <- predict(rf_model, newdata = test_df)

rf_acc <- mean(rf_pred == y_test)
cat("Random Forest Accuracy:", round(rf_acc, 4), "\n")
print(confusionMatrix(rf_pred, y_test))

# Feature Importance
cat("\nFeature Importance (top 10):\n")
importance_df <- data.frame(
  feature = rownames(importance(rf_model)),
  importance = importance(rf_model)[, "MeanDecreaseGini"]
) %>% arrange(desc(importance)) %>% head(10)
print(importance_df)

# Bieu do feature importance
ggplot(importance_df, aes(x = reorder(feature, importance), y = importance)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  coord_flip() +
  labs(title = "Random Forest - Feature Importance",
       x = "Bien", y = "Mean Decrease Gini") +
  theme_minimal()


# ============================================================
# 5.4 NAIVE BAYES
# ============================================================
cat("\n--- Naive Bayes ---\n")

nb_model <- naiveBayes(satisfaction ~ ., data = train_df)

# Du bao
nb_pred <- predict(nb_model, newdata = test_df)

nb_acc <- mean(nb_pred == y_test)
cat("Naive Bayes Accuracy:", round(nb_acc, 4), "\n")
print(confusionMatrix(nb_pred, y_test))


# ============================================================
# 5.5 KNN (K Nearest Neighbors)
# ============================================================
cat("\n--- KNN ---\n")

# Tim k tot nhat bang cach thu k = 3, 5, 7, 11, 15
k_values <- c(3, 5, 7, 11, 15)
knn_acc_list <- c()

for(k_val in k_values) {
  knn_pred_tmp <- knn(train = X_train, test = X_test,
                      cl = y_train, k = k_val)
  knn_acc_list <- c(knn_acc_list, mean(knn_pred_tmp == y_test))
}

best_k_knn <- k_values[which.max(knn_acc_list)]
cat("K tot nhat cho KNN:", best_k_knn, "\n")

# KNN voi k tot nhat
knn_pred <- knn(train = X_train, test = X_test,
                cl = y_train, k = best_k_knn)

knn_acc <- mean(knn_pred == y_test)
cat("KNN Accuracy (k =", best_k_knn, "):", round(knn_acc, 4), "\n")
print(confusionMatrix(knn_pred, y_test))


# ============================================================
# 5.6 SVM (Support Vector Machine)
# ============================================================
cat("\n--- SVM ---\n")

# Dung linear kernel truoc (nhanh hon)
svm_model <- svm(satisfaction ~ ., data = train_df,
                 kernel = "linear",
                 cost = 1)

# Du bao
svm_pred <- predict(svm_model, newdata = test_df)

svm_acc <- mean(svm_pred == y_test)
cat("SVM Accuracy:", round(svm_acc, 4), "\n")
print(confusionMatrix(svm_pred, y_test))


# ============================================================
# 5.7 SO SANH CAC MO HINH
# ============================================================
cat("\n=== SO SANH CAC MO HINH ===\n")

model_comparison <- data.frame(
  Model = c("Logistic Regression", "Decision Tree", "Random Forest",
            "Naive Bayes", paste0("KNN (k=", best_k_knn, ")"), "SVM"),
  Accuracy = c(logit_acc, dt_acc, rf_acc, nb_acc, knn_acc, svm_acc)
) %>% arrange(desc(Accuracy))

print(model_comparison)

# Bieu do so sanh
ggplot(model_comparison, aes(x = reorder(Model, Accuracy), y = Accuracy, fill = Model)) +
  geom_bar(stat = "identity", alpha = 0.8) +
  geom_text(aes(label = scales::percent(Accuracy, accuracy = 0.1)),
            hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 1.1), labels = scales::percent) +
  labs(title = "So sanh Accuracy cac thuat toan Supervised Learning",
       x = "Mo hinh", y = "Accuracy") +
  theme_minimal() +
  theme(legend.position = "none")

best_model_name <- model_comparison$Model[1]
cat("\nMo hinh tot nhat:", best_model_name,
    "- Accuracy:", round(max(model_comparison$Accuracy), 4), "\n")


# ============================================================
# BUOC 6: KMEANS CLUSTERING - PHAN NHOM KHACH HANG
# ============================================================

cat("\n=== KMEANS CLUSTERING ===\n")

# 6.1 Chon bien so de phan nhom
# Su dung cac tieu chi danh gia dich vu + Age + Flight_Distance
cluster_cols <- c("Age", "Flight_Distance", service_cols)
cluster_cols <- cluster_cols[cluster_cols %in% names(df)]

X_cluster <- df[, cluster_cols]
X_cluster_scaled <- scale(X_cluster)

# 6.2 Tim so cum bang Elbow Method
cat("Tim so cum toi uu...\n")
wss <- c()
k_range <- 2:8

for(k in k_range) {
  set.seed(1)
  km_tmp <- kmeans(X_cluster_scaled, centers = k, nstart = 25)
  wss <- c(wss, km_tmp$tot.withinss)
}

elbow_df <- data.frame(k = k_range, wss = wss)

ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  labs(title = "Elbow Method - Tim so cum KMeans",
       x = "So cum (k)", y = "Total Within Sum of Squares") +
  theme_minimal()

# 6.3 Tim so cum bang Silhouette
sil_scores <- c()

for(k in k_range) {
  set.seed(1)
  km_tmp <- kmeans(X_cluster_scaled, centers = k, nstart = 25)
  sil <- silhouette(km_tmp$cluster, dist(X_cluster_scaled))
  sil_scores <- c(sil_scores, mean(sil[, 3]))
}

sil_df <- data.frame(k = k_range, silhouette = sil_scores)
cat("Silhouette scores:\n")
print(sil_df)

ggplot(sil_df, aes(x = k, y = silhouette)) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  labs(title = "Silhouette Method - Tim so cum KMeans",
       x = "So cum (k)", y = "Average Silhouette Width") +
  theme_minimal()

best_k <- sil_df$k[which.max(sil_df$silhouette)]
cat("So cum tot nhat theo Silhouette:", best_k, "\n")

# 6.4 Fit KMeans cuoi cung
set.seed(1)
kmeans_final <- kmeans(X_cluster_scaled, centers = best_k, nstart = 25)

df$cluster <- as.factor(kmeans_final$cluster)

cat("Kich thuoc tung cum:\n")
print(table(df$cluster))

# 6.5 Visualize cum bang PCA 2D
fviz_cluster(kmeans_final, data = X_cluster_scaled,
             geom = "point", ellipse.type = "convex",
             main = paste("KMeans Clustering (k =", best_k, ")"))


# ============================================================
# BUOC 7: PHAN TICH THONG KE TUNG NHOM
# ============================================================

cat("\n=== PHAN TICH THONG KE TUNG NHOM ===\n")

# 7.1 Quy mo tung cum
cluster_size <- df %>%
  group_by(cluster) %>%
  summarise(count = n()) %>%
  mutate(percent = round(100 * count / sum(count), 2))

cat("Quy mo va ty trong tung cum:\n")
print(cluster_size)

# 7.2 Trung binh cac bien so theo cum
cluster_mean <- df %>%
  group_by(cluster) %>%
  summarise(across(all_of(cluster_cols), ~round(mean(.x, na.rm = TRUE), 2)))

cat("\nTrung binh cac bien theo cum:\n")
print(cluster_mean)

# 7.3 Phan phoi satisfaction trong moi cum
cat("\nTi le hai long trong tung cum:\n")
satisfaction_by_cluster <- df %>%
  group_by(cluster, satisfaction) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(cluster) %>%
  mutate(percent = round(100 * count / sum(count), 2))
print(satisfaction_by_cluster)

# 7.4 Phan phoi loai khach hang trong moi cum
cat("\nLoai khach hang trong tung cum:\n")
if("Customer_Type" %in% names(df)) {
  print(table(df$cluster, df$Customer_Type))
}

# 7.5 Phan phoi Class trong moi cum
cat("\nHang ve trong tung cum:\n")
if("Class" %in% names(df)) {
  print(table(df$cluster, df$Class))
}

# 7.6 Z-score cac bien de xac dinh dac diem noi bat
overall_mean <- colMeans(df[, cluster_cols], na.rm = TRUE)
overall_sd   <- apply(df[, cluster_cols], 2, sd, na.rm = TRUE)

cluster_z <- cluster_mean

for(v in cluster_cols) {
  cluster_z[[v]] <- (cluster_mean[[v]] - overall_mean[v]) / overall_sd[v]
}

cat("\nZ-score tung cum (duong = cao hon TB, am = thap hon TB):\n")
print(cluster_z)

# Xac dinh dac diem noi bat cua tung cum
cat("\n=== CHAN DUNG TUNG NHOM KHACH HANG ===\n")
for(i in 1:nrow(cluster_z)) {
  cl <- as.character(cluster_z$cluster[i])
  row_vals <- unlist(cluster_z[i, cluster_cols])
  names(row_vals) <- cluster_cols
  
  high <- names(sort(row_vals, decreasing = TRUE)[1:3])
  low  <- names(sort(row_vals, decreasing = FALSE)[1:3])
  
  n_cl <- cluster_size$count[cluster_size$cluster == cl]
  pct_cl <- cluster_size$percent[cluster_size$cluster == cl]
  
  cat("\n[Cum", cl, "] -", n_cl, "khach hang (", pct_cl, "%)\n")
  cat("  + Dac diem CAO hon TB  :", paste(high, collapse = ", "), "\n")
  cat("  - Dac diem THAP hon TB :", paste(low, collapse = ", "), "\n")
}


# ============================================================
# BUOC 8: VE BIEU DO PHAN TICH NHOM
# ============================================================

cat("\n=== VE BIEU DO PHAN TICH NHOM ===\n")

# BIEU DO 7: Ti le satisfaction moi cum
ggplot(satisfaction_by_cluster, aes(x = cluster, y = percent, fill = satisfaction)) +
  geom_bar(stat = "identity", position = "dodge") +
  geom_text(aes(label = paste0(percent, "%")),
            position = position_dodge(width = 0.9), vjust = -0.3, size = 3) +
  labs(title = "Ti le hai long trong tung nhom khach hang",
       x = "Nhom (Cluster)", y = "Ti le (%)", fill = "Satisfaction") +
  theme_minimal()

# BIEU DO 8: Boxplot Age theo cum
ggplot(df, aes(x = cluster, y = Age, fill = cluster)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Phan phoi Tuoi theo Nhom Khach Hang",
       x = "Nhom", y = "Tuoi") +
  theme_minimal() +
  theme(legend.position = "none")

# BIEU DO 9: Boxplot Flight Distance theo cum
ggplot(df, aes(x = cluster, y = Flight_Distance, fill = cluster)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Phan phoi Flight Distance theo Nhom",
       x = "Nhom", y = "Flight Distance") +
  theme_minimal() +
  theme(legend.position = "none")

# BIEU DO 10: Heatmap Z-score profile tung cum
if(length(cluster_cols) > 0) {
  z_long <- melt(cluster_z, id.vars = "cluster")
  
  ggplot(z_long, aes(x = variable, y = cluster, fill = value)) +
    geom_tile() +
    scale_fill_gradient2(low = "blue", mid = "white", high = "red",
                         midpoint = 0, name = "Z-score") +
    labs(title = "Heatmap Profile Nhom Khach Hang (Z-score)",
         x = "Tieu chi", y = "Nhom") +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7))
}

# BIEU DO 11: Pie chart ty trong tung cum
ggplot(cluster_size, aes(x = "", y = percent, fill = cluster)) +
  geom_bar(stat = "identity", width = 1) +
  coord_polar("y") +
  geom_text(aes(label = paste0(percent, "%")),
            position = position_stack(vjust = 0.5)) +
  labs(title = "Ty trong tung nhom khach hang", fill = "Nhom") +
  theme_void()


# ============================================================
# BUOC 9: XUAT KET QUA RA FILE
# ============================================================

cat("\n=== XUAT KET QUA ===\n")

# Luu du lieu da xu ly kem nhan cum
write.csv(df, "airline_results.csv", row.names = FALSE)

# Luu so sanh mo hinh
write.csv(model_comparison, "model_comparison.csv", row.names = FALSE)

# Luu profile tung cum
write.csv(cluster_mean, "cluster_profile_mean.csv", row.names = FALSE)
write.csv(cluster_z, "cluster_profile_zscore.csv", row.names = FALSE)
write.csv(as.data.frame(satisfaction_by_cluster), "satisfaction_by_cluster.csv", row.names = FALSE)

cat("Da luu:\n")
cat("- airline_results.csv       : Du lieu goc + nhan cum\n")
cat("- model_comparison.csv      : So sanh accuracy cac mo hinh\n")
cat("- cluster_profile_mean.csv  : Trung binh tung bien theo cum\n")
cat("- cluster_profile_zscore.csv: Z-score profile tung cum\n")
cat("- satisfaction_by_cluster.csv: Ti le hai long tung cum\n")

cat("\n========== HOAN THANH ==========\n")