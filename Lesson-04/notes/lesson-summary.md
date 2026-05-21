# Lesson 4 — Data Visualization

## Learning Objectives
By the end of this lesson, you will be able to:
* Explain the role and value of data visualization in resolving complex business challenges.
* Generate and customize base R graphics including bar charts, pie charts, histograms, kernel density plots, line charts, box plots, heat maps, and word clouds.
* Describe the limitations of R's base graphics system.
* Construct advanced, layered visualizations using the grammar of graphics package `ggplot2`.
* Export plots into various file formats (PDF, PNG, JPEG, BMP) using graphics devices.

---

## Key Concepts
1. **Visual Communication**: Simplifying high-dimensional, complex data into intuitive shapes, lengths, and colors.
2. **The 5-Number Summary**: The basis of box plots consisting of: Minimum, First Quartile ($Q_1$), Median, Third Quartile ($Q_3$), and Maximum.
3. **Kernel Density Estimation (KDE)**: A non-parametric way to estimate the probability density function of a continuous variable, providing a smoother alternative to histograms.
4. **The Grammar of Graphics (`ggplot2`)**: An architectural framework that breaks charts down into independent semantic components (Data, Aesthetics mapping, Geometries, Scales, Facets, and Layers).
5. **Graphics Devices**: Virtual screens or file formats (e.g., `png()`, `pdf()`) to which R writes plot instructions, concluded by calling `dev.off()`.

---

## Detailed Explanations by Topic

### Topic 1: Introduction to Data Visualization
Data visualization represents data patterns visually, allowing immediate identification of trends, outliers, and correlations that are difficult to see in raw text tables.

#### Case Study: GE's Analysis of Mortality Factors (2013)
* **Goal**: GE's communications group analyzed causes of death across age groups and genders.
* **Solution**: Instead of printing thousands of raw rows, they used visualization tables and charts.
* **Result**: Users could instantly select an age range (e.g., 24–36) and identify the top three statistical health threats, demonstrating how visualization transforms data from overwhelming lists into actionable insights.

---

### Topic 2: Base Graphics in R

R's core graphics engine allows quick plots using built-in functions:

```mermaid
graph TD
    A[Base R Graphics] --> B(barplot: Category comparisons)
    A --> C(pie: Proportions of a whole)
    A --> D(hist: Binned continuous distributions)
    A --> E(plot + density: Smooth continuous distributions)
    A --> F(plot type=b: Line charts over time)
    A --> G(boxplot: Five-number summary distribution)
    A --> H(heatmap: 2D color-coded matrix grids)
    A --> I(wordcloud: Tag frequency display)
```

1. **Bar Charts (`barplot(x)`)**:
   * Displays comparisons between categorical levels.
   * Parameter `horiz = TRUE` creates horizontal bars.
   * Parameter `beside = TRUE` creates grouped bar charts rather than stacked bar charts.
2. **Pie Charts (`pie(x, labels)`)**:
   * Renders circular sector partitions. 3D rendering can be added via the `plotrix` package with `pie3D()`.
   * *Note*: Pie charts are generally discouraged in statistics as the human eye struggles to accurately compare angles and areas compared to linear lengths.
3. **Histograms (`hist(x)`)**:
   * Bins continuous variables into ranges.
   * Parameter `breaks = n` controls the number of intervals (bins).
4. **Kernel Density Plots (`plot(density(x))`)**:
   * Provides a smooth curve showing distribution shape.
   * Can be colored using the `polygon(density_data, col = "color")` function.
5. **Line Charts (`plot(x, y, type = "b")`)**:
   * Plots points connected by lines.
   * Parameter `type = "p"` plots points, `type = "l"` plots lines, and `type = "b"` plots both.
6. **Box Plots (`boxplot(x)`)**:
   * Visualizes the distribution and highlights potential outliers (values exceeding $1.5 \times \text{IQR}$ from the quartiles).
7. **Heat Maps (`heatmap(data)`)**:
   * A color-coded grid mapping matrix values to a color gradient. Useful for correlation matrices.
8. **Word Clouds (`wordcloud(...)`)**:
   * Renders word frequencies in varying font sizes. Requires the `wordcloud` library.

---

### Topic 3: The Base Graphics System Limitations
While useful for quick exploration, R's base plotting system has significant limitations:
* **Cannot Save as Objects**: Base plots are drawn directly to the device; you cannot store a plot in a variable and modify its layers later.
* **Multivariate Complexity**: Creating grids or panel plots (e.g., comparing groups across multiple columns) requires writing loops or managing manual grids using `par(mfrow)`.
* **No Semantic Layering**: Adding elements (e.g., lines, points, texts) requires running separate, sequential commands.
* **Interactive Adjustments**: Once a plot is drawn on the screen, elements cannot be deleted; you must clear the screen and redraw the entire plot.

