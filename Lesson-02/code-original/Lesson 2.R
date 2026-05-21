# if else

#Bài 1. Kiểm tra số chẵn lẻ
#Viết chương trình R nhập (hoặc gán sẵn) một số nguyên x và kiểm tra xem x là số chẵn hay số lẻ, sau đó in ra màn hình thông báo thích hợp.

x <- 17
if (x %% 2 == 0) {
  cat(x, "là số chẵn\n")
} else {
  cat(x, "là số lẻ\n")
}


#Bài 2. Xếp loại học sinh
#Cho điểm số một học sinh (0–100). Hãy dùng câu điều kiện để xếp loại theo quy tắc:
#  >= 90: “Xuất sắc”
#>= 75: “Giỏi”
#>= 60: “Khá”
#>= 50: “Trung bình”
#< 50: “Yếu”
#In ra: “Điểm: … -> Xếp loại: …”.

a = 35
if (a>=90){
  cat("Điểm: ",a,"-> Xếp loại: Xuat sac")
} else if (a>=75){
  cat("Điểm: ",a,"-> Xếp loại: Gioi")
} else if (a>=60){
  cat("Điểm: ",a,"-> Xếp loại: Kha")
} else if (a>=50){
  cat("Điểm: ",a,"-> Xếp loại: Trung binh")
}  else {
  cat("Điểm: ",a,"-> Xếp loại: Yeu")
}


#Bài 3. Tìm số lớn nhất trong 3 số
#Cho ba số a, b, c. Dùng câu điều kiện (không dùng hàm max) để tìm số lớn nhất và in ra màn hình.

a = 42
b = 42
c = 15

if (a>=b && a >=c){
  cat(a,' la so lon nhat')
} else if (b >= a && b >= c){
  cat(b, ' la so lon nhat')
} else{
  cat(c, 'la so lon nhat')
}

#Viết chương trình kiểm tra một năm nam có phải năm nhuận hay không, biết rằng:
#Năm nhuận chia hết cho 4 nhưng không chia hết cho 100, hoặc
#Chia hết cho 400.
#In ra “là năm nhuận” hoặc “không phải năm nhuận”.

nam <- 2024
if ((nam %% 4 == 0 && nam %% 100 != 0) || (nam %% 400 == 0)) {
  cat(nam, "là năm nhuận\n")
} else {
  cat(nam, "không phải năm nhuận\n")
}


#Bài 5. Phân loại nhiệt độ với ifelse()
#Cho vector nhiệt độ nhiet_do, ví dụ: c(28, 36, 33, 40, 25).
#Dùng hàm ifelse() để phân loại:
#  Nhiệt độ >= 35: “Nóng”
#Ngược lại: “Mát”
#In ra vector nhiệt độ và vector phân loại.

nhiet_do <- c(28, 36, 33, 40, 25)
phan_loai <- ifelse(nhiet_do >= 35, "Nóng", "Mát")
cat("Nhiệt độ:", nhiet_do, "\n")
cat("Phân loại:", phan_loai, "\n")

#Bài 6. Dùng switch() in tên ngày trong tuần
#Cho một số nguyên so_ngay từ 1 đến 7.
#Dùng switch() in ra tên tương ứng:
#  1: Thứ Hai, 2: Thứ Ba, 3: Thứ Tư, 4: Thứ Năm, 5: Thứ Sáu, 6: Thứ Bảy, 7: Chủ Nhật.
#Nếu số không thuộc 1–7, in “Không hợp lệ”.

so_ngay <- 3
ten_ngay <- switch(as.character(so_ngay),
                   "1" = "Thứ Hai",
                   "2" = "Thứ Ba",
                   "3" = "Thứ Tư",
                   "4" = "Thứ Năm",
                   "5" = "Thứ Sáu",
                   "6" = "Thứ Bảy",
                   "7" = "Chủ Nhật",
                   "Không hợp lệ"
)
cat("Ngày", so_ngay, "là:", ten_ngay, "\n")


#Bài 7. Tính tiền điện theo bậc thang
#Cho số điện tiêu thụ so_kwh (kWh). Tiền điện tính theo:
#    <= 100: 1.500 đ/kWh
#Từ 101 đến 200: 2.000 đ/kWh cho phần vượt trên 100
#> 200: 2.500 đ/kWh cho phần vượt trên 200
#Dùng câu điều kiện để tính tổng tiền điện và in ra.
so_kwh <- 250
if (so_kwh <= 100) {
  tien <- so_kwh * 1500
} else if (so_kwh <= 200) {
  tien <- 100 * 1500 + (so_kwh - 100) * 2000
} else {
  tien <- 100 * 1500 + 100 * 2000 + (so_kwh - 200) * 2500
}
cat("Số kWh:", so_kwh, "\n")
cat("Tiền điện:", format(tien, big.mark=","), "đồng\n")


