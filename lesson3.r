x <- 3

library("ggplot2")

ggplot(aes(x = 1:10, y = 1:10), data = data.frame(x = 1:10, y = 1:10)) + labs(title = paste("The value of x is", x))