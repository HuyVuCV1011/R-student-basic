# Cài package nếu chưa có
install.packages(c("readr", "dplyr", "stringr", "arules", "arulesViz"))

library(readr)
library(dplyr)
library(stringr)
library(arules)
library(arulesViz)

# 1) Đọc dữ liệu
file_id <- "1azj4H-rDSRzX_jxSMC2t0AsurOfaDEao"
url <- paste0("https://drive.google.com/uc?export=download&id=", file_id)

df <- read.csv(url, stringsAsFactors = FALSE)


# 2) Chuẩn hóa tên cột, xử lý cột không tên
names(df) <- trimws(names(df))


# 5) Giữ lại 2 cột cần cho association rule
basket_df <- df %>%
  select(Order_ID, Item) %>%
  filter(!is.na(Order_ID), !is.na(Item)) %>%
  mutate(
    Order_ID = as.character(Order_ID),
    Item = as.character(Item)
  ) %>%
  distinct()

# 6) Chuyển về list giao dịch: mỗi Order_ID là một giỏ hàng
trans_list <- basket_df %>%
  group_by(Order_ID) %>%
  summarise(items = list(unique(Item)), .groups = "drop") %>%
  pull(items)

# 7) Tạo đối tượng transactions cho arules
trans <- as(trans_list, "transactions")

# Kiểm tra nhanh
summary(trans)
inspect(head(trans, 5))

# 8) Chạy Apriori
rules <- apriori(
  trans,
  parameter = list(supp = 0.01, conf = 0.3, minlen = 2)
)

# 9) Sắp xếp luật theo lift
rules_sorted <- sort(rules, by = "lift", decreasing = TRUE)

# 10) Xem top rules
inspect(head(rules_sorted, 10))

# 11) Vẽ biểu đồ rule
plot(rules_sorted, method = "graph", engine = "htmlwidget")




basket_df <- df %>%
  select(Order_ID, Item, Quantity) %>%
  filter(!is.na(Order_ID), !is.na(Item), Quantity > 0) %>%
  mutate(
    Order_ID = as.character(Order_ID),
    Item = as.character(Item)
  ) %>%
  distinct(Order_ID, Item)

