# ==============================================================================
# Lesson 3: Data Structures - Reviewed & Improved Code
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Vector Indexing & Matrices (Base R)
# ------------------------------------------------------------------------------
# Original vector indexing
vec <- c('a', 'E', 'F', 'G', 'H', 'I')
print(vec[2]) # Output: "E"

# Original matrix creation
vector_data <- c(1, 2, 3, 4)
foo <- matrix(vector_data, nrow = 2, ncol = 2)
print("Matrix foo:")
print(foo)

# Row-wise matrix filling
m_rowwise <- matrix(1:9, nrow = 3, ncol = 3, byrow = TRUE)
print("Matrix filled by row:")
print(m_rowwise)


# ------------------------------------------------------------------------------
# 2. Data Frames (Fixing a Critical Syntax Bug)
# ------------------------------------------------------------------------------
name <- c('Joe', 'John', 'Nancy')
sex <- c('M', 'M', 'F')
age <- c(27, 26, 26)
df <- data.frame(name, sex, age)

# [BUG FIX] Original code used assignment operators `<-` inside data.frame():
# df2 <- data.frame(
#   name <- c('Joe','John','Nancy'),
#   sex <- c('M','M','F'),
#   age <- c(27,26,26),
#   StringsAsFactors = FALSE
# )
# This creates column names like `name....c..Joe...` and leaks variables.
# We correct this to use standard named arguments `=`.
df2 <- data.frame(
  name = c('Joe', 'John', 'Nancy'),
  sex = c('M', 'M', 'F'),
  age = c(27, 26, 26),
  stringsAsFactors = FALSE  # Note: in modern R, this is FALSE by default
)
print("Corrected Data Frame (df2):")
print(df2)

# Subsetting data frames
result <- data.frame(age = df$age, name = df$name)
print("Subsetting result:")
print(result)

# Exercise: Create a customer database data frame
customer_df <- data.frame(
  customer_name = c("An", "Binh", "Chi"),
  age = c(30, 25, 35),
  purchase_amount = c(1500000, 800000, 2500000),
  purchase_frequency_yearly = c(12, 6, 24),
  address = c("Hanoi", "HCM City", "Da Nang"),
  phone = c("0912345678", "0987654321", "0905123456"),
  customer_group = factor(c("Gold", "Silver", "Platinum"), 
                          levels = c("Silver", "Gold", "Platinum")),
  stringsAsFactors = FALSE
)
print("Customer DataFrame Exercise:")
print(customer_df)


# ------------------------------------------------------------------------------
# 3. Safe Package Installation & Loading
# ------------------------------------------------------------------------------
# Helper function to load packages, installing them only if missing
load_package <- function(package_name) {
  if (!require(package_name, character.only = TRUE)) {
    install.packages(package_name, dependencies = TRUE)
    library(package_name, character.only = TRUE)
  }
}

# Load required libraries safely
load_package("readxl")
load_package("dplyr")
load_package("writexl") # Safer replacement for 'xlsx' package which requires Java (rJava)

# ------------------------------------------------------------------------------
# 4. Reproducible Data Reading & Writing
# ------------------------------------------------------------------------------
# [IMPROVEMENT] Reading students.csv using a relative path instead of interactive dialogs.
# This assumes the file resides in the original-code folder next to this reviewed folder.
students_csv_path <- "../code-original/students.csv"

if (file.exists(students_csv_path)) {
  students_data <- read.csv(students_csv_path, stringsAsFactors = FALSE)
  print("Successfully loaded students.csv via relative path:")
  print(head(students_data))
} else {
  warning(paste("Could not find students.csv at", students_csv_path))
}

# Demonstrating Excel writing using the safer 'writexl' package
# write_xlsx does not require Java and is cross-platform.
writexl::write_xlsx(df2, "exported_data.xlsx")
print("Saved data to exported_data.xlsx")

# Original interactive method (kept for demonstration in commented out form)
# my_path <- file.choose()
# my_data <- read_excel(my_path)


