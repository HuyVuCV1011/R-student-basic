
# =========================
# 1. IMPORT THU VIEN
# =========================
packages <- c(
  "dplyr", "ggplot2", "cluster", "factoextra",
  "dbscan", "googledrive", "readr"
)

new_pkgs <- packages[!(packages %in% installed.packages()[, "Package"])]
if(length(new_pkgs) > 0) install.packages(new_pkgs)

library(dplyr)
library(ggplot2)
library(cluster)
library(factoextra)
library(dbscan)
library(googledrive)
library(readr)

# =========================
# 2. DOC DU LIEU TU GOOGLE DRIVE
# =========================
file_id <- "1YTQnWoABYpAy3rwv686Ox53cazAZyXUA"
url <- paste0("https://drive.google.com/uc?export=download&id=", file_id)

df <- read.csv(url, stringsAsFactors = FALSE)

cat("Du lieu ban dau:\\n")
print(head(df))
cat("\\nCau truc du lieu:\\n")
print(str(df))

# =========================
# 3. CHUAN HOA TEN COT
# =========================
names(df) <- trimws(names(df))
names(df) <- gsub(" ", "_", names(df))

cat("\\nTen cot sau khi chuan hoa:\\n")
print(names(df))

# =========================
# 4. CHON BIEN PHAN TICH
# =========================
# Bo ID vi chi la ma dinh danh
if("ID" %in% names(df)) {
  df_model <- df %>% select(-ID)
} else {
  df_model <- df
}

# =========================
# 5. XU LY GIA TRI THIEU
# =========================
for(col in names(df_model)) {
  if(is.numeric(df_model[[col]])) {
    df_model[[col]][is.na(df_model[[col]])] <- median(df_model[[col]], na.rm = TRUE)
  }
}

cat("\\nSo gia tri NA sau khi xu ly:\\n")
print(colSums(is.na(df_model)))

# =========================
# 6. SCALE DU LIEU
# =========================
X_scaled <- scale(df_model)

cat("\\nKich thuoc du lieu sau khi scale:\\n")
print(dim(X_scaled))

# Ma tran khoang cach dung lai cho cac phan sau
dist_matrix <- dist(X_scaled)

# =========================
# 7. K-MEANS
# =========================
cat("\\n================ K-MEANS ================\\n")

# 7.1 Elbow Method
wss <- c()
k_range <- 2:10

for(k in k_range) {
  set.seed(1)
  km <- kmeans(X_scaled, centers = k, nstart = 25)
  wss <- c(wss, km$tot.withinss)
}

elbow_df <- data.frame(k = k_range, wss = wss)

ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line() +
  geom_point(size = 2) +
  labs(title = "Elbow Method - KMeans",
       x = "Number of Clusters",
       y = "Total Within Sum of Squares")

# 7.2 Silhouette Method
sil_scores <- c()

for(k in k_range) {
  set.seed(1)
  km <- kmeans(X_scaled, centers = k, nstart = 25)
  sil <- silhouette(km$cluster, dist_matrix)
  sil_scores <- c(sil_scores, mean(sil[, 3]))
}

sil_df <- data.frame(k = k_range, silhouette = sil_scores)
cat("\\nSilhouette scores for KMeans:\\n")
print(sil_df)

ggplot(sil_df, aes(x = k, y = silhouette)) +
  geom_line() +
  geom_point(size = 2) +
  labs(title = "Silhouette Method - KMeans",
       x = "Number of Clusters",
       y = "Average Silhouette Width")

best_k <- sil_df$k[which.max(sil_df$silhouette)]
cat("Best k for K-means by silhouette =", best_k, "\\n")

# 7.3 Final KMeans
set.seed(1)
kmeans_final <- kmeans(X_scaled, centers = best_k, nstart = 25)
df$kmeans_cluster <- kmeans_final$cluster

cat("Cluster sizes - KMeans:\\n")
print(table(df$kmeans_cluster))

# =========================
# 8. PHAN TICH CHAN DUNG KHACH HANG THEO KMEANS CLUSTER
# =========================
cat("\n================ CUSTOMER PROFILING ================\n")

# Tao data phan tich co them cot cluster
profile_data <- df_model
profile_data$cluster <- as.factor(df$kmeans_cluster)

# Danh sach bien so dung de profile
num_vars <- names(df_model)

