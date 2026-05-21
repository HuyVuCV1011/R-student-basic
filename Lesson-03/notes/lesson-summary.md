# Lesson 3 — Data Structures

## Learning Objectives
By the end of this lesson, you will be able to:
* Identify and contrast the six primary data structures in R (Atomic Vectors, Lists, Matrices, Arrays, Factors, and Data Frames) based on their dimensionality and homogeneity.
* Assign values to data structures by importing and exporting data using CSV, Excel, TXT, and Minitab formats.
* Manipulate matrix and list structures using the `apply` family of functions (`apply()`, `lapply()`, and `sapply()`).
* Write efficient data manipulation pipelines using the core verbs of the `dplyr` package (`select()`, `filter()`, `arrange()`, `mutate()`, and `summarize()`).

---

## Key Concepts
1. **Homogeneity vs. Heterogeneity**:
   * *Homogeneous* structures store elements of the exact same data type (Atomic Vectors, Matrices, Arrays, Factors).
   * *Heterogeneous* structures store elements of mixed data types (Lists, Data Frames).
2. **Dimensionality**:
   * *1-Dimensional*: Atomic Vectors, Lists, Factors.
   * *2-Dimensional*: Matrices, Data Frames.
   * *n-Dimensional*: Arrays.
3. **Strings as Factors**: The historical default in R that converts character strings to factors during data frame creation. We use `stringsAsFactors = FALSE` to prevent this behavior.
4. **Data Manipulation Verbs**: High-level readable functions in `dplyr` that replace complex, error-prone base R subsetting syntax.

---

## Detailed Explanations by Topic

### Topic 1: Identifying Data Structures

| Dimensionality | Homogeneous (Same Type) | Heterogeneous (Different Types) |
| :--- | :--- | :--- |
| **1D** | Atomic Vector | List |
| **2D** | Matrix | Data Frame |
| **nD** | Array | *Not standard in base R* |

#### 1. Atomic Vectors
* **Definition**: A one-dimensional sequence of elements of the same data type.
* **Creation**: Created using the combine function `c()` or the sequence operator `:` (e.g., `x <- 1:5`).
* **Indexing**: Access elements by position inside square brackets (e.g., `vec[1]` or `vec[c(2,4)]`). R indexing starts at **1**.

#### 2. Matrices
* **Definition**: A two-dimensional grid of homogeneous elements.
* **Creation**: Created using `matrix(vector, nrow, ncol, byrow = FALSE)`.
  * *`byrow = FALSE`* (default): Fills the matrix column-by-column.
  * *`byrow = TRUE`*: Fills the matrix row-by-row.
* **Indexing**: Double coordinate indexing `[row, column]`. E.g., `mat[1, 2]` gets the element at row 1, column 2. Leaving a coordinate blank selects the entire dimension (e.g., `mat[1, ]` selects the first row).

#### 3. Arrays
* **Definition**: An n-dimensional extension of a matrix, holding homogeneous elements.
* **Creation**: Created using `array(vector, dim = c(rows, cols, matrices), dimnames = list(...))`.
* **Indexing**: Multi-coordinate indexing, e.g., `arr[row, col, matrix_idx]`.

#### 4. Factors
* **Definition**: A special vector type used to store categorical data with predefined, finite levels (e.g., gender, educational level).
* **Creation**: Created using `factor(vector, levels = c(...))`.
* **Note**: Levels represent the categories, and R stores factors internally as integers mapped to these text labels.

#### 5. Data Frames
* **Definition**: A two-dimensional table where columns can have different data types (heterogeneous), but all columns must be vectors of the *same length*.
* **Creation**: Created using `data.frame(col1, col2, ..., stringsAsFactors = FALSE)`.
* **Indexing**: Accessed via coordinates `[row, column]` or column names using the dollar operator `df$column_name`.

#### 6. Lists
* **Definition**: A one-dimensional heterogeneous container. Elements can be of any type, structure, or length (including vectors, matrices, data frames, or other lists).
* **Creation**: Created using `list(elem1, elem2, ...)`.
* **Indexing**: Single brackets `list[1]` return a sublist containing the element. Double brackets `list[[1]]` or `list$name` extract the actual object stored inside that position.

---

### Topic 2: Importing and Exporting Data

#### Importing Data
1. **CSV (Comma Separated Values)**:
   ```R
   my_data <- read.csv("file.csv", sep = ",")
   ```
2. **Excel Files**: Requires external packages (`readxl` is recommended for reading; `gdata` or `XLConnect` are alternatives).
   ```R
   library(readxl)
   my_data <- read_excel("file.xlsx", sheet = "Sheet1")
   ```
3. **Plain Text / Tables**: Cells separated by whitespaces.
   ```R
   my_data <- read.table("file.txt", header = TRUE)
   ```
4. **Minitab Files**:
   ```R
   library(foreign)
   my_data <- read.mtp("file.mtp")
   ```
5. **Interactive File Selection**: Opens a native GUI dialog box to choose a file.
   ```R
   my_path <- file.choose()
   my_data <- read_excel(my_path)
   ```

#### Exporting Data
* **CSV**: `write.csv(my_data, file = "output.csv", row.names = FALSE)`
* **Excel**: `xlsx::write.xlsx(my_data, "output.xlsx")`
* **Table**: `write.table(my_data, "output.txt", sep = "\t")`

---

### Topic 3: Data Manipulation (apply Family vs. dplyr)

