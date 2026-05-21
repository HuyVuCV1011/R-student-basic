# ==============================================================================
# Lesson 4: Data Visualization - Reviewed & Improved Code
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Safe Package Initialization
# ------------------------------------------------------------------------------
load_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE)) {
    install.packages(package_name, dependencies = TRUE)
    library(package_name, character.only = TRUE)
  }
}

load_package("dplyr")
load_package("ggplot2")
load_package("plotrix") # Required for 3D pie charts (pie3D)

# Ensure assets directory exists for saving plots
dir.create("../assets", showWarnings = FALSE)


# ------------------------------------------------------------------------------
# 2. Base R Graphics: Bar Charts
# ------------------------------------------------------------------------------
data(mtcars)

# A. Simple Bar Plot (Frequency of Gears)
counts_gear <- table(mtcars$gear)
barplot(counts_gear, 
        main = "Simple Bar Plot - Gear Counts", 
        xlab = "Number of Gears", 
        ylab = "Frequency",
        col = c("#de9f18", "cornflowerblue", "darkgreen"))

# B. Horizontal Bar Plot
barplot(counts_gear, 
        horiz = TRUE, 
        main = "Horizontal Bar Plot - Gear Counts", 
        xlab = "Frequency", 
        ylab = "Number of Gears",
        col = c("#de9f18", "cornflowerblue", "darkgreen"))

# C. Stacked Bar Plot (Gears and Engine shape VS)
counts_vs_gear <- table(mtcars$vs, mtcars$gear)
# Row names: 0 (V-engine), 1 (Straight engine)
# Column names: 3, 4, 5 Gears
barplot(counts_vs_gear,
        main = "Car Distribution by Gears and VS (Stacked)",
        xlab = "Number of Gears",
        ylab = "Count",
        col = c("#de9f18", "cornflowerblue"),
        legend.text = c("V-shape", "Straight"),
        args.legend = list(x = "topright"))

# D. Grouped Bar Plot (beside=TRUE)
barplot(counts_vs_gear,
        main = "Car Distribution by Gears and VS (Grouped)",
        xlab = "Number of Gears",
        ylab = "Count",
        col = c("grey", "cornflowerblue"),
        legend.text = c("V-shape", "Straight"),
        beside = TRUE,
        args.legend = list(x = "topright"))


# ------------------------------------------------------------------------------
# 3. Base R Graphics: Pie Charts & Histograms
# ------------------------------------------------------------------------------
# A. Simple Pie Chart
slices <- c(10, 12, 4, 16, 8)
lbls <- c("US", "UK", "Australia", "Germany", "France")
pie(slices, labels = lbls, main = "Simple Pie Chart")

# B. Pie Chart with Calculated Percentages & Rainbow Palette
pct <- round(slices / sum(slices) * 100)
lbls_pct <- paste(lbls, " ", pct, "%", sep = "")
pie(slices, labels = lbls_pct, col = rainbow(length(slices)), main = "Pie Chart with Percentages")

# C. 3D Pie Chart (Requires plotrix)
pie3D(slices, labels = lbls_pct, explode = 0.05, main = "3D Pie Chart")

# D. Histograms (Continuous distributions)
# Simple histogram of Miles Per Gallon
hist(mtcars$mpg, 
     main = "Histogram of Miles Per Gallon", 
     xlab = "Miles Per Gallon (mpg)", 
     col = "lightgray")

# [IMPROVEMENT] Adjusted Bins & Custom Color
# The 'breaks' parameter suggests the number of cells/bins to R.
hist(mtcars$mpg, 
     breaks = 8, 
     col = "darkgreen", 
     main = "Histogram of mpg (8 Breaks)", 
     xlab = "Miles Per Gallon (mpg)")


# ------------------------------------------------------------------------------
# 4. Base R Graphics: Kernel Density & Line Charts & Boxplots
# ------------------------------------------------------------------------------
# A. Kernel Density Plot (Smooth distribution shape)
density_data <- density(mtcars$mpg)
plot(density_data, main = "Kernel Density of Miles Per Gallon")
# Fill the curve area using polygon
polygon(density_data, col = "skyblue", border = "black")

# B. Line Chart (Changes over time / sequences)
weight <- c(2.5, 2.8, 3.2, 4.8, 5.1, 5.9, 6.8, 7.1, 7.8, 8.1)
months <- c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
plot(months, weight, 
     type = "b", # "b" = both points and lines
     col = "red", 
     lwd = 2,    # line width
     pch = 19,   # point shape (solid circle)
     main = "Baby Weight Chart",
     xlab = "Age (Months)",
     ylab = "Weight (kg)")

# C. Base R Boxplot (Five-number summary distribution)
data(airquality)
boxplot(airquality$Ozone,
        main = "Mean Ozone Distribution at Roosevelt Island",
        xlab = "Ozone (Parts Per Billion)",
        col = "green",
        horizontal = TRUE)


# ------------------------------------------------------------------------------
# 5. Advanced Layered Graphics: ggplot2
# ------------------------------------------------------------------------------
# [BUG FIX] Explicit levels sorting in airquality$Month
# Original code converted Month without explicit levels, which works but is prone
# to ordering errors if data is filtered or out of order. We declare levels explicitly.
airquality_clean <- airquality %>%
  mutate(
    Month = factor(Month, levels = 5:9, labels = c("May", "Jun", "Jul", "Aug", "Sep"))
  )

# Layered ggplot Boxplot
p_boxplot <- ggplot(airquality_clean, aes(x = Month, y = Ozone)) + 
  geom_boxplot(fill = "cornflowerblue", colour = "black", outlier.colour = "red") + 
  scale_y_continuous(
    name = "Mean ozone in\nparts per billion", 
    breaks = seq(0, 175, 25), 
    limits = c(0, 175)
  ) + 
  scale_x_discrete(name = "Month") +
  ggtitle("Boxplot of Mean Ozone by Month") +
  theme_minimal()

print(p_boxplot)


# ------------------------------------------------------------------------------
# 6. Saving Graphics to Files (Graphic Output Devices)
# ------------------------------------------------------------------------------
# [NEW EXAMPLE] Saving a base R plot to JPEG
jpeg_path <- "../assets/baby_weight_plot.jpg"
jpeg(jpeg_path, width = 800, height = 600, quality = 90)
plot(months, weight, type = "b", col = "blue", lwd = 2, main = "Exported Baby Weight Chart")
dev.off() # MUST call dev.off() to complete write and lock file
print(paste("Base plot exported to:", jpeg_path))

# [NEW EXAMPLE] Saving a ggplot to PNG using ggsave
png_path <- "../assets/ozone_monthly_boxplot.png"
ggsave(filename = png_path, plot = p_boxplot, width = 8, height = 6, dpi = 300)
print(paste("ggplot exported to:", png_path))
