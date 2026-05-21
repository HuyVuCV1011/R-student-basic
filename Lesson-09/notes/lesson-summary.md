# Lesson 9 — Clustering

## Learning Objectives
By the end of this lesson, you will be able to:
* Explain the concepts of unsupervised learning and how clustering differs from classification.
* Describe the mechanisms of three major clustering families: prototype-based (K-means), hierarchical (Agglomerative & Divisive), and density-based (DBSCAN).
* Determine the optimal number of clusters using the Elbow Method and Silhouette Analysis.
* Interpret hierarchical dendrograms and perform cluster cutting in R.
* Configure density parameters ($eps$ and $minPts$) for DBSCAN using $k$-nearest neighbor distance plots.
* Use Principal Component Analysis (PCA) to project high-dimensional clusters onto a 2D visualization plane.
* Profile clusters to extract actionable business insights from consumer segments.

---

## Clustering Families Comparison

```mermaid
graph TD
    A[Clustering Methods] --> B(Prototype-Based:<br/>K-Means)
    A --> C(Hierarchical:<br/>hclust, agnes, diana)
    A --> D(Density-Based:<br/>DBSCAN)
    B --> B1(Uses Centroids/Medoids)
    C --> C1(Builds tree-like Dendrograms)
    D --> D1(Identifies clusters of arbitrary shapes)
```

### 1. Prototype-Based Clustering (K-Means)
* Assumes clusters are spherical and groups are represented by a central point (prototype).
* **Algorithm Steps**:
  1. Pick $k$ random centroids.
  2. Assign each data point to the nearest centroid (using Euclidean distance).
  3. Recompute centroids as the mean of all points assigned to that cluster.
  4. Repeat until centroids stabilize.
* **Limitations**: Highly sensitive to initial centroid selection (mitigated by multiple random restarts `nstart`) and struggles with non-spherical or overlapping clusters.

### 2. Hierarchical Clustering
* Builds a tree of nested clusters.
* **Agglomerative (Bottom-Up)**: Starts with each observation as a separate cluster and successively merges them based on distance metrics.
* **Divisive (Top-Down)**: Starts with all observations in one cluster and recursively splits them.
* **Linkage Criteria** (methods to define distance between two clusters):
  * *Single Linkage*: Minimum distance between any single point in Cluster A and Cluster B.
  * *Complete Linkage*: Maximum distance between any point in Cluster A and Cluster B.
  * *Average Linkage*: Average distance between all pairs.
  * *Ward's Linkage*: Minimizes the total within-cluster variance.

### 3. Density-Based Clustering (DBSCAN)
* Groups points that are close to each other based on a distance measurement ($eps$) and a minimum number of points ($minPts$).
* **Core Points**: Points with at least $minPts$ within their $eps$-neighborhood.
* **Border Points**: Points within $eps$-neighborhood of a core point but have fewer than $minPts$ neighbors.
* **Noise Points (Outliers)**: Points that are neither core nor border points.
* **Key Benefit**: Can discover clusters of arbitrary shapes and automatically filters noise.

---

## Optimal Cluster Selection

### 1. The Elbow Method
* Computes the Total Within-Cluster Sum of Squares (WSS) for different values of $k$:
  $$\text{WSS} = \sum_{j=1}^k \sum_{x \in C_j} d(x, \mu_j)^2$$
* Look for the "elbow" point where the rate of decrease in WSS slows down significantly.

### 2. Silhouette Analysis
* Measures how similar an object is to its own cluster (cohesion) compared to other clusters (separation).
* The **Silhouette Coefficient** for a single point $i$ is:
  $$s(i) = \frac{b(i) - a(i)}{\max(a(i), b(i))}$$
  *(where $a(i)$ is the mean distance within the cluster, and $b(i)$ is the mean distance to the nearest neighboring cluster).*
* Average silhouette width ranges from $-1$ to $+1$. A value closer to $+1$ indicates strong clustering configuration.

---

## R Syntax and Examples
```R
# Standard scale normalization (mandatory for clustering)
X_scaled <- scale(data)

# Run K-Means
fit_km <- kmeans(X_scaled, centers = 3, nstart = 25)

# Hierarchical Clustering using Ward's method
hc_fit <- hclust(dist(X_scaled), method = "ward.D2")
clusters <- cutree(hc_fit, k = 3)

# DBSCAN
library(dbscan)
fit_db <- dbscan(X_scaled, eps = 1.5, minPts = 5)
```

---

## Common Mistakes / Pitfalls (Slide Critiques)

### 1. Hardcoded Paths in Slides (Slide Page 26 & Page 32)
* **The Slide Error**: The code examples print hardcoded paths like `raw <- read.csv("C:/DataMining/Data/unempstates.csv")` and `food <- read.csv("C:/DataMining/Data/protein.csv")`.
* **The Correction**: Hardcoding absolute paths to a specific user's C drive guarantees code failure on any other machine. Relative paths must be used, or datasets should be bundled inside local project directories.

### 2. Lack of Normalization (Scale) Warnings
* **The Slide Error**: The slides explain distance metrics (Euclidean) but fail to mention that features with different units/scales will dominate the calculations.
* **The Correction**: Standardizing numerical data using `scale()` is an essential first step before calculating distance matrices or running $K$-means/Hierarchical clustering.

---

## Suggested Review Questions
1. Why is K-Means clustering classified as an unsupervised learning algorithm? Explain the role of labels.
2. Given features: Annual Salary (USD, range 20k to 500k) and Age (years, range 18 to 80). If we run K-Means without scaling, how will it affect the cluster centroids?
3. Interpret a dendrogram. What does the height of the vertical branches represent?
4. In DBSCAN, what happens if $eps$ is set too small? What happens if it is set too large?
