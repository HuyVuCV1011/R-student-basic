# =========================================================
# CLUSTERING FULL SCRIPT
# Data columns:
# ID, Sex, Marital status, Age, Education, Income,
# Occupation, Settlement size
# Assume all columns except ID are already numeric
# =========================================================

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

cat("Du lieu ban dau:\n")
print(head(df))
cat("\nCau truc du lieu:\n")
print(str(df))

# =========================
# 3. CHUAN HOA TEN COT
# =========================
names(df) <- trimws(names(df))
names(df) <- gsub(" ", "_", names(df))

cat("\nTen cot sau khi chuan hoa:\n")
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

cat("\nSo gia tri NA sau khi xu ly:\n")
print(colSums(is.na(df_model)))

# =========================
# 6. SCALE DU LIEU
# =========================
X_scaled <- scale(df_model)

cat("\nKich thuoc du lieu sau khi scale:\n")
print(dim(X_scaled))

# Ma tran khoang cach dung lai cho cac phan sau
dist_matrix <- dist(X_scaled)

# =========================
# 7. K-MEANS
# =========================
cat("\n================ K-MEANS ================\n")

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
cat("\nSilhouette scores for KMeans:\n")
print(sil_df)

ggplot(sil_df, aes(x = k, y = silhouette)) +
  geom_line() +
  geom_point(size = 2) +
  labs(title = "Silhouette Method - KMeans",
       x = "Number of Clusters",
       y = "Average Silhouette Width")

best_k <- sil_df$k[which.max(sil_df$silhouette)]
cat("Best k for K-means by silhouette =", best_k, "\n")

# 7.3 Final KMeans
set.seed(1)
kmeans_final <- kmeans(X_scaled, centers = best_k, nstart = 25)
df$kmeans_cluster <- kmeans_final$cluster

cat("Cluster sizes - KMeans:\n")
print(table(df$kmeans_cluster))

# =========================
# 8. HIERARCHICAL CLUSTERING
# =========================
cat("\n============= HIERARCHICAL =============\n")

hc <- hclust(dist_matrix, method = "ward.D2")

plot(hc, main = "Hierarchical Clustering Dendrogram", xlab = "", sub = "")

# Tim so cum tot nhat bang silhouette
h_k_range <- 2:10
h_sil_scores <- c()

for(k in h_k_range) {
  h_clusters <- cutree(hc, k = k)
  sil <- silhouette(h_clusters, dist_matrix)
  h_sil_scores <- c(h_sil_scores, mean(sil[, 3]))
}

h_sil_df <- data.frame(k = h_k_range, silhouette = h_sil_scores)
cat("\nSilhouette scores for Hierarchical:\n")
print(h_sil_df)

ggplot(h_sil_df, aes(x = k, y = silhouette)) +
  geom_line() +
  geom_point(size = 2) +
  labs(title = "Silhouette Method - Hierarchical",
       x = "Number of Clusters",
       y = "Average Silhouette Width")

best_hk <- h_sil_df$k[which.max(h_sil_df$silhouette)]
cat("Best k for Hierarchical by silhouette =", best_hk, "\n")

hier_cluster <- cutree(hc, k = best_hk)
df$hier_cluster <- hier_cluster

cat("Cluster sizes - Hierarchical:\n")
print(table(df$hier_cluster))

# =========================
# 9. DBSCAN
# =========================
cat("\n================ DBSCAN ================\n")

# minPts thuong bat dau bang so chieu + 1
minPts <- ncol(X_scaled) + 1
cat("Suggested minPts =", minPts, "\n")

# 9.1 kNN distance plot de uoc luong eps
kNNdistplot(X_scaled, k = minPts)
abline(h = 1.5, col = "red", lty = 2)
# Nhin diem gay tren bieu do de uoc luong eps.
# Neu can, thay doi eps_candidates ben duoi.

# 9.2 Thu nhieu eps va chon theo silhouette
eps_candidates <- seq(0.5, 3.0, by = 0.1)

dbscan_eval <- data.frame()
dbscan_results <- list()