#Bài 8. Kiểm tra và phân loại tam giác
#Cho ba cạnh a, b, c.
#Kiểm tra ba cạnh có tạo thành tam giác không (tổng hai cạnh bất kỳ > cạnh còn lại).
#Nếu là tam giác, phân loại:
#Tam giác đều
#Tam giác cân
#Tam giác vuông
#Tam giác thường
#In ra kết quả phù hợp.

a <- 5; b <- 5; c <- 5
if (a + b > c && a + c > b && b + c > a) {
  if (a == b && b == c) {
    loai <- "Tam giác đều"
  } else if (a == b || b == c || a == c) {
    loai <- "Tam giác cân"
  } else if (a^2 + b^2 == c^2 || a^2 + c^2 == b^2 || b^2 + c^2 == a^2) {
    loai <- "Tam giác vuông"
  } else {
    loai <- "Tam giác thường"
  }
  cat("Kết quả:", loai, "\n")
} else {
  cat("Không tạo thành tam giác\n")
}

#Bài 9. Phân loại BMI với ifelse() lồng nhau
#Cho vector BMI, ví dụ: c(16.2, 22.5, 27.1, 31.4).
#Phân loại theo:
#  < 18.5: “Gầy”
#18.5–24.9: “Bình thường”
#25–29.9: “Thừa cân”
#>= 30: “Béo phì”
#Dùng ifelse() (có thể lồng nhau) để phân loại từng phần tử, sau đó in: BMI x -> loại.

bmi <- c(16.2, 22.5, 27.1, 31.4)
phan_loai <- ifelse(bmi < 18.5, "Gầy",
                    ifelse(bmi < 25, "Bình thường",
                           ifelse(bmi < 30, "Thừa cân", "Béo phì")))
for (i in seq_along(bmi)) {
  cat("BMI", bmi[i], "->", phan_loai[i], "\n")
}

#Bài 10. Máy tính đơn giản dùng switch()
#Viết chương trình tạo “máy tính” đơn giản. Cho hai số a, b và biến phep_tinh là một trong: "+", "-", "*", "/".
#Dùng switch() để:
#  Thực hiện phép tính tương ứng
#Nếu chia cho 0 thì báo lỗi “Không chia được cho 0”
#Nếu ký hiệu không hợp lệ thì báo “Phép tính không hợp lệ”
#In kết quả dạng: a ký_hiệu b = kết_quả.

a <- 20; b <- 4; phep_tinh <- "/"
ket_qua <- switch(phep_tinh,
                  "+" = a + b,
                  "-" = a - b,
                  "*" = a * b,
                  "/" = if (b != 0) a / b else stop("Không chia được cho 0"),
                  stop("Phép tính không hợp lệ")
)
cat(a, phep_tinh, b, "=", ket_qua, "\n")


# vong lap for

vec = c(1,2,3,4,5)
sum = 0
for (val in vec){
  sum = sum + val
}
print(sum)


# vong lap
#Bài 1 — Bảng cửu chương số 5

for (i in 1:10) {
  cat("5 x", i, "=", 5 * i, "\n")
}
#Bài 2 — Tổng từ 1 đến n

n <- 10
tong <- 0
for (i in 1:n) {
  tong <- tong + i
}
cat("Tổng 1 đến", n, "là:", tong, "\n")

#Bài 3 — Tam giác sao

for (i in 1:5) {
  for (j in 1:i) {
    cat("*")
  }
  cat("\n")
}

#Bài 4 — Giai thừa (while)

n <- 5
gia_thua <- 1
i <- 1
while (i <= n) {
  gia_thua <- gia_thua * i
  i <- i + 1
}
cat(n, "! =", gia_thua, "\n")

#Bài 5 — Số nguyên tố

so <- 23
nguyen_to <- TRUE
for (i in 2:(so-1)) {
  if (so %% i == 0) {
    nguyen_to <- FALSE
    break
  }
}
if (nguyen_to) {
  cat(so, "là số nguyên tố\n")
} else {
  cat(so, "không phải số nguyên tố\n")
}

#Bài 6 — Đảo ngược vector

vec <- c(1, 2, 3, 4, 5)
dao_nguoc <- c()
for (i in length(vec):1) {
  dao_nguoc <- c(dao_nguoc, vec[i])
}
cat("Vector gốc:", vec, "\n")
cat("Đảo ngược:", dao_nguoc, "\n")

#Bài 7 — Vòng lặp repeat
  
x <- 1
repeat {
  cat(x, "\n")
  if (x >= 5) break
  x <- x + 1
}

#Bài 8 — Trung bình cộng

diem <- c(8, 7, 9, 6, 10)
tong <- 0
for (d in diem) {
  tong <- tong + d
}
trung_binh <- tong / length(diem)
cat("Trung bình:", trung_binh, "\n")

