# Lesson 2 — Introduction to R Programming

## Learning Objectives
By the end of this lesson, you will be able to:
* Describe the importance and key features of R in statistical computing and business decision-making.
* Identify the six basic data types in R and explain how variables (identifiers) are named and managed.
* Apply arithmetic, relational, logical, and assignment operators in R expressions.
* Implement conditional statements (`if...else`, `ifelse()`, and `switch()`) to control program flow.
* Construct iteration loops (`for`, `while`, and `repeat`) and manage loop execution using control statements (`break`, `next`).
* Execute R scripts from different environments using `source()`, `Rscript`, and `R CMD BATCH`.
* List and apply commonly used core R utility functions.

---

## Key Concepts
1. **The Comprehensive R Archive Network (CRAN)**: The official repository hosting R sources, binaries, extensions, documentation, and over 20,000 packages.
2. **Implicit Vectorization**: R is designed around vectors; operations are frequently applied element-wise automatically.
3. **Six Atomic Data Types**: Logical, Numeric, Integer, Complex, Character, and Raw.
4. **Variable Naming Rules**: Strictly enforced syntax rules for variable identifiers.
5. **Short-Circuit vs. Element-Wise Logical Operators**:
   * `&` and `|` operate element-wise across entire vectors.
   * `&&` and `||` evaluate only the first element (short-circuiting).

---

## Detailed Explanations by Topic

### Topic 1: Importance and Role of R in Data Analytics
R is a free, open-source language developed for statistical computation, machine learning, and data visualization.

#### Case Study: Sainsbury's Supermarket Comeback (2016)
* **Problem**: Facing severe competition and sales declines, Sainsbury's suffered a drop in share value.
* **Solution**: Sainsbury's integrated R with their big data server.
* **Mechanism**:
  1. Transaction data is refreshed from local stores every 30 minutes.
  2. R scripts run time-series forecasting models to predict sales patterns.
  3. If sales slip below a dynamic bottom cut-off threshold, the system triggers alerts.
  4. R implements the *Apriori algorithm* to identify product associations, triggering real-time discounts on coupled items.
* **Outcome**: Sainsbury's successfully reversed declining trends, becoming the FTSE 100 index's top riser.

---

### Topic 2: Data Types and Variables in R

#### The Six Atomic Data Types
1. **Logical**: Boolean values (`TRUE` or `FALSE`). Short forms `T` and `F` exist but are not recommended as they can be overwritten.
2. **Numeric**: Double-precision floating-point numbers (e.g., `18.5`, `6`). All numbers are numeric by default in R.
3. **Integer**: Explicit integers, created by appending an `L` suffix (e.g., `8L`, `45L`).
4. **Complex**: Real and imaginary components (e.g., `7 + 5i`).
5. **Character**: String literals enclosed in single or double quotes (e.g., `"Smith"`, `'g'`).
6. **Raw**: Stored as raw hexadecimal bytes (e.g., `"Hello"` represented as `68 65 6c 6c 6f`).

#### Variable Naming Rules
Variables are names assigned to memory blocks. Their identifiers must follow these constraints:
* **Allowed Characters**: A combination of letters, numbers, underscores (`_`), and periods (`.`).
* **Starting Rule**: Must begin with a letter or a period.
* **Special Restriction**: If a variable name starts with a period, it *cannot* be immediately followed by a number (e.g., `.2var` is invalid, `.var2` is valid).
* **Case Sensitivity**: R is case-sensitive (`myVar` and `myvar` are different).
* **Reserved Words**: Language keywords (e.g., `if`, `else`, `while`, `function`, `TRUE`, `FALSE`) cannot be used.

---

### Topic 3: R Operators

#### 1. Arithmetic Operators
Used for mathematical calculations.
* `+` (Addition)
* `-` (Subtraction)
* `*` (Multiplication)
* `/` (Division)
* `^` (Exponentiation)
* `%%` (Modulus/Remainder) — e.g., `17 %% 3 = 2`
* `%/%` (Integer Division) — e.g., `17 %/% 3 = 5`

#### 2. Relational Operators
Compare two values and return logical values (`TRUE`/`FALSE`).
* `<` (Less than)
* `>` (Greater than)
* `<=` (Less than or equal to)
* `>=` (Greater than or equal to)
* `==` (Equal to)
* `!=` (Not equal to)

#### 3. Logical Operators
Perform Boolean logic.
* `!` (Logical NOT): Inverts a logical value.
* `&` (Element-wise AND): Evaluates all elements of vector comparison.
* `&&` (Short-circuit AND): Evaluates only the first elements of vectors.
* `|` (Element-wise OR): Evaluates all elements of vector comparison.
* `||` (Short-circuit OR): Evaluates only the first elements of vectors.

#### 4. Assignment Operators
Used to store values in variables.
* Left assignment: `<-` (standard) or `=`
* Right assignment: `->` (e.g., `10 -> x`)

---

### Topic 4: Conditional Statements

#### 1. `if...else` and Nested structures
Executes code blocks based on conditions.
```R
x <- 0
if (x < 0) {
  print("Negative")
} else if (x > 0) {
  print("Positive")
} else {
  print("Zero")
}
```

#### 2. The Vectorized `ifelse()` Function
Evaluates a logical vector and returns values element-by-element.
* **Syntax**: `ifelse(condition, value_if_true, value_if_false)`
* **Example**: `ifelse(c(10, 15, 20) >= 18, "Major", "Minor")` returns `c("Minor", "Minor", "Major")`.

#### 3. The `switch()` Statement
Branches execution based on matching an index or a character string.
```R
status <- "Major"
switch(status,
  Major = print("Age is greater than 18"),
  Minor = print("Age is less than 18")
)
```

