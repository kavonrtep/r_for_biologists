# Reference solution of the module 6 assignment (tasks 3 and 4), run on the restructured project:
# data/raw/wells.csv, data/raw/samples.csv.
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
})

args <- commandArgs(trailingOnly = TRUE)
if (length(args) == 0) args <- c("data/raw/wells.csv", "data/raw/samples.csv", "results")
if (length(args) != 3) {
  stop("Usage: Rscript scripts/copy_number.R wells.csv samples.csv outdir", call. = FALSE)
}
for (file in args[1:2]) {
  if (!file.exists(file)) stop("Input file not found: ", file, call. = FALSE)
}

wells <- read_csv(args[1], show_col_types = FALSE)
samples <- read_csv(args[2], show_col_types = FALSE)
measured <- filter(wells, !is.na(nuclear), nuclear > 0, plastid > 0)
excluded <- nrow(wells) - nrow(measured)
message("Excluded ", excluded, " of ", nrow(wells), " wells (failed or missing).")

joined <- left_join(measured, samples, by = "sample", relationship = "many-to-one")
stopifnot(nrow(joined) == nrow(measured), !anyNA(joined$accession))

per_plant <- joined |>
  mutate(copies = plastid / nuclear) |>
  summarise(copies = mean(copies), wells = n(), .by = c(sample, accession, age_days))
copy_number <- per_plant |>
  summarise(mean_copies = mean(copies), sd_copies = sd(copies), plants = n(),
            .by = c(accession, age_days)) |>
  arrange(accession, age_days)
stopifnot(nrow(copy_number) == 12, all(copy_number$plants == 3))

dir.create(args[3], showWarnings = FALSE, recursive = TRUE)
write_csv(copy_number, file.path(args[3], "copy_number.csv"))
figure <- ggplot(per_plant, aes(age_days, copies)) +
  geom_point() +
  stat_summary(fun = mean, geom = "line") +
  facet_wrap(~ accession, nrow = 1) +
  scale_x_continuous(breaks = c(14, 21, 28)) +
  labs(x = "Leaf age (days)", y = "Plastid genomes per nuclear genome") +
  theme_bw(base_size = 11)
ggsave(file.path(args[3], "copies_by_age.png"), figure, width = 17, height = 7, units = "cm", dpi = 300)