---

### Topic 4: Advanced Visualization with `ggplot2`
`ggplot2` implements Leland Wilkinson’s **Grammar of Graphics**, allowing programmers to create plots by layering independent components:

$$\text{Plot} = \text{Data} + \text{Aesthetic Mappings (aes)} + \text{Geometries (geom)} + \text{Scales} + \text{Coordinates}$$

* **Data**: The data frame containing the variables.
* **Aesthetics (`aes`)**: Describes how variables map to visual properties (e.g., `x` position, `y` position, `color`, `fill`, `shape`, `size`).
* **Geometries (`geom_*`)**: Specifies the visual mark to render (e.g., `geom_point()`, `geom_bar()`, `geom_density()`, `geom_boxplot()`).
* **Scales**: Controls the mapping from data space to aesthetic space (e.g., specifying x-axis limits, breaks, or color palettes).
* **Layers**: Created using the `+` operator to stack components.

---

### Topic 5: Exporting Graphical Outputs
To programmatically save plots to disk, R uses **Graphics Devices**:
1. Open a graphics device by specifying the file format and name:
   * `pdf("filename.pdf")`
   * `png("filename.png")`
   * `jpeg("filename.jpg", quality = 90)`
   * `bmp("filename.bmp")`
2. Run your plotting commands.
3. Close the device using `dev.off()`. This writes the file to disk and returns control back to the terminal.

---

## Important Formulas or Functions
* **Interquartile Range (IQR)**:
  $$\text{IQR} = Q_3 - Q_1$$
* **Box Plot Limits**:
  $$\text{Lower Whisker} = \max(\text{Minimum}, Q_1 - 1.5 \times \text{IQR})$$
  $$\text{Upper Whisker} = \min(\text{Maximum}, Q_3 + 1.5 \times \text{IQR})$$

---

## R Syntax and Examples
```R
# Saving a base plot to a file
jpeg("my_bar_plot.jpg", width = 800, height = 600)
counts <- table(mtcars$gear)
barplot(counts, main = "Gear Distribution", col = c("red", "blue", "green"))
dev.off() # File is now saved

# Creating a layered ggplot2 boxplot
library(ggplot2)
ggplot(airquality, aes(x = factor(Month), y = Ozone)) +
  geom_boxplot(fill = "lightblue", color = "darkblue", outlier.color = "red") +
  labs(title = "Ozone Levels by Month", x = "Month", y = "Ozone (ppb)") +
  theme_minimal()
```

---

## Common Mistakes / Pitfalls
* **Forgetting `dev.off()`**: Leaving a graphics device open means any subsequent plot commands will write to the file rather than displaying on your screen, and the file on disk will remain locked or corrupted.
* **Using `+` at the start of a line in `ggplot2`**:
  * *Wrong*:
    ```R
    ggplot(mtcars, aes(x = wt, y = mpg))
    + geom_point()
    ```
  * *Effect*: R will evaluate the first line, treat it as a complete statement, and then throw a syntax error on the second line starting with `+`.
  * *Right*: Always place `+` at the end of the line:
    ```R
    ggplot(mtcars, aes(x = wt, y = mpg)) +
      geom_point()
    ```
* **Color vs Fill in ggplot2**:
  * `colour` controls the border, line, or point color.
  * `fill` controls the interior color of shapes like bars, boxes, or polygons.

---

## Practical Takeaways
* When building business presentations, prefer `ggplot2` over base R. It produces cleaner layouts, handles legends automatically, and supports styling templates (`theme_minimal()`).
* Always convert grouping variables (like `Month` or `Cylinder`) to factors (`factor()`) before passing them to ggplot2 discrete axes, otherwise R will treat them as continuous variables and display them on numeric ranges.

---

## Suggested Review Questions
1. When is a Kernel density plot preferred over a standard histogram? Explain.
2. Reconstruct the code to create a stacked bar plot vs. a grouped bar plot using base R graphics.
3. List the 6 layers of the Grammar of Graphics in `ggplot2`.
4. What is the role of `dev.off()` when saving plots? What happens if you forget it?

---

## Short Glossary of Important Terms
* **Aesthetic Mapping**: Binding a column of a dataset to a visual property like position, color, shape, or size in a plot.
* **Geometry (geom)**: The actual graphical object used to represent data (e.g., points, lines, bars).
* **Graphics Device**: An output channel in R (like screen, PDF, PNG) used to draw graphics.
* **IQR**: Interquartile range, the spread of the middle 50% of the dataset.
* **plotrix**: An R package that extends base graphics, notably providing 3D plotting capabilities.