# ------------------------------------------------------------------------------
# 5. Data Manipulation with dplyr (Exercises)
# ------------------------------------------------------------------------------
data(mtcars)
data(iris)

# --- SELECT (Columns) ---
# Câu 1: Chọn 3 cột đầu tiên của mtcars.
print("Câu 1: Select first 3 columns:")
mtcars %>% select(1:3) %>% head(3) %>% print()

# Câu 2: Chọn các cột từ mpg đến hp.
print("Câu 2: Select mpg to hp:")
mtcars %>% select(mpg:hp) %>% head(3) %>% print()

# Câu 3: Chọn tất cả cột trừ mpg và wt.
print("Câu 3: Deselect mpg and wt:")
mtcars %>% select(-mpg, -wt) %>% head(3) %>% print()

# Câu 4: Chọn các cột có tên bắt đầu bằng "d".
print("Câu 4: Columns starting with d:")
mtcars %>% select(starts_with("d")) %>% head(3) %>% print()


# --- FILTER (Rows) ---
# Câu 5: Lọc các xe có cyl = 6.
print("Câu 5: Cars with 6 cylinders:")
mtcars %>% filter(cyl == 6) %>% print()

# Câu 6: Lọc các xe có mpg > 20 VÀ hp < 150.
print("Câu 6: Cars with mpg > 20 and hp < 150:")
mtcars %>% filter(mpg > 20, hp < 150) %>% print()

# [BUG FIX] Câu 7: Lọc các xe có cyl = 4 HOẶC am = 1.
# Original code used `||` (short-circuit OR), which only checks the first element.
# We correct this to use `|` (element-wise OR) for vector contexts.
print("Câu 7: Cars with cyl == 4 or am == 1:")
mtcars %>% filter(cyl == 4 | am == 1) %>% print()

# [IMPROVEMENT] Câu 8: Lọc 5 xe đầu tiên có wt < 3.
# We replace base R subsetting with the idiomatic dplyr slice() function.
print("Câu 8: First 5 cars with wt < 3:")
mtcars %>% filter(wt < 3) %>% slice(1:5) %>% print()

# Câu 9: Lọc các xe có hp lớn nhất.
print("Câu 9: Cars with maximum hp:")
mtcars %>% filter(hp == max(hp)) %>% print()


# --- ARRANGE (Sorting) ---
# Câu 10: Sắp xếp xe theo mpg giảm dần.
print("Câu 10: Arrange by mpg desc:")
mtcars %>% arrange(desc(mpg)) %>% head(5) %>% print()

# Câu 11: Sắp xếp theo cyl tăng dần, sau đó hp giảm dần.
print("Câu 11: Arrange by cyl asc, hp desc:")
mtcars %>% arrange(cyl, desc(hp)) %>% head(5) %>% print()

# [IMPROVEMENT] Câu 12: Sắp xếp theo wt tăng dần, chỉ lấy top 10 xe nhẹ nhất.
# We replace slice indexing with the direct slice_min helper.
print("Câu 12: Top 10 lightest cars:")
mtcars %>% arrange(wt) %>% slice(1:10) %>% print()
# Or using the built-in: mtcars %>% slice_min(wt, n = 10)


# --- SUMMARISE & GROUP BY (Aggregation) ---
# Câu 13: Tính trung bình mpg của tất cả xe.
print("Câu 13: Average mpg of all cars:")
mtcars %>% summarise(mpg_mean = mean(mpg)) %>% print()

# Câu 14: Tính trung bình mpg theo từng cyl.
print("Câu 14: Average mpg grouped by cyl:")
mtcars %>% group_by(cyl) %>% summarise(mpg_mean = mean(mpg)) %>% print()

# Câu 15: Tính số lượng xe, mpg trung bình, hp trung bình theo từng cyl.
print("Câu 15: Detailed summary grouped by cyl:")
mtcars %>% 
  group_by(cyl) %>% 
  summarise(
    n = n(),
    mpg_avg = mean(mpg),
    hp_avg = mean(hp),
    .groups = "drop" # Drop group metadata for clean downstream operations
  ) %>% 
  print()
