# ddPCR plastid copy number - leaf age series 2026
# Jana, last change 14.6.
setwd("C:/Users/jana/Documents/ddPCR plastid/copies")
rm(list = ls())

library(dplyr)
library(ggplot2)

wells <- read.csv("wells.csv")
samples <- read.csv("samples.csv")
d <- merge(wells, samples)

# remove failed wells
d <- d[d$nuclear > 0, ]
d$copies <- d$plastid / d$nuclear

res <- d %>%
  group_by(accession, age_days) %>%
  summarise(mean_copies = mean(copies), n = n())
res
write.csv(res, "summary.csv")

png("plot.png")
ggplot(d, aes(age_days, copies, colour = accession)) + geom_point() + geom_smooth(method = "lm")
dev.off()

save.image("analysis.RData")
