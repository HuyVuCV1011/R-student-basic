vec <- c('a','E','F','G','H','I')
vec[2]

vector <- c(1,2,3,4)
foo <- matrix(vector, nrow=2, ncol=2)

matrix(1:9, nrow = 3, ncol = 3, byrow=TRUE)

name <- c('Joe','John','Nancy')
sex <- c('M','M','F')
age <- c(27,26,26)
df <- data.frame(name,sex,age)


df2 <- data.frame(
  name <- c('Joe','John','Nancy'),
  sex <- c('M','M','F'),
  age <- c(27,26,26),
StringsAsFactors = FALSE
)

result <-data.frame(df$age,df$name)
print(result)



# khởi tạo 1 dataframe chứa 3 thông tin khách hàng gồm tên, tuổi, số tiền đã mua
# tần suất mua hàng trên năm, địa chỉ, sdt, nhóm khách hàng


# Cài đặt một lần
install.packages("readxl")

# Load thư viện
library(readxl)

# Đọc file Excel (.xlsx hoặc .xls)
my_data <- read_excel("ten_file.xlsx")

# Đọc sheet cụ thể (sheet thứ 2)
my_data <- read_excel("ten_file.xlsx", sheet = 2)

# Đọc sheet theo tên
my_data <- read_excel("ten_file.xlsx", sheet = "Sheet1")

install.packages("xlsx")
library(xlsx)
help(write.xlsx)
write.xlsx(mydata, "c:/mydata.xlsx")


# R tự mở hộp thoại để bạn chọn file
my_path <- file.choose()
my_data <- read_excel(my_path)
my_data



install.packages("readxl")
library(readxl)

my_path <- file.choose()
df <- read_excel(my_path)

install.packages("dplyr")
library(dplyr)
select(mtcars, mpg, disp)

select(mtcars, mpg:hp)


select(iris, starts_with("Petal"))


filter(mtcars, cyl == 8)
filter(mtcars, cyl < 6)

data(mtcars)
head(mtcars)




#Phần 1: SELECT (Chọn cột) - 4 câu
#Câu 1: Chọn 3 cột đầu tiên của mtcars.
#Câu 2: Chọn các cột từ mpg đến hp (mpg, cyl, disp, hp).

select(mtcars, mpg: hp)

#Câu 3: Chọn tất cả cột trừ mpg và wt.

select(mtcars, -mpg, -wt)

#Câu 4: Chọn các cột có tên bắt đầu bằng "d" (disp, drat).

select(mtcars, starts_with("d"))


#Câu 5: Lọc các xe có cyl = 6.
#Câu 6: Lọc các xe có mpg > 20 VÀ hp < 150.

filter(mtcars, mpg>20, hp < 150)

#Câu 7: Lọc các xe có cyl = 4 HOẶC am = 1 (xe số).

filter(mtcars, cyl == 4 || am == 1)

#Câu 8: Lọc 5 xe đầu tiên có wt < 3.

filter(mtcars, wt<3)[1:5,]

#Câu 9: Lọc các xe có hp lớn nhất (dùng max(mtcars$hp) trước).
filter(mtcars, hp == max(mtcars$hp))


#Câu 10: Sắp xếp xe theo mpg giảm dần.
arrange(mtcars, desc(mpg))
#Câu 11: Sắp xếp theo cyl tăng dần, sau đó hp giảm dần.
arrange(mtcars, cyl, desc(hp))

#Câu 12: Sắp xếp theo wt tăng dần, chỉ lấy top 10 xe nhẹ nhất.
arrange(mtcars, wt)[1:10,]


#Câu 13: Tính trung bình mpg của tất cả xe.
summarise(mtcars,mean(mpg))
#Câu 14: Tính trung bình mpg theo từng cyl (4, 6, 8).
summarise(group_by(mtcars, cyl),mean(mpg))
#Câu 15: Tính số lượng xe, mpg trung bình, hp trung bình theo từng cyl.
summarise(group_by(mtcars, cyl),
          n = n(),
          mpg_avg = mean(mpg),
          hp_avg = mean(hp))