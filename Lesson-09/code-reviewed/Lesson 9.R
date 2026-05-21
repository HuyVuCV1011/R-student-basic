# ==============================================================================
# Lesson 9: Clustering - Reviewed & Improved Code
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

# Load required libraries
load_package("dplyr")
load_package("ggplot2")
load_package("cluster")
load_package("factoextra")
load_package("dbscan")

# Create assets and output directories if not present
dir.create("../assets", showWarnings = FALSE)


# ------------------------------------------------------------------------------
# 2. Data Loading & Preprocessing
# ------------------------------------------------------------------------------
# Local path to segmentation dataset
data_csv_path <- "../code-original/segmentation_data.csv"

if (file.exists(data_csv_path)) {
  df <- read.csv(data_csv_path, stringsAsFactors = FALSE)
  print("Raw dataset head:")
  print(head(df))
  
  # Normalize column names (strip whitespace, replace spaces with underscores)
  names(df) <- trimws(names(df))
  names(df) <- gsub(" ", "_", names(df))
  
  # Select modeling features: drop ID (identity column)
  if ("ID" %in% names(df)) {
    df_model <- df %>% select(-ID)
  } else {
    df_model <- df
  }
  
  # Handle potential missing values by imputing with column median
  for (col in names(df_model)) {
    if (is.numeric(df_model[[col]])) {
      df_model[[col]][is.na(df_model[[col]])] <- median(df_model[[col]], na.rm = TRUE)
    }
  }
  
  # Scale normalization: standardizes feature ranges (mean=0, sd=1)
  X_scaled <- scale(df_model)
  print("Data scaled successfully.")
  
  # Create a distance matrix for reuse across clustering algorithms
  dist_matrix <- dist(X_scaled)
  
} else {
  stop(paste("Could not find segmentation_data.csv at", data_csv_path))
}


# ------------------------------------------------------------------------------
# 3. K-Means Clustering Optimization
# ------------------------------------------------------------------------------
cat("\n================ 3. K-MEANS CLUSTERING ================\n")

# 3.1 Elbow Method (Within Sum of Squares)
wss <- c()
k_range <- 2:10

for (k in k_range) {
  set.seed(1)
  km <- kmeans(X_scaled, centers = k, nstart = 25)
  wss <- c(wss, km$tot.withinss)
}

elbow_df <- data.frame(k = k_range, wss = wss)
p_elbow <- ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line(color = "darkblue", size = 1) +
  geom_point(color = "red", size = 3) +
  labs(title = "K-Means: Elbow Method Analysis",
       x = "Number of Clusters (k)",
       y = "Total Within-Cluster Sum of Squares") +
  theme_minimal()

ggsave("../assets/kmeans_elbow.png", plot = p_elbow, width = 8, height = 6)
print("Saved K-Means Elbow plot to ../assets/kmeans_elbow.png")

# 3.2 Silhouette Method
sil_scores <- c()

for (k in k_range) {
  set.seed(1)
  km <- kmeans(X_scaled, centers = k, nstart = 25)
  sil <- silhouette(km$cluster, dist_matrix)
  sil_scores <- c(sil_scores, mean(sil[, 3]))
}

sil_df <- data.frame(k = k_range, silhouette = sil_scores)
print("K-Means Silhouette scores across k:")
print(sil_df)

p_sil <- ggplot(sil_df, aes(x = k, y = silhouette)) +
  geom_line(color = "darkgreen", size = 1) +
  geom_point(color = "orange", size = 3) +
  labs(title = "K-Means: Silhouette Coefficient Analysis",
       x = "Number of Clusters (k)",
       y = "Average Silhouette Width") +
  theme_minimal()

ggsave("../assets/kmeans_silhouette.png", plot = p_sil, width = 8, height = 6)
print("Saved K-Means Silhouette plot to ../assets/kmeans_silhouette.png")

# Extract the optimal K based on maximum silhouette width
best_k <- sil_df$k[which.max(sil_df$silhouette)]
cat("Optimal K selected =", best_k, "\n")

# Run final K-Means with optimal K
set.seed(1)
kmeans_final <- kmeans(X_scaled, centers = best_k, nstart = 25)
df$kmeans_cluster <- kmeans_final$cluster


# ------------------------------------------------------------------------------
# 4. Hierarchical Clustering (Agglomerative)
# ------------------------------------------------------------------------------
cat("\n================ 4. HIERARCHICAL CLUSTERING ================\n")

