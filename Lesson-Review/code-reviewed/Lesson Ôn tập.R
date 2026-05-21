# ==============================================================================
# Lesson Review: Airline Passenger Satisfaction Analysis - Reviewed & Improved
# ==============================================================================

# ------------------------------------------------------------------------------
# BUOC 0: CAI VA LOAD THU VIEN
# ------------------------------------------------------------------------------
load_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE)) {
    install.packages(package_name, dependencies = TRUE)
    library(package_name, character.only = TRUE)
  }
}

load_package("dplyr")
load_package("ggplot2")
load_package("caret")
load_package("rpart")
load_package("rpart.plot")
load_package("randomForest")
load_package("e1071")
load_package("class")
load_package("cluster")
load_package("factoextra")
load_package("corrplot")
load_package("reshape2")

# Create assets folder if not exists
dir.create("../assets", showWarnings = FALSE)


# ------------------------------------------------------------------------------
# BUOC 1: DOC DU LIEU
# ------------------------------------------------------------------------------
csv_path <- "../code-original/AIRLINE-PASSENGER.csv"

if (file.exists(csv_path)) {
  df_raw <- read.csv(csv_path, stringsAsFactors = FALSE)
  cat("Raw dataset dimensions:", dim(df_raw), "\n")
  
  # CRITICAL BUG FIX (Memory Safety): The dataset has ~130k rows. 
  # Computing dist() for Silhouette calculations on 130k rows will require 135GB of RAM 
  # and crash R. We sample 5,000 rows for analysis to keep execution fast and safe.
  set.seed(123)
  df <- df_raw[sample(1:nrow(df_raw), 5000), ]
  cat("Sampled dataset dimensions for memory-safe analysis:", dim(df), "\n")
  
} else {
  stop(paste("Could not find AIRLINE-PASSENGER.csv at", csv_path))
}


# ------------------------------------------------------------------------------
# BUOC 2: XU LY DU LIEU
# ------------------------------------------------------------------------------
cat("\n=== XU LY DU LIEU ===\n")

# 2.1 Chuan hoa ten cot (bo khoang trang, thay dau cach bang _)
names(df) <- trimws(names(df))
names(df) <- gsub("[^A-Za-z0-9]", "_", names(df))
cat("Ten cot sau chuan hoa:\n")
print(names(df))

# 2.2 Bo cot khong can thiet (chi so hang + ID)
# Use intersection to safely drop columns if they exist
cols_to_drop <- intersect(names(df), c("id", "X", ""))
df <- df %>% select(-all_of(cols_to_drop))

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

# 2.6 Tao bien nhi phan cho satisfaction (1 = satisfied, 0 = khong hai long)
df$satisfaction_binary <- ifelse(df$satisfaction == "satisfied", 1, 0)
df$satisfaction_binary <- as.factor(df$satisfaction_binary)


# ------------------------------------------------------------------------------
# BUOC 3: PHAN TICH KHAM PHA (EDA)
# ------------------------------------------------------------------------------
cat("\n=== PHAN TICH KHAM PHA ===\n")

print(summary(df))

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
service_cols <- service_cols[service_cols %in% names(df)]

cat("\nTrung binh cac tieu chi dich vu theo nhom:\n")
service_summary <- df %>%
  group_by(satisfaction) %>%
  summarise(across(all_of(service_cols), ~mean(.x, na.rm = TRUE), .names = "{.col}"))
print(service_summary)


# ------------------------------------------------------------------------------
# BUOC 4: VE BIEU DO (EDA)
# ------------------------------------------------------------------------------
cat("\n=== VE BIEU DO KHAM PHA ===\n")

# BIEU DO 1: Phan phoi satisfaction
png("../assets/eda_satisfaction_dist.png", width = 800, height = 600)
p1 <- ggplot(df, aes(x = satisfaction, fill = satisfaction)) +
  geom_bar() +
  geom_text(stat = "count", aes(label = after_stat(count)), vjust = -0.5) +
  labs(title = "Phan Phoi Khach Hang: Hai Long vs Khong Hai Long",
       x = "Muc do hai long", y = "So luong khach hang") +
  theme_minimal() +
  theme(legend.position = "none")
print(p1)
dev.off()

