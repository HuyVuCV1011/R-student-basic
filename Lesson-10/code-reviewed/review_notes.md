# Code Review Notes — Lesson 10: Association Rules

## 1. Bugs & Instabilities Addressed

### A. Local Dataset Reference (Offline execution)
* **Original Code**: downloaded the dataset from Google Drive on every execution.
* **The Fix**: Saved the dataset locally as `market_basket.csv` inside `code-original/` and changed the loading path in `code-reviewed/Lesson 10.R` to `../code-original/market_basket.csv`.

### B. Removal of Redundant Dead Code
* **Original Code**: At the bottom of the script (lines 62–70), there was a dangling duplication of `basket_df <- df %>% ...` that performed column selection and filtering but wasn't assigned to any variable or used in subsequent steps.
* **The Fix**: Unified this block into the main preprocessing pipeline. The duplicate dangling code was completely removed.

### C. Quantity Filter Bug Fix
* **Original Code**: The initial pipeline for `basket_df` (lines 22–29) filtered missing values but did not check if the item quantities were positive. The duplicate dangling block at the bottom did check for `Quantity > 0`.
* **The Fix**: Incorporated the `Quantity > 0` filter directly into the unified preprocessing pipeline to ensure that canceled transactions (which have zero or negative quantities) are excluded from the association rule calculations.

---

## 2. Refactoring & Code Quality Improvements

### A. Package Loading Safeguards
* **The Fix**: Replaced the interactive package installer command `install.packages(...)` with a conditional package loader helper `load_package` that automatically checks for installed dependencies and resolves them before loading.

### B. Multiple Visualization Formats
* **Enhancement**: The original code generated an interactive HTML widget using `htmlwidget` engine, but it would only be shown in the console or temporary viewer during execution and not persisted.
* **The Fix**:
  1. Saved the interactive network graph as a standalone `association_rules.html` file using `htmlwidgets::saveWidget`.
  2. Saved a static version of the network graph as `association_rules.png` using R's default base graphics device.
  3. Added a scatter plot of rules showing Support vs. Confidence colored by Lift, saving it to `rules_scatter.png`.

### C. Output Consolidation
* Consolidated the rules output table to a clean CSV file saved as `../assets/association_rules.csv`.