#Bài 9 — Số chẵn (while)

i <- 1
while (i <= 20) {
  if (i %% 2 == 0) {
    cat(i, " ")
  }
  i <- i + 1
}
cat("\n")

#Bài 10 — Lũy thừa

x <- 2; n <- 5
ket_qua <- 1
for (i in 1:n) {
  ket_qua <- ket_qua * x
}
cat(x, "^", n, "=", ket_qua, "\n")

#Bài 11 — Vòng lặp data frame

sinh_vien <- data.frame(
  ten = c("An", "Bình", "Cúc"),
  diem = c(8.5, 7.0, 9.2)
)
for (i in 1:nrow(sinh_vien)) {
  cat("SV", sinh_vien$ten[i], ": ", sinh_vien$diem[i], "\n")
}

#Bài 12 — Tìm số lớn nhất

arr <- c(4, 8, 2, 10, 5)
max_val <- arr[1]
for (val in arr) {
  if (val > max_val) {
    max_val <- val
  }
}
cat("Số lớn nhất:", max_val, "\n")


# vong lap va if else

# Bài 1. In số chẵn từ 1 đến 20
# Dùng vòng lặp for in tất cả số chẵn từ 1 đến 20.

for (i in 1:20){
  if (i %% 2 == 0){
    cat(i," ")
  }
}


# Bài 2. Đếm số lẻ từ 1 đến 50
# Dùng vòng lặp while đếm và in số lượng số lẻ từ 1 đến 50.

dem <- 0 
i <- 1
while (i<=50){
  if (i %% 2 != 0){
    dem <- dem + 1
  }
  i <- i + 1
}
cat('Ta co so luong so le la: ',dem)

# Bài 3. Tính tổng số chẵn từ 1 đến 100
# Dùng vòng lặp tính và in tổng tất cả số chẵn từ 1 đến 100.

tong <- 0
for (i in 1:100){
  if (i %% 2 == 0){
    tong <- tong+ i
  }
}
cat("Ting so chan la: ",tong)

# Bài 4. In số chia hết cho 3 từ 1 đến 30
# Dùng vòng lặp for in các số từ 1 đến 30 chia hết cho 3.

for (i in 1:30){
  if (i %% 3 == 0){
    cat(i," ")
  }
}

# dung while

i <- 1
while (i <= 30){
  cat(i," ")
  i <- i + 1
}

# Bài 5. Đếm số lớn hơn 5 trong vector
# Cho vec <- c(3, 7, 2, 8, 4, 9, 1). Dùng vòng lặp đếm số phần tử lớn hơn 5.

vec <- c(3, 7, 2, 8, 4, 9, 1)
dem <- 0
for (x in vec){
  if (x > 5){
    dem <- dem + 1
  }
}
cat("So lon hon 5:",dem)

# Bài 6. Phân loại điểm học sinh
# Cho vector diem <- c(8, 6, 9, 4, 7, 3). 
# Dùng vòng lặp in từng điểm và xếp loại (Đạt: ≥5, Không đạt: <5).

diem <- c(8, 6, 9, 4, 7, 3)
for (d in diem){
  if (d >= 5){
    cat(d, "- Dat\n")
  } else {
    cat(d,"- Khong dat\n")
  }
}


# Bài 7. Tìm số đầu tiên chia hết cho 5
# Dùng vòng lặp while tìm số đầu tiên >10 chia hết cho 5 và in ra.

i <- 11
while (TRUE){
  if(i %% 5 == 0){
    cat("so dau tien:",i)
    break
  }
  i <- i + 1
}

# Bài 8. In bảng cửu chương có màu
# Dùng vòng lặp in bảng cửu chương số 6, các số chẵn tô đậm (dùng **).

for (i in 1:10){
  ket_qua <- 6 * i
  cat("6 x",i,"=",ket_qua,"\n")
}

# Bài 9. Đếm số nguyên tố từ 2 đến 20
# Dùng vòng lặp kiểm tra và đếm số nguyên tố từ 2 đến 20.
dem <- 0
for (n in 2:20){
  nguyen_to <- TRUE
  for (i in 2:(n-1)){
    if (n %% i == 0){
      nguyen_to <- FALSE
      break
    }
  }
  if (nguyen_to){
    dem <- dem + 1
    cat(n," ")
  }
}
cat ("\n Tong so nguyen to",dem)



# Cho vector diem <- c(9, 7, 8, 6, 10). 
# Dùng vòng lặp xếp hạng: Hạng 1 (≥9), Hạng 2 (≥7), Hạng 3 (<7).
diem <- c(9, 7, 8, 6, 10)
for (d in diem){
  if (d >= 9){
    cat(d," - Hang 1\n")
  } else if (d >= 7){
    cat(d," - Hang 2\n")
  } else {
    cat(d," - Hang 3\n")
  }
}