# BIEU DO 2: Phan phoi satisfaction theo Class
png("../assets/eda_satisfaction_by_class.png", width = 800, height = 600)
p2 <- ggplot(df, aes(x = Class, fill = satisfaction)) +
  geom_bar(position = "fill") +
  labs(title = "Ti le hai long theo hang ve (Class)",
       x = "Hang ve", y = "Ti le", fill = "Satisfaction") +
  theme_minimal() +
  scale_y_continuous(labels = scales::percent)
print(p2)
dev.off()

# BIEU DO 3: Phan phoi tuoi theo nhom
png("../assets/eda_age_dist.png", width = 800, height = 600)
p3 <- ggplot(df, aes(x = Age, fill = satisfaction)) +
  geom_histogram(position = "dodge", bins = 20, alpha = 0.7) +
  labs(title = "Phan phoi tuoi theo muc do hai long",
       x = "Tuoi", y = "So luong") +
  theme_minimal()
print(p3)
dev.off()

# BIEU DO 4: Boxplot Flight Distance theo satisfaction
png("../assets/eda_flight_distance.png", width = 800, height = 600)
p4 <- ggplot(df, aes(x = satisfaction, y = Flight_Distance, fill = satisfaction)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Flight Distance theo Satisfaction",
       x = "Satisfaction", y = "Flight Distance") +
  theme_minimal() +
  theme(legend.position = "none")
print(p4)
dev.off()

# BIEU DO 5: Heatmap tuong quan cac tieu chi dich vu
if(length(service_cols) > 0) {
  png("../assets/eda_service_correlation.png", width = 800, height = 800)
  cor_matrix <- cor(df[, service_cols], use = "complete.obs")
  corrplot(cor_matrix, method = "color", type = "upper",
           title = "Ma tran tuong quan cac tieu chi dich vu",
           tl.cex = 0.7, mar = c(0, 0, 1, 0))
  dev.off()
}

# BIEU DO 6: Trung binh tieu chi dich vu theo satisfaction
service_long <- df %>%
  select(satisfaction, all_of(service_cols)) %>%
  melt(id.vars = "satisfaction")

png("../assets/eda_service_boxplot.png", width = 1000, height = 600)
p6 <- ggplot(service_long, aes(x = variable, y = value, fill = satisfaction)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Phan phoi cac tieu chi dich vu theo satisfaction",
       x = "Tieu chi", y = "Diem danh gia (1-5)") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7))
print(p6)
dev.off()


# ------------------------------------------------------------------------------
# BUOC 5: SUPERVISED LEARNING - CHUAN BI DU LIEU
# ------------------------------------------------------------------------------
cat("\n=== SUPERVISED LEARNING ===\n")

# Chon bien dac trung (loai bien chu, ID)
feature_cols <- df %>%
  select(-satisfaction, -satisfaction_binary) %>%
  select_if(is.numeric) %>%
  names()

feature_cols <- feature_cols[feature_cols %in% names(df)]
cat("Cac bien dac trung su dung:\n")
print(feature_cols)

# Split train/test (70:30)
set.seed(123)
n <- nrow(df)
train_idx <- sample(1:n, size = 0.7 * n)

X_train_raw <- df[train_idx, feature_cols]
X_test_raw  <- df[-train_idx, feature_cols]
y_train     <- df$satisfaction_binary[train_idx]
y_test      <- df$satisfaction_binary[-train_idx]

# CRITICAL BUG FIX (Data Leakage): Instead of scaling X globally before split,
# scale X_train and apply its mean and sd parameters to X_test.
mean_train <- colMeans(X_train_raw)
sd_train   <- apply(X_train_raw, 2, sd)

# Scale both splits
X_train_scaled <- scale(X_train_raw, center = mean_train, scale = sd_train)
X_test_scaled  <- scale(X_test_raw, center = mean_train, scale = sd_train)

# Create data frames for formula interfaces
train_df <- data.frame(X_train_scaled, satisfaction = y_train)
test_df  <- data.frame(X_test_scaled,  satisfaction = y_test)

cat("\nKich thuoc tap train:", nrow(train_df), "- tap test:", nrow(test_df), "\n")


# ------------------------------------------------------------------------------
# 5.1 LOGISTIC REGRESSION
# ------------------------------------------------------------------------------
cat("\n--- Logistic Regression ---\n")

logit_model <- glm(satisfaction ~ ., data = train_df, family = binomial)

logit_prob <- predict(logit_model, newdata = test_df, type = "response")
logit_pred <- ifelse(logit_prob > 0.5, 1, 0) %>% as.factor()

