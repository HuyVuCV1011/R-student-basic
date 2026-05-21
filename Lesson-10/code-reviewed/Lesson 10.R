# ==============================================================================
# Lesson 10: Association Rules - Reviewed & Improved Code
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
load_package("readr")
load_package("dplyr")
load_package("stringr")
load_package("arules")
load_package("arulesViz")
load_package("htmlwidgets")

# Create assets directory if it does not exist
dir.create("../assets", showWarnings = FALSE)


# ------------------------------------------------------------------------------
# 2. Data Loading & Preprocessing
# ------------------------------------------------------------------------------
# Load local dataset
csv_path <- "../code-original/market_basket.csv"

if (file.exists(csv_path)) {
  df <- read.csv(csv_path, stringsAsFactors = FALSE)
  print("Raw dataset head:")
  print(head(df))
  
  # Normalize column names
  names(df) <- trimws(names(df))
  
  # Extract basket items, ensuring Quantity is positive (valid transactions only)
  # Replaced the redundant dangling code block from the original with this unified pipe:
  basket_df <- df %>%
    select(Order_ID, Item, Quantity) %>%
    filter(!is.na(Order_ID), !is.na(Item), Quantity > 0) %>%
    mutate(
      Order_ID = as.character(Order_ID),
      Item = as.character(Item)
    ) %>%
    distinct(Order_ID, Item) # Remove duplicate items within the same order
  
  # Group items by Order_ID to create a list of transactions
  trans_list <- basket_df %>%
    group_by(Order_ID) %>%
    summarise(items = list(unique(Item)), .groups = "drop") %>%
    pull(items)
  
  # Convert list into a transactions object for arules
  trans <- as(trans_list, "transactions")
  
  cat("\n===== TRANSACTION SUMMARY =====\n")
  print(summary(trans))
  
} else {
  stop(paste("Could not find market_basket.csv at", csv_path))
}


# ------------------------------------------------------------------------------
# 3. Association Rule Mining using Apriori
# ------------------------------------------------------------------------------
# Run Apriori with min support 1% and min confidence 30%
rules <- apriori(
  trans,
  parameter = list(supp = 0.01, conf = 0.3, minlen = 2)
)

# Sort rules by Lift (strength of association)
rules_sorted <- sort(rules, by = "lift", decreasing = TRUE)

cat("\nTop 10 Association Rules by Lift:\n")
inspect(head(rules_sorted, 10))

# Convert rules to a data frame and export to CSV
rules_df <- as(rules_sorted, "data.frame")
write.csv(rules_df, "../assets/association_rules.csv", row.names = FALSE)
print("Saved rules comparison table to ../assets/association_rules.csv")


# ------------------------------------------------------------------------------
# 4. Visualizations
# ------------------------------------------------------------------------------
# 4.1 Save interactive HTML network widget
tryCatch({
  widget <- plot(rules_sorted, method = "graph", engine = "htmlwidget")
  saveWidget(widget, file = "../assets/association_rules.html", selfcontained = TRUE)
  print("Saved interactive HTML widget to ../assets/association_rules.html")
}, error = function(e) {
  warning("Could not save htmlwidget. Make sure pandoc is installed: ", e$message)
})

# 4.2 Save static network plot using default base engine
png("../assets/association_rules.png", width = 800, height = 800)
plot(rules_sorted, method = "graph", engine = "default")
dev.off()
print("Saved static rules network graph to ../assets/association_rules.png")

# 4.3 Save scatter plot of support vs confidence
png("../assets/rules_scatter.png", width = 800, height = 600)
plot(rules, method = "scatterplot", measure = c("support", "confidence"), shading = "lift")
dev.off()
print("Saved rules scatter plot to ../assets/rules_scatter.png")