# -------------------------
# 8.1 Quy mo moi cum
# -------------------------
cluster_size <- profile_data %>%
  group_by(cluster) %>%
  summarise(
    count = n()
  ) %>%
  mutate(
    percent = round(100 * count / sum(count), 2)
  ) %>%
  arrange(cluster)

cat("\nQuy mo tung cum:\n")
print(cluster_size)

# -------------------------
# 8.2 Thong ke chi tiet tung cum
# mean, median, min, max, sd
# -------------------------
cluster_summary_mean <- profile_data %>%
  group_by(cluster) %>%
  summarise(across(all_of(num_vars), list(mean = ~mean(.x, na.rm = TRUE)), .names = "{.col}_mean"))

cluster_summary_median <- profile_data %>%
  group_by(cluster) %>%
  summarise(across(all_of(num_vars), list(median = ~median(.x, na.rm = TRUE)), .names = "{.col}_median"))

cluster_summary_sd <- profile_data %>%
  group_by(cluster) %>%
  summarise(across(all_of(num_vars), list(sd = ~sd(.x, na.rm = TRUE)), .names = "{.col}_sd"))

cluster_summary_min <- profile_data %>%
  group_by(cluster) %>%
  summarise(across(all_of(num_vars), list(min = ~min(.x, na.rm = TRUE)), .names = "{.col}_min"))

cluster_summary_max <- profile_data %>%
  group_by(cluster) %>%
  summarise(across(all_of(num_vars), list(max = ~max(.x, na.rm = TRUE)), .names = "{.col}_max"))

cat("\nTrung binh theo cum:\n")
print(cluster_summary_mean)

cat("\nTrung vi theo cum:\n")
print(cluster_summary_median)

# -------------------------
# 8.3 So sanh voi tong the bang z-score
# z > 0: cao hon trung binh chung
# z < 0: thap hon trung binh chung
# -------------------------
overall_mean <- colMeans(df_model, na.rm = TRUE)
overall_sd <- apply(df_model, 2, sd, na.rm = TRUE)

cluster_means_only <- profile_data %>%
  group_by(cluster) %>%
  summarise(across(all_of(num_vars), ~mean(.x, na.rm = TRUE)))

cluster_z <- cluster_means_only

for(v in num_vars) {
  cluster_z[[v]] <- (cluster_means_only[[v]] - overall_mean[v]) / overall_sd[v]
}

cat("\nZ-score cua tung bien theo cum (so voi toan bo du lieu):\n")
print(cluster_z)

# -------------------------
# 8.4 Dat ten/nhan dien cho tung cum
# bien nao noi bat nhat trong moi cum
# -------------------------
cluster_persona <- cluster_z

top_features_list <- c()

for(i in 1:nrow(cluster_z)) {
  row_values <- unlist(cluster_z[i, num_vars])
  names(row_values) <- num_vars
  
  top_high <- sort(row_values, decreasing = TRUE)[1:3]
  top_low  <- sort(row_values, decreasing = FALSE)[1:3]
  
  cat("\nCum", as.character(cluster_z$cluster[i]), "\n")
  cat("Top 3 bien cao nhat so voi trung binh chung:\n")
  print(round(top_high, 3))
  cat("Top 3 bien thap nhat so voi trung binh chung:\n")
  print(round(top_low, 3))
}

# -------------------------
# 8.5 Centroid tren thang do goc
# kmeans$centers hien dang o scale
# can unscale de de dien giai
# -------------------------
scaled_centers <- kmeans_final$centers

original_centers <- sweep(scaled_centers, 2, attr(X_scaled, "scaled:scale"), "*")
original_centers <- sweep(original_centers, 2, attr(X_scaled, "scaled:center"), "+")

original_centers_df <- as.data.frame(original_centers)
original_centers_df$cluster <- rownames(original_centers_df)
original_centers_df <- original_centers_df %>% select(cluster, everything())

cat("\nTam cum (centroid) tren thang do goc:\n")
print(original_centers_df)

# -------------------------
# 8.6 Tim khach hang dai dien cho moi cum
# la cac diem gan tam cum nhat
# -------------------------
# Neu co ID thi giu lai, neu khong thi tao ID tam
if("ID" %in% names(df)) {
  id_vec <- df$ID
} else {
  id_vec <- 1:nrow(df)
}

# Tinh khoang cach den centroid cua cum ma tung dong thuoc ve
distance_to_centroid <- c()

