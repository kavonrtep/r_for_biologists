# Plot the number of variants in each sample, split into EMS-type and other changes.
# Run from the project folder after prepare.R: Rscript --vanilla scripts/figure.R
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
})

variants <- read_csv("data/derived/variants.csv", col_types = "cciccddlcc")
variants <- mutate(variants, change = if_else(ems, "G:C to A:T (EMS)", "other"))

figure <- ggplot(variants, aes(sample, fill = change)) +
  geom_bar(width = 0.6) +
  scale_fill_manual(values = c("G:C to A:T (EMS)" = "#0072B2", other = "#E69F00")) +
  labs(x = NULL, y = "Variants passing the filters", fill = NULL) +
  theme_bw(base_size = 11) +
  theme(legend.position = "top")

dir.create("results", showWarnings = FALSE)
ggsave("results/variants.png", figure, width = 12, height = 8, units = "cm", dpi = 300)
message("Wrote results/variants.png: ", nrow(variants), " variants in ",
        n_distinct(variants$sample), " samples.")
