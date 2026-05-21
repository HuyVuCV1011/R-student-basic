# Code Review Notes — Lesson 9: Clustering

## 1. Bugs & Instabilities Addressed

### A. Local Dataset Reference (Offline execution)
* **Original Code**: downloaded the dataset from Google Drive on every execution.
* **The Fix**: Saved the dataset locally as `segmentation_data.csv` inside `code-original/` and changed the loading path in `code-reviewed/Lesson 9.R` to `../code-original/segmentation_data.csv`.

### B. Package Installation Safeguards
* **Original Code**: checked packages list and installed them, but did so using generic loops without wrapping inside standard R conditional structures.
* **The Fix**: Standardized package loading using a clean `load_package` helper to check and install missing packages, preventing execution blocks from halting.

---

## 2. Refactoring & Code Quality Improvements

### A. Automation of Cluster Hyperparameter Selection
* **Enhancement**: The original code required the user to look at plots (like `kNNdistplot`) and manually hardcode values (like `eps = 1.5`).
* **The Fix**: Automated parameter optimization across all three algorithms using **Silhouette Coefficient Grid Search**:
  1. For K-Means: Selected $k$ with the maximum average silhouette width.
  2. For Hierarchical: Cut tree at the height that maximized average silhouette width.
  3. For DBSCAN: Searched a grid of $\epsilon$ values from $0.5$ to $3.0$ and selected the one that maximized non-noise silhouette width.

### B. Visualization Persistence (Exports to Assets)
* **Enhancement**: The original script displayed multiple plots to the screen, which would overwrite each other or be lost after script completion.
* **The Fix**: Programmatically captured and exported all diagnostic and comparison graphs to the `../assets` folder:
  * `kmeans_elbow.png` (Elbow curve for K-Means).
  * `kmeans_silhouette.png` (Silhouette widths across $k$).
  * `hierarchical_dendrogram.png` (Agglomerative tree visualizer).
  * `hierarchical_silhouette.png` (Silhouette widths for tree cuts).
  * `dbscan_knn_dist.png` (K-nearest neighbors distance plot for $\epsilon$ selection).
  * `kmeans_pca.png`, `hierarchical_pca.png`, `dbscan_pca.png` (Cluster separation visualized in 2D PCA space).

### C. Output Consolidation
* Ensured that final files (`clustering_results.csv`, `clustering_comparison.csv`, and `kmeans_cluster_profiles.csv`) are written directly to the `../assets/` folder to avoid workspace clutter.