# Ward's linkage minimizes within-cluster variance
hc <- hclust(dist_matrix, method = "ward.D2")

# Export Dendrogram plot
png("../assets/hierarchical_dendrogram.png", width = 1000, height = 800)
plot(hc, main = "Hierarchical Clustering Dendrogram (Ward.D2 Linkage)", xlab = "Observations", sub = "")
dev.off()
print("Saved Hierarchical Dendrogram to ../assets/hierarchical_dendrogram.png")

# Evaluate cut size using Silhouette width
h_k_range <- 2:10
h_sil_scores <- c()

for (k in h_k_range) {
  h_clusters <- cutree(hc, k = k)
  sil <- silhouette(h_clusters, dist_matrix)
  h_sil_scores <- c(h_sil_scores, mean(sil[, 3]))
}

h_sil_df <- data.frame(k = h_k_range, silhouette = h_sil_scores)
print("Hierarchical cut silhouette scores:")
print(h_sil_df)

p_h_sil <- ggplot(h_sil_df, aes(x = k, y = silhouette)) +
  geom_line(color = "purple", size = 1) +
  geom_point(color = "red", size = 3) +
  labs(title = "Hierarchical: Cut Optimization Analysis",
       x = "Number of Cuts (k)",
       y = "Average Silhouette Width") +
  theme_minimal()

ggsave("../assets/hierarchical_silhouette.png", plot = p_h_sil, width = 8, height = 6)
print("Saved Hierarchical Silhouette plot to ../assets/hierarchical_silhouette.png")

best_hk <- h_sil_df$k[which.max(h_sil_df$silhouette)]
cat("Optimal hierarchical cuts selected =", best_hk, "\n")

# Cut tree and record cluster labels
df$hier_cluster <- cutree(hc, k = best_hk)


# ------------------------------------------------------------------------------
# 5. Density-Based Clustering (DBSCAN)
# ------------------------------------------------------------------------------
cat("\n================ 5. DBSCAN CLUSTERING ================\n")

# Suggested minPts is dimensions + 1
minPts <- ncol(X_scaled) + 1
cat("Determined minPts =", minPts, "\n")

# KNN distance plot to estimate optimal epsilon (eps)
png("../assets/dbscan_knn_dist.png", width = 800, height = 600)
kNNdistplot(X_scaled, k = minPts)
abline(h = 1.5, col = "red", lty = 2) # Target knee boundary
dev.off()
print("Saved DBSCAN kNN distance elbow plot to ../assets/dbscan_knn_dist.png")

# Grid search eps and select optimal parameters using Silhouette width
eps_candidates <- seq(0.5, 3.0, by = 0.1)
dbscan_eval <- data.frame()

for (eps_val in eps_candidates) {
  db <- dbscan(X_scaled, eps = eps_val, minPts = minPts)
  labels <- db$cluster
  
  n_clusters <- length(unique(labels[labels != 0]))
  noise_pct <- mean(labels == 0)
  
  sil_score <- NA
  if (n_clusters >= 2) {
    keep_idx <- labels != 0
    # Evaluate silhouette width on non-noise observations
    if (length(unique(labels[keep_idx])) >= 2) {
      sil <- silhouette(labels[keep_idx], dist(X_scaled[keep_idx, ]))
      sil_score <- mean(sil[, 3])
    }
  }
  
  dbscan_eval <- rbind(
    dbscan_eval,
    data.frame(
      eps = eps_val,
      n_clusters = n_clusters,
      noise_pct = noise_pct,
      silhouette = sil_score
    )
  )
}

print("DBSCAN parameter grid search evaluation:")
print(dbscan_eval)

# Select best Epsilon (ignoring configurations with < 2 clusters or excessive noise)
dbscan_eval_valid <- dbscan_eval %>% filter(!is.na(silhouette), n_clusters >= 2)

if (nrow(dbscan_eval_valid) > 0) {
  best_eps <- dbscan_eval_valid$eps[which.max(dbscan_eval_valid$silhouette)]
} else {
  best_eps <- 1.5 # Fallback epsilon based on elbow estimation
}
cat("Optimal Epsilon selected =", best_eps, "\n")

# Run final DBSCAN with optimal parameters
dbscan_final <- dbscan(X_scaled, eps = best_eps, minPts = minPts)
df$dbscan_cluster <- dbscan_final$cluster