logit_acc <- mean(logit_pred == y_test)
cat("Logistic Regression Accuracy:", round(logit_acc, 4), "\n")
print(confusionMatrix(logit_pred, y_test))


# ------------------------------------------------------------------------------
# 5.2 DECISION TREE
# ------------------------------------------------------------------------------
cat("\n--- Decision Tree ---\n")

dt_model <- rpart(satisfaction ~ ., data = train_df,
                  method = "class",
                  control = rpart.control(maxdepth = 5))

# Export decision tree plot
png("../assets/model_decision_tree.png", width = 1000, height = 800)
rpart.plot(dt_model, main = "Decision Tree - Airline Satisfaction", extra = 104)
dev.off()

dt_pred <- predict(dt_model, newdata = test_df, type = "class")

dt_acc <- mean(dt_pred == y_test)
cat("Decision Tree Accuracy:", round(dt_acc, 4), "\n")
print(confusionMatrix(dt_pred, y_test))


# ------------------------------------------------------------------------------
# 5.3 RANDOM FOREST
# ------------------------------------------------------------------------------
cat("\n--- Random Forest ---\n")

set.seed(123)
rf_model <- randomForest(satisfaction ~ ., data = train_df,
                         ntree = 100,
                         importance = TRUE)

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

# Export Feature Importance Plot
png("../assets/model_rf_importance.png", width = 800, height = 600)
p_imp <- ggplot(importance_df, aes(x = reorder(feature, importance), y = importance)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  coord_flip() +
  labs(title = "Random Forest - Feature Importance",
       x = "Bien", y = "Mean Decrease Gini") +
  theme_minimal()
print(p_imp)
dev.off()


# ------------------------------------------------------------------------------
# 5.4 NAIVE BAYES
# ------------------------------------------------------------------------------
cat("\n--- Naive Bayes ---\n")

nb_model <- naiveBayes(satisfaction ~ ., data = train_df)

nb_pred <- predict(nb_model, newdata = test_df)

nb_acc <- mean(nb_pred == y_test)
cat("Naive Bayes Accuracy:", round(nb_acc, 4), "\n")
print(confusionMatrix(nb_pred, y_test))


# ------------------------------------------------------------------------------
# 5.5 KNN (K Nearest Neighbors)
# ------------------------------------------------------------------------------
cat("\n--- KNN ---\n")

# Tune k
k_values <- c(3, 5, 7, 11, 15)
knn_acc_list <- c()

for(k_val in k_values) {
  # Note: KNN takes matrices, not data frames
  knn_pred_tmp <- knn(train = as.matrix(X_train_scaled), test = as.matrix(X_test_scaled),
                      cl = y_train, k = k_val)
  knn_acc_list <- c(knn_acc_list, mean(knn_pred_tmp == y_test))
}

best_k_knn <- k_values[which.max(knn_acc_list)]
cat("K tot nhat cho KNN:", best_k_knn, "\n")

knn_pred <- knn(train = as.matrix(X_train_scaled), test = as.matrix(X_test_scaled),
                cl = y_train, k = best_k_knn)

knn_acc <- mean(knn_pred == y_test)
cat("KNN Accuracy (k =", best_k_knn, "):", round(knn_acc, 4), "\n")
print(confusionMatrix(knn_pred, y_test))


# ------------------------------------------------------------------------------
# 5.6 SVM (Support Vector Machine)
# ------------------------------------------------------------------------------
cat("\n--- SVM ---\n")

# Linear SVM
svm_model <- svm(satisfaction ~ ., data = train_df,
                 kernel = "linear",
                 cost = 1)

svm_pred <- predict(svm_model, newdata = test_df)

svm_acc <- mean(svm_pred == y_test)
cat("SVM Accuracy:", round(svm_acc, 4), "\n")
print(confusionMatrix(svm_pred, y_test))


# ------------------------------------------------------------------------------
# 5.7 SO SANH CAC MO HINH
# ------------------------------------------------------------------------------
cat("\n=== SO SANH CAC MO HINH ===\n")

model_comparison <- data.frame(
  Model = c("Logistic Regression", "Decision Tree", "Random Forest",
            "Naive Bayes", paste0("KNN (k=", best_k_knn, ")"), "SVM"),
  Accuracy = c(logit_acc, dt_acc, rf_acc, nb_acc, knn_acc, svm_acc)
) %>% arrange(desc(Accuracy))

print(model_comparison)

# Save plot comparing models
png("../assets/model_comparison.png", width = 800, height = 600)
p_comp <- ggplot(model_comparison, aes(x = reorder(Model, Accuracy), y = Accuracy, fill = Model)) +
  geom_bar(stat = "identity", alpha = 0.8) +
  geom_text(aes(label = scales::percent(Accuracy, accuracy = 0.1)),
            hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 1.1), labels = scales::percent) +
  labs(title = "So sanh Accuracy cac thuat toan Supervised Learning",
       x = "Mo hinh", y = "Accuracy") +
  theme_minimal() +
  theme(legend.position = "none")