---

### Topic 5: Loops and Loop Controls

#### 1. `for` Loop
Iterates over a sequence or vector.
```R
for (i in 1:5) {
  print(i)
}
```

#### 2. `while` Loop
Repeatedly executes code while a condition is true.
```R
i <- 1
while (i < 6) {
  print(i)
  i <- i + 1
}
```

#### 3. `repeat` Loop
An infinite loop that runs until an explicit `break` statement is encountered.
```R
i <- 1
repeat {
  print(i)
  i <- i + 1
  if (i == 6) {
    break
  }
}
```

#### Loop Control Statements
* **`break`**: Immediately halts the loop and exits.
* **`next`**: Skips the rest of the current loop iteration and moves to the next iteration (equivalent to `continue` in other languages).

---

### Topic 6: Executing R Scripts
An R script is a plain text file saved with the `.R` extension.
1. **Inside R / RStudio**: Use the `source()` function.
   ```R
   source("my_script.R")
   ```
2. **From System Terminal (Immediate Execution)**:
   ```bash
   Rscript my_script.R
   ```
3. **From System Terminal (Batch Execution)**: Saves output to a log file (`my_script.Rout`).
   ```bash
   R CMD BATCH my_script.R
   ```

---

### Topic 7: Key R Utility Functions

| Function | Description | Example |
| :--- | :--- | :--- |
| `c(...)` | Combines arguments into a vector | `c(1, 2, 3)` |
| `append(x, values)` | Appends values to a vector | `append(c(1,2), 3)` |
| `identical(a, b)` | Checks if two objects are exactly equal | `identical(5, 5L)` (FALSE) |
| `length(x)` | Returns the number of elements in an object | `length(c(1,2,3))` |
| `ls()` | Lists all objects in the current workspace | `ls()` |
| `range(x)` | Returns the minimum and maximum values | `range(c(1, 5, 2))` (1, 5) |
| `rep(x, n)` | Repeats the value `x` a total of `n` times | `rep(9, 3)` (9, 9, 9) |
| `rev(x)` | Reverses the order of elements in `x` | `rev(c(1,2))` (2, 1) |
| `seq(from, to, by)`| Generates a regular sequence | `seq(1, 5, 2)` (1, 3, 5) |
| `unique(x)` | Returns a vector with duplicate values removed| `unique(c(1,1,2))` (1, 2) |
| `tolower(s)` | Converts strings to lower case | `tolower("Hi")` ("hi") |
| `toupper(s)` | Converts strings to upper case | `toupper("Hi")` ("HI") |
| `summary(x)` | Computes descriptive summaries | `summary(mtcars)` |
| `str(x)` | Displays the structure of an object | `str(df)` |
| `class(x)` | Returns the high-level class of an object | `class("hello")` ("character") |
| `mode(x)` | Gets the storage mode / type | `mode(8L)` ("numeric") |

---

## Important Formulas or Functions
* Modulo Operator: `x %% y` (returns the remainder).
* Integer Division: `x %/% y` (returns the quotient truncated to integer).

---

## R Syntax and Examples
```R
# Variable assignments
a <- 10
b <- 3

# Modulus and Integer division
mod_val <- a %% b  # Result: 1
div_val <- a %/% b # Result: 3

# Logical vector comparison
v1 <- c(TRUE, FALSE, TRUE)
v2 <- c(TRUE, TRUE, FALSE)

v1 & v2   # Element-wise AND: TRUE FALSE FALSE
v1 && v2  # Short-circuit AND (evaluates only first element): TRUE

# Vectorized conditional check
grades <- c(85, 45, 90, 72)
status <- ifelse(grades >= 50, "Pass", "Fail")
# status is c("Pass", "Fail", "Pass", "Pass")
```

---

## Common Mistakes / Pitfalls
* **Using `=` instead of `<-`**: While `=` works for assignment, it is a bad style practice in R as it is also used to pass arguments to functions. Stick to `<-` for variables.
* **Vectorized vs Short-Circuit Logical Operators**: Using `&&` in `if` conditions is correct, but using `&&` on vectors causes R to ignore elements beyond the first, leading to silent bugs.
* **Period Followed by Digit**: Beginners often write `.2var` expecting it to be a valid variable name, but starting with a period means no digits are allowed next.
* **Forgetting the `L` suffix for Integers**: In R, writing `x <- 5` creates a double-precision float (numeric). To save memory and match types exactly, write `x <- 5L`.

---

## Practical Takeaways
* R is a vectorized language; functions and operators operate over vectors implicitly, which is highly efficient.
* Always use `ifelse()` for vector operations instead of iterating with a `for` loop combined with `if...else`.

---

## Suggested Review Questions
1. How does R differ in variable assignments and basic math from other languages like Python?
2. What happens if you evaluate `c(TRUE, FALSE) && c(TRUE, TRUE)`? Explain why the output is just a single logical value.
3. List the variable naming rules. Is `_var` a valid name? What about `.3var`?
4. Write a script that checks if a number is even, odd, or zero using a nested `if...else` structure.
5. What is the difference between `break` and `next` statements?

---

## Short Glossary of Important Terms
* **Identifier**: The unique name given to an object, function, or variable.
* **CRAN**: Comprehensive R Archive Network, a network of servers distributing R and its packages.
* **Vectorization**: The process of applying mathematical operations to entire vectors at once, without writing explicit loops.
* **Short-circuit evaluation**: Evaluating logical expressions from left to right, stopping as soon as the outcome is determined.
* **Source**: An R command `source()` used to read and execute an external R script file.