#### The `apply` Family of Functions
Used to apply a function over dimensions, avoiding explicit `for` loops in R.

1. **`apply(x, margin, FUN)`**: Used for matrices and arrays.
   * `margin = 1`: Apply function to each row.
   * `margin = 2`: Apply function to each column.
   * *Example*: `apply(my_matrix, 1, sum)` calculates row sums.
2. **`lapply(list_or_vec, FUN)`**: Applies a function to each element of a list/vector and returns a **list**.
3. **`sapply(list_or_vec, FUN)`**: Similar to `lapply()`, but automatically simplifies the result:
   * Returns a **vector** if elements are single values.
   * Returns a **matrix** if elements are vectors of equal length (>1).
   * Returns a **list** if elements cannot be simplified.

---

#### The `dplyr` Package
Part of the tidyverse, `dplyr` uses simple verbs to manipulate data frames.

```mermaid
graph TD
    A[dplyr Verbs] --> B(select: Columns)
    A --> C(filter: Rows)
    A --> D(arrange: Sorting)
    A --> E(mutate: Add/modify columns)
    A --> F(summarize: Aggregate rows)
```

1. **`select(df, col1, col2)`**: Selects columns.
   * Helpers: `starts_with("prefix")`, `ends_with("suffix")`, `contains("substring")`.
2. **`filter(df, condition)`**: Selects rows where condition is TRUE.
   * *Note*: Multiple conditions can be separated by `,` (AND) or `|` (OR).
3. **`arrange(df, col1, desc(col2))`**: Sorts rows. Default is ascending; wrap column in `desc()` for descending.
4. **`mutate(df, new_col = expression)`**: Computes and adds a new column to the data frame.
5. **`summarize(df, stat = FUN(col))`**: Summarizes columns to a single row (often combined with `group_by()`).
   * Common helper aggregators: `n()` (count rows), `n_distinct()` (unique count), `mean()`, `sd()`, `min()`, `max()`.

---

## Important Formulas or Functions
* **Dimensions**: `dim(x)` returns rows and columns of a matrix or data frame.
* **Simplification Rule of `sapply`**:
  $$\text{sapply}(L, f) \rightarrow \begin{cases} \text{vector} & \text{if } \text{len}(f(x)) = 1 \ \forall \ x \in L \\ \text{matrix} & \text{if } \text{len}(f(x)) = k \ \forall \ x \in L \\ \text{list} & \text{otherwise} \end{cases}$$

---

## R Syntax and Examples
```R
# Creating a Matrix
m <- matrix(1:6, nrow = 2, ncol = 3, byrow = TRUE)
# Results in:
#      [,1] [,2] [,3]
# [1,]    1    2    3
# [2,]    4    5    6

# Creating a Data Frame safely
df <- data.frame(
  name = c("Joe", "Nancy"),
  age = c(27, 26),
  stringsAsFactors = FALSE
)

# dplyr pipeline example using pipes
library(dplyr)
result <- mtcars %>%
  filter(cyl == 4, hp > 70) %>%
  select(mpg, hp, wt) %>%
  arrange(desc(mpg))
```

---

## Common Mistakes / Pitfalls
* **Using `<-` inside `data.frame()`**:
  * *Wrong*: `df <- data.frame(name <- c("Joe"), age <- c(27))`
  * *Effect*: R will name the columns literally as `name....c..Joe..` and perform assignments in the global environment.
  * *Right*: `df <- data.frame(name = c("Joe"), age = c(27))`
* **Using `||` instead of `|` in `filter()`**:
  * *Wrong*: `filter(mtcars, cyl == 4 || am == 1)`
  * *Effect*: `||` only checks the first element of the columns, returning a single logical value for the entire table. R will either return all rows or zero rows.
  * *Right*: Use `|` (element-wise OR) in `filter()`.
* **Single vs. Double Brackets in Lists**:
  * `list[1]` returns a list containing the first element (retains list container).
  * `list[[1]]` returns the actual underlying object.

---

## Practical Takeaways
* When writing data analysis code in R, prioritize vectorized functions (`apply`, `lapply`, `sapply`) and `dplyr` pipelines instead of writing `for` loops. This dramatically improves performance and readability.
* Always check the structure of your loaded dataset using `str(my_data)` or `glimpse(my_data)` immediately after importing to ensure data types are correctly interpreted (e.g., dates are not treated as strings).

---

## Suggested Review Questions
1. Compare list indexing using `my_list[3]` and `my_list[[3]]`. What does each return?
2. What happens if you try to put a character string into a numeric matrix? Why?
3. Write a `dplyr` pipeline that groups the `mtcars` dataset by transmission type (`am`), filters for cars with `mpg > 15`, and calculates the average weight (`wt`) for each group.
4. Why is using `stringsAsFactors = TRUE` sometimes dangerous when loading data frames in R?

---

## Short Glossary of Important Terms
* **Homogeneous**: A data structure that requires all of its elements to be of the same type.
* **Heterogeneous**: A data structure that can store elements of different data types.
* **Atomic Vector**: The basic one-dimensional homogeneous structure in R.
* **Factor**: A data structure used to handle categorical fields, matching text labels to underlying integers.
* **dplyr**: An R package designed for data manipulation, containing a grammar of data manipulation verbs.
* **Simplify**: The behavior of converting a list of outputs into a simpler structure (vector or matrix) when the output dimensions permit.