print(p_comp)
dev.off()

best_model_name <- model_comparison$Model[1]
cat("\nMo hinh tot nhat:", best_model_name,
    "- Accuracy:", round(max(model_comparison$Accuracy), 4), "\n")


# ------------------------------------------------------------------------------
# BUOC 6: KMEANS CLUSTERING - PHAN NHOM KHACH HANG
# ------------------------------------------------------------------------------
cat("\n=== KMEANS CLUSTERING ===\n")

# Chon bien phan nhom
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

png("../assets/kmeans_elbow.png", width = 800, height = 600)
p_elbow <- ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  labs(title = "Elbow Method - Tim so cum KMeans",
       x = "So cum (k)", y = "Total Within Sum of Squares") +
  theme_minimal()
print(p_elbow)
dev.off()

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

png("../assets/kmeans_silhouette.png", width = 800, height = 600)
p_sil <- ggplot(sil_df, aes(x = k, y = silhouette)) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  labs(title = "Silhouette Method - Tim so cum KMeans",
       x = "So cum (k)", y = "Average Silhouette Width") +
  theme_minimal()
print(p_sil)
dev.off()

best_k <- sil_df$k[which.max(sil_df$silhouette)]
cat("So cum tot nhat theo Silhouette:", best_k, "\n")

# Fit final model
set.seed(1)
kmeans_final <- kmeans(X_cluster_scaled, centers = best_k, nstart = 25)

df$cluster <- as.factor(kmeans_final$cluster)

cat("Kich thuoc tung cum:\n")
print(table(df$cluster))

# Visualize clusters using PCA projection
png("../assets/kmeans_clusters_pca.png", width = 800, height = 800)
p_clust <- fviz_cluster(kmeans_final, data = X_cluster_scaled,
             geom = "point", ellipse.type = "convex",
             main = paste("KMeans Clustering (k =", best_k, ")"))
print(p_clust)
dev.off()


# ------------------------------------------------------------------------------
# BUOC 7: PHAN TICH THONG KE TUNG NHOM
# ------------------------------------------------------------------------------
cat("\n=== PHAN TICH THONG KE TUNG NHOM ===\n")

cluster_size <- df %>%
  group_by(cluster) %>%
  summarise(count = n()) %>%
  mutate(percent = round(100 * count / sum(count), 2))
cat("Quy mo va ty trong tung cum:\n")
print(cluster_size)

cluster_mean <- df %>%
  group_by(cluster) %>%
  summarise(across(all_of(cluster_cols), ~round(mean(.x, na.rm = TRUE), 2)))
cat("\nTrung binh cac bien theo cum:\n")
print(cluster_mean)

# Satisfaction rate per cluster
satisfaction_by_cluster <- df %>%
  group_by(cluster, satisfaction) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(cluster) %>%
  mutate(percent = round(100 * count / sum(count), 2))
cat("\nTi le hai long trong tung cum:\n")
print(satisfaction_by_cluster)

# Customer type distribution per cluster
if("Customer_Type" %in% names(df)) {
  cat("\nLoai khach hang trong tung cum:\n")
  print(table(df$cluster, df$Customer_Type))
}

# Travel Class distribution per cluster
if("Class" %in% names(df)) {
  cat("\nHang ve trong tung cum:\n")
  print(table(df$cluster, df$Class))
}

# Calculate Z-scores for cluster profiles
overall_mean <- colMeans(df[, cluster_cols], na.rm = TRUE)
overall_sd   <- apply(df[, cluster_cols], 2, sd, na.rm = TRUE)

cluster_z <- cluster_mean

for(v in cluster_cols) {
  cluster_z[[v]] <- (cluster_mean[[v]] - overall_mean[v]) / overall_sd[v]
}
cat("\nZ-score tung cum (duong = cao hon TB, am = thap hon TB):\n")
print(cluster_z)