for(i in 1:nrow(X_scaled)) {
  cl <- kmeans_final$cluster[i]
  center_i <- kmeans_final$centers[cl, ]
  dist_i <- sqrt(sum((X_scaled[i, ] - center_i)^2))
  distance_to_centroid <- c(distance_to_centroid, dist_i)
}

representative_df <- df
representative_df$cluster <- kmeans_final$cluster
representative_df$distance_to_centroid <- distance_to_centroid
representative_df$customer_id <- id_vec

# Lay top 5 khach hang dai dien moi cum
representative_top5 <- representative_df %>%
  group_by(cluster) %>%
  arrange(distance_to_centroid, .by_group = TRUE) %>%
  slice_head(n = 5)

cat("\nTop 5 khach hang dai dien moi cum:\n")
print(representative_top5)

# -------------------------
# 8.7 Phan bo tung bien theo cum
# Boxplot cho tung bien
# -------------------------
for(v in num_vars) {
  p <- ggplot(profile_data, aes(x = cluster, y = .data[[v]], fill = cluster)) +
    geom_boxplot(alpha = 0.7) +
    labs(
      title = paste("Distribution of", v, "by Cluster"),
      x = "Cluster",
      y = v
    ) +
    theme_minimal()
  
  print(p)
}

# -------------------------
# 8.8 Heatmap profile cum theo z-score
# de nhin nhanh cum nao cao/thap o bien nao
# -------------------------
heatmap_df <- cluster_z
rownames(heatmap_df) <- paste0("Cluster_", heatmap_df$cluster)
heatmap_matrix <- as.matrix(heatmap_df[, num_vars])

# Neu chua co pheatmap thi cai
if(!("pheatmap" %in% installed.packages()[, "Package"])) {
  install.packages("pheatmap")
}
library(pheatmap)

pheatmap(
  heatmap_matrix,
  cluster_rows = FALSE,
  cluster_cols = FALSE,
  main = "Cluster Profile Heatmap (Z-score)",
  color = colorRampPalette(c("blue", "white", "red"))(100)
)

# -------------------------
# 8.9 Tao bang mo ta chan dung cum tu dong
# -------------------------
cat("\n================ MO TA CHAN DUNG CUM ================\n")

for(i in 1:nrow(cluster_z)) {
  cl_id <- as.character(cluster_z$cluster[i])
  row_values <- unlist(cluster_z[i, num_vars])
  names(row_values) <- num_vars
  
  high_vars <- names(sort(row_values, decreasing = TRUE)[1:3])
  low_vars  <- names(sort(row_values, decreasing = FALSE)[1:3])
  
  cluster_n <- cluster_size$count[cluster_size$cluster == cl_id]
  cluster_pct <- cluster_size$percent[cluster_size$cluster == cl_id]
  
  cat("\nCluster", cl_id, ":\n")
  cat("- So luong khach hang:", cluster_n, "\n")
  cat("- Ty trong:", cluster_pct, "%\n")
  cat("- Dac diem noi bat (cao hon trung binh):", paste(high_vars, collapse = ", "), "\n")
  cat("- Dac diem thap hon trung binh:", paste(low_vars, collapse = ", "), "\n")
}

# -------------------------
# 8.10 Xuat file ket qua
# -------------------------
write.csv(cluster_size, "cluster_size.csv", row.names = FALSE)
write.csv(cluster_summary_mean, "cluster_summary_mean.csv", row.names = FALSE)
write.csv(cluster_summary_median, "cluster_summary_median.csv", row.names = FALSE)
write.csv(cluster_summary_sd, "cluster_summary_sd.csv", row.names = FALSE)
write.csv(cluster_summary_min, "cluster_summary_min.csv", row.names = FALSE)
write.csv(cluster_summary_max, "cluster_summary_max.csv", row.names = FALSE)
write.csv(cluster_z, "cluster_profile_zscore.csv", row.names = FALSE)
write.csv(original_centers_df, "cluster_centroids_original_scale.csv", row.names = FALSE)
write.csv(representative_top5, "cluster_representative_customers_top5.csv", row.names = FALSE)

cat("\nDa luu cac file profiling:\n")
cat("- cluster_size.csv\n")
cat("- cluster_summary_mean.csv\n")
cat("- cluster_summary_median.csv\n")
cat("- cluster_summary_sd.csv\n")
cat("- cluster_summary_min.csv\n")
cat("- cluster_summary_max.csv\n")
cat("- cluster_profile_zscore.csv\n")
cat("- cluster_centroids_original_scale.csv\n")
cat("- cluster_representative_customers_top5.csv\n")