# ------------------------------------------------------------------------------
# 6. Dimensionality Reduction & Visualization (PCA)
# ------------------------------------------------------------------------------
cat("\n================ 6. PCA PLOTS CLUSTER VISUALIZATION ================\n")

# Perform PCA
pca_res <- prcomp(X_scaled)

# Construct plotting data frame using the first 2 Principal Components (PCs)
plot_df <- data.frame(
  PC1 = pca_res$x[, 1],
  PC2 = pca_res$x[, 2],
  kmeans_cluster = as.factor(df$kmeans_cluster),
  hier_cluster = as.factor(df$hier_cluster),
  dbscan_cluster = as.factor(df$dbscan_cluster)
)

# 6.1 KMeans PCA Plot
p_km_pca <- ggplot(plot_df, aes(x = PC1, y = PC2, color = kmeans_cluster)) +
  geom_point(size = 2, alpha = 0.7) +
  labs(title = paste("K-Means Clusters in PCA Space (k =", best_k, ")"),
       x = "PC 1", y = "PC 2", color = "Cluster") +
  theme_minimal()
ggsave("../assets/kmeans_pca.png", plot = p_km_pca, width = 8, height = 6)

# 6.2 Hierarchical PCA Plot
p_hc_pca <- ggplot(plot_df, aes(x = PC1, y = PC2, color = hier_cluster)) +
  geom_point(size = 2, alpha = 0.7) +
  labs(title = paste("Hierarchical Clusters in PCA Space (k =", best_hk, ")"),
       x = "PC 1", y = "PC 2", color = "Cluster") +
  theme_minimal()
ggsave("../assets/hierarchical_pca.png", plot = p_hc_pca, width = 8, height = 6)

# 6.3 DBSCAN PCA Plot
p_db_pca <- ggplot(plot_df, aes(x = PC1, y = PC2, color = dbscan_cluster)) +
  geom_point(size = 2, alpha = 0.7) +
  labs(title = paste("DBSCAN Clusters in PCA Space (eps =", best_eps, ")"),
       x = "PC 1", y = "PC 2", color = "Cluster") +
  theme_minimal()
ggsave("../assets/dbscan_pca.png", plot = p_db_pca, width = 8, height = 6)

print("Saved PCA cluster projection maps to ../assets/ folder.")


# ------------------------------------------------------------------------------
# 7. Model Comparisons & Clustering Profile Exports
# ------------------------------------------------------------------------------
cat("\n================ 7. COMPILING COMPARISONS & PROFILES ================\n")

# Calculate Silhouette averages for comparison table
km_avg_sil <- mean(silhouette(kmeans_final$cluster, dist_matrix)[, 3])
hc_avg_sil <- mean(silhouette(df$hier_cluster, dist_matrix)[, 3])

db_labels <- dbscan_final$cluster
db_avg_sil <- NA
if (length(unique(db_labels[db_labels != 0])) >= 2) {
  keep_idx <- db_labels != 0
  db_avg_sil <- mean(silhouette(db_labels[keep_idx], dist(X_scaled[keep_idx, ]))[, 3])
}

comparison_df <- data.frame(
  Method = c("KMeans", "Hierarchical", "DBSCAN"),
  Parameter = c(
    paste("k =", best_k),
    paste("k =", best_hk),
    paste("eps =", best_eps, ", minPts =", minPts)
  ),
  Avg_Silhouette = round(c(km_avg_sil, hc_avg_sil, db_avg_sil), 4)
)

print("Final Algorithm Performance Comparison:")
print(comparison_df)

# Export metrics and labels to files
write.csv(df, "../assets/clustering_results.csv", row.names = FALSE)
write.csv(comparison_df, "../assets/clustering_comparison.csv", row.names = FALSE)

# Generate Cluster Profile summary for K-Means (interpreting age and income)
if ("Age" %in% names(df) & "Income" %in% names(df)) {
  profile_kmeans <- df %>%
    group_by(kmeans_cluster) %>%
    summarise(
      count = n(),
      avg_age = mean(Age, na.rm = TRUE),
      avg_income = mean(Income, na.rm = TRUE)
    )
  print("K-Means Clusters Demographic Profile:")
  print(profile_kmeans)
  write.csv(profile_kmeans, "../assets/kmeans_cluster_profiles.csv", row.names = FALSE)
}
cat("Clustering script execution completed successfully.\n")
