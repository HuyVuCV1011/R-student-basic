df1 <- data.frame (
  item1 = c(22,42,44,52,45,37),
  item2 = c(52,33,8,47,43,32),
  item3 = c(16,24,19,18,34,39)
)

# H0: mean sales của 3 món bằng nhau
# H1: có ít nhất 1 món có mean sales khác

alpha <- 0.05

# chuyển dạng vector
r <- c(t(as.matrix(df1)))

# tạo factor cho nhóm
f <- c("Item1","Item2","Item3")
k <- 3
n <- 6
tm <- gl(k, 1 ,n*k ,labels = f)

av <- aov(r ~ tm)

result <- summary(av)
print(result)

# Lấy p-value
p_value <- result[[1]][["Pr(>F)"]][1]
cat("p_value =",p_value,"\n")

# Ket luan
if(p_value < alpha){
  cat("Bac bo H0: Mean sales volumn cuar cac menu item khong bang nhau")
} else{
  cat("Khong bac bo H0: Chua du bang chung de ket luan mean sales volumn cuar cac menu item khac nhau")
}


tbl <- matrix(c(
  9,10,7,
  11,9,31,
  12,8,3
), nrow = 3, byrow = TRUE)

alpha <- 0.05
rownames(tbl) <- c("Excellent","Good","Poor")
colnames(tbl) <- c("Low","Medium","High")
print(tbl)

# H0: service quality độc lập với salary
# H1: service quality phụ thuộc vào salary
result <- chisq.test(tbl)
print(result)
p_value_tbl <- result$p.value

if (p_value_tbl < alpha){
  cat("Ket luan: Bac bo H0. Chat luong phuc vu phu thuoc vao muc luong nhan vien")
} else {
  cat("Ket luan: Khong bac bo H0. Chua du bang chung de ket luan 2 ben co lien he")
}