# Print profiles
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


# ------------------------------------------------------------------------------
# BUOC 8: VE BIEU DO PHAN TICH NHOM
# ------------------------------------------------------------------------------
cat("\n=== VE BIEU DO PHAN TICH NHOM ===\n")

# BIEU DO 7: Ti le satisfaction moi cum
png("../assets/cluster_satisfaction.png", width = 800, height = 600)
p7 <- ggplot(satisfaction_by_cluster, aes(x = cluster, y = percent, fill = satisfaction)) +
  geom_bar(stat = "identity", position = "dodge") +
  geom_text(aes(label = paste0(percent, "%")),
            position = position_dodge(width = 0.9), vjust = -0.3, size = 3) +
  labs(title = "Ti le hai long trong tung nhom khach hang",
       x = "Nhom (Cluster)", y = "Ti le (%)", fill = "Satisfaction") +
  theme_minimal()
print(p7)
dev.off()

# BIEU DO 8: Boxplot Age theo cum
png("../assets/cluster_age_dist.png", width = 800, height = 600)
p8 <- ggplot(df, aes(x = cluster, y = Age, fill = cluster)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Phan phoi Tuoi theo Nhom Khach Hang",
       x = "Nhom", y = "Tuoi") +
  theme_minimal() +
  theme(legend.position = "none")
print(p8)
dev.off()

# BIEU DO 9: Boxplot Flight Distance theo cum
png("../assets/cluster_distance_dist.png", width = 800, height = 600)
p9 <- ggplot(df, aes(x = cluster, y = Flight_Distance, fill = cluster)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Phan phoi Flight Distance theo Nhom",
       x = "Nhom", y = "Flight Distance") +
  theme_minimal() +
  theme(legend.position = "none")
print(p9)
dev.off()

# BIEU DO 10: Heatmap Z-score profile tung cum
if(length(cluster_cols) > 0) {
  z_long <- melt(cluster_z, id.vars = "cluster")
  
  png("../assets/cluster_zscore_profile.png", width = 1000, height = 600)
  p10 <- ggplot(z_long, aes(x = variable, y = cluster, fill = value)) +
    geom_tile() +
    scale_fill_gradient2(low = "blue", mid = "white", high = "red",
                         midpoint = 0, name = "Z-score") +
    labs(title = "Heatmap Profile Nhom Khach Hang (Z-score)",
         x = "Tieu chi", y = "Nhom") +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7))
  print(p10)
  dev.off()
}

# BIEU DO 11: Pie chart ty trong tung cum
png("../assets/cluster_proportions.png", width = 800, height = 600)
p11 <- ggplot(cluster_size, aes(x = "", y = percent, fill = cluster)) +
  geom_bar(stat = "identity", width = 1) +
  coord_polar("y") +
  geom_text(aes(label = paste0(percent, "%")),
            position = position_stack(vjust = 0.5)) +
  labs(title = "Ty trong tung nhom khach hang", fill = "Nhom") +
  theme_void()
print(p11)
dev.off()


# ------------------------------------------------------------------------------
# BUOC 9: XUAT KET QUA RA FILE
# ------------------------------------------------------------------------------
cat("\n=== XUAT KET QUA ===\n")

write.csv(df, "../assets/airline_results.csv", row.names = FALSE)
write.csv(model_comparison, "../assets/model_comparison.csv", row.names = FALSE)
write.csv(cluster_mean, "../assets/cluster_profile_mean.csv", row.names = FALSE)
write.csv(cluster_z, "../assets/cluster_profile_zscore.csv", row.names = FALSE)
write.csv(as.data.frame(satisfaction_by_cluster), "../assets/satisfaction_by_cluster.csv", row.names = FALSE)

cat("Da luu:\n")
cat("- ../assets/airline_results.csv       : Du lieu goc + nhan cum\n")
cat("- ../assets/model_comparison.csv      : So sanh accuracy cac mo hinh\n")
cat("- ../assets/cluster_profile_mean.csv  : Trung binh tung bien theo cum\n")
cat("- ../assets/cluster_profile_zscore.csv: Z-score profile tung cum\n")
cat("- ../assets/satisfaction_by_cluster.csv: Ti le hai long tung cum\n")

cat("\n========== HOAN THANH ==========\n")
