# Đọc dữ liệu
df <- read.csv(file.choose())

# Xử lý encoding data trường hợp chỉ có 2 giá trị
df$sex <- as.factor(df$sex)
# chon 1 trong 2 cach
# df$sex <- factor(df$sex, levels = c("M","F"), labels = c ("Male","Female"))

set.seed(1)
# Chia train test tỉ lệ 7/3
n <- nrow(df)
train_index <- sample(1:n, size = 0.7 * n)

print(train_index)

train_data = df[train_index, ]
test_data = df[-train_index, ]

# xây model
model_lin <- lm(weight ~ height + age + sex, data = train_data)

summary(model_lin)

test_data$pred_weight <- predict(model_lin, newdata = test_data)

# Evaluate model
mae <- function(a, b){
  mean(abs(a-b))
}

mape <- function(a, b){
  mean(abs(a-b)/a)
}

rmse <- function(a, b){
  sqrt(mean((a-b)^2))
}

mae(test_data$weight, test_data$pred_weight)
mape(test_data$weight, test_data$pred_weight)
rmse(test_data$weight, test_data$pred_weight)




data <- read.csv(file.choose())

print(head(data))

set.seed(123)
n <- nrow(data)

train_index <- sample(1:n, size = 0.7 * n)

print(train_index)

train_data = data[train_index, ]
test_data = data[-train_index, ]

# chay mo hinh

# model 1
model_1 <- lm(y ~ x1 + x2 + x3 + x4 + x5 + x6 + x7, data = train_data)

print(summary(model_1))

# model 2

library(MASS)
model_2 <- step(model_1, direction = "both", trace = FALSE)

summary(model_2)
test_data$pred_y <- predict(model_2, newdata = test_data)

# Evaluate model
mae <- function(a, b){
  mean(abs(a-b))
}

mape <- function(a, b){
  mean(abs(a-b)/a)
}

rmse <- function(a, b){
  sqrt(mean((a-b)^2))
}

mae(test_data$y, test_data$pred_y)
mape(test_data$y, test_data$pred_y)
rmse(test_data$y, test_data$pred_y)
