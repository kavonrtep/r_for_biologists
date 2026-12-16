# SPAD analysis - nitrogen trial 2026
# Jana, last change 14.6.
setwd("C:/Users/jana/Documents/nitrogen trial/spad")
rm(list = ls())

library(dplyr)
library(ggplot2)

spad <- read.csv("spad_readings.csv")
plots <- read.csv("plots.csv")
d <- merge(spad, plots)

# remove bad readings
d <- d[d$spad > 0, ]

res <- d %>%
  group_by(line, nitrogen) %>%
  summarise(mean_spad = mean(spad), n = n())
res
write.csv(res, "summary.csv")

png("plot.png")
ggplot(d, aes(nitrogen, spad, colour = line)) + geom_point() + geom_smooth(method = "lm")
dev.off()

save.image("analysis.RData")
