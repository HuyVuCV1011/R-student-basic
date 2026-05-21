install.packages("dplyr")
library(dplyr)

mtcars


counts <- table(mtcars$gear)
barplot(counts)

counts <- table(mtcars$carb)
barplot(counts)

#horizontal bar chart
barplot(counts, horiz=TRUE)


counts <- table(mtcars$carb)
barplot(counts,
        main="Simple Bar Plot",
        xlab="Improvement",
        ylab="Frequency",
        legend=rownames(counts),
        col=c("red", "#de9f18", "green","blue")
        
)



counts <- table(mtcars$vs,
                mtcars$gear)
barplot(counts,
        main="Car Distribution by Gears and VS",
        xlab="Number of Gears",
        col=c("#de9f18","cornflowerblue"),
        legend = rownames(counts))



counts <- table(mtcars$vs,
                mtcars$gear)
barplot(counts,
        main="Car Distribution by Gears and VS",
        xlab="Number of Gears",
        col=c("grey","cornflowerblue"),
        legend = rownames(counts),
        beside=TRUE)



slices <- c(10, 12,4, 16, 8)
lbls <- c("US", "UK",
          "Australia", "Germany",
          "France")

pie( slices, labels = lbls,
     main="Simple Pie Chart")



slices <- c(10, 12,4, 16, 8)
pct <- round(slices/sum(slices)*100)
lbls <- paste(c("US", "UK",
                "Australia",
                "Germany", "France"), " ", pct, "%", sep="")
pie(slices, labels=lbls,
    col=rainbow(5),main="Pie Chart with Percentages")



mtcars$mpg #miles per gallon data
hist(mtcars$mpg)


hist(mtcars$mpg, breaks=10, col = "darkgreen")


density_data <- density(mtcars$mpg)
plot(density_data)

density_data <-density(mtcars$mpg)
plot(density_data, main="Kernel Density of Miles Per Gallon")
polygon(density_data,
        col="skyblue", border="black")


weight <- c(2.5, 2.8, 3.2, 4.8, 5.1,
            5.9, 6.8, 7.1, 7.8,8.1)
months <- c(0,1,2,3,4,5,6,7,8,9)
plot(months,
     weight, type = "b", col = "red",
     main="Baby Weight Chart")


airquality
boxplot(airquality$Ozone,
        main="Mean Ozone in parts per
billion at Roosevelt Island",
        xlab="Parts Per Billion",
        ylab="Ozone",
        horizontal=TRUE)



install.packages("ggplot2")
library("ggplot2")



airquality$Month <-factor(airquality$Month, labels = c("May", "Jun", "Jul", "Aug","Sep"))
ggplot(airquality, aes(x = Month, y = Ozone)) + 
  geom_boxplot(fill = "blue", colour = "black")+ 
  scale_y_continuous(name = "Mean ozone in\nparts per billion", breaks = seq(0, 175, 25), limits=c(0, 175))+ 
  scale_x_discrete(name = "Month") +
  ggtitle("Boxplot of mean ozone by month")