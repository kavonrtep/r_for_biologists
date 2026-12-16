# Plot every plant's height at both visits, one line per plant, one panel per habitat.
# Run from the project folder after prepare.R: Rscript --vanilla scripts/figure.R
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
})

visits <- read_csv("data/derived/plant-visits-long.csv", col_types = "cidc")
observed <- filter(visits, !is.na(cm))
paired <- observed |> filter(n() == 2, .by = plant)

figure <- ggplot(observed, aes(day, cm)) +
  geom_line(data = paired, aes(group = plant), colour = "grey45") +
  geom_point(size = 2) +
  facet_wrap(~ habitat) +
  scale_x_continuous(breaks = c(0, 7)) +
  labs(x = "Scheduled visit (day)", y = "Plant height (cm)") +
  theme_bw(base_size = 11)

dir.create("results", showWarnings = FALSE)
ggsave("results/plant-visits.png", figure, width = 12, height = 7, units = "cm", dpi = 300)
message("Wrote results/plant-visits.png: ", nrow(observed), " points, ",
        n_distinct(paired$plant), " lines.")