for(eps_val in eps_candidates) {
  db <- dbscan(X_scaled, eps = eps_val, minPts = minPts)
  labels <- db$cluster
  
  n_clusters <- length(unique(labels[labels != 0]))
  noise_pct <- mean(labels == 0)
  
  sil_score <- NA
  
  if(n_clusters >= 2) {
    keep_idx <- labels != 0
    if(length(unique(labels[keep_idx])) >= 2) {
      sil <- silhouette(labels[keep_idx], dist(X_scaled[keep_idx, ]))
      sil_score <- mean(sil[, 3])
    }
  }
  
  dbscan_results[[as.character(eps_val)]] <- db
  
  dbscan_eval <- rbind(
    dbscan_eval,
    data.frame(
      eps = eps_val,
      n_clusters = n_clusters,
      noise_pct = round(noise_pct, 4),
      silhouette = sil_score
    )
  )
}

cat("\nDanh gia DBSCAN:\n")
print(dbscan_eval)

dbscan_eval_valid <- dbscan_eval %>%
  filter(!is.na(silhouette), n_clusters >= 2)

best_eps <- dbscan_eval_valid$eps[which.max(dbscan_eval_valid$silhouette)]
cat("Best eps for DBSCAN =", best_eps, "\n")

# 9.3 Final DBSCAN
dbscan_final <- dbscan(X_scaled, eps = best_eps, minPts = minPts)
df$dbscan_cluster <- dbscan_final$cluster

cat("Cluster sizes - DBSCAN (0 = noise):\n")
print(table(df$dbscan_cluster))

# =========================
# 10. VISUALIZE BANG PCA 2D
# =========================
pca_res <- prcomp(X_scaled)

plot_df <- data.frame(
  PC1 = pca_res$x[, 1],
  PC2 = pca_res$x[, 2],
  kmeans_cluster = as.factor(df$kmeans_cluster),
  hier_cluster = as.factor(df$hier_cluster),
  dbscan_cluster = as.factor(df$dbscan_cluster)
)

ggplot(plot_df, aes(x = PC1, y = PC2, color = kmeans_cluster)) +
  geom_point(size = 2) +
  labs(title = paste("KMeans Clustering (k =", best_k, ")"))

ggplot(plot_df, aes(x = PC1, y = PC2, color = hier_cluster)) +
  geom_point(size = 2) +
  labs(title = paste("Hierarchical Clustering (k =", best_hk, ")"))

ggplot(plot_df, aes(x = PC1, y = PC2, color = dbscan_cluster)) +
  geom_point(size = 2) +
  labs(title = paste("DBSCAN Clustering (eps =", best_eps, ", minPts =", minPts, ")"))

# =========================
# 11. SO SANH 3 THUAT TOAN
# =========================
cat("\n================ COMPARISON ================\n")

# KMeans silhouette
km_sil <- silhouette(kmeans_final$cluster, dist_matrix)
km_avg_sil <- mean(km_sil[, 3])

# Hierarchical silhouette
hc_sil <- silhouette(hier_cluster, dist_matrix)
hc_avg_sil <- mean(hc_sil[, 3])

# DBSCAN silhouette (bo noise)
db_labels <- dbscan_final$cluster
db_avg_sil <- NA

if(length(unique(db_labels[db_labels != 0])) >= 2) {
  keep_idx <- db_labels != 0
  db_sil <- silhouette(db_labels[keep_idx], dist(X_scaled[keep_idx, ]))
  db_avg_sil <- mean(db_sil[, 3])
}

comparison <- data.frame(
  Method = c("KMeans", "Hierarchical", "DBSCAN"),
  Parameter = c(
    paste("k =", best_k),
    paste("k =", best_hk),
    paste("eps =", best_eps, ", minPts =", minPts)
  ),
  Avg_Silhouette = c(km_avg_sil, hc_avg_sil, db_avg_sil)
)

print(comparison)

# =========================
# 12. PROFILE CUM
# =========================
cat("\n================ CLUSTER PROFILE ================\n")

if("Age" %in% names(df) & "Income" %in% names(df)) {
  profile_kmeans <- df %>%
    group_by(kmeans_cluster) %>%
    summarise(
      count = n(),
      avg_age = mean(Age, na.rm = TRUE),
      avg_income = mean(Income, na.rm = TRUE)
    )
  
  cat("\nProfile theo KMeans:\n")
  print(profile_kmeans)
}

# =========================
# 13. LUU KET QUA
# =========================
write.csv(df, "clustering_results.csv", row.names = FALSE)
write.csv(comparison, "clustering_comparison.csv", row.names = FALSE)

cat("\nDa luu file:\n")
cat("- clustering_results.csv\n")
cat("- clustering_comparison.csv\n")