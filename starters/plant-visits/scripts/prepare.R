# Reshape the visit sheet to one row per plant and visit, and add the habitat.
# Run from the project folder: Rscript --vanilla scripts/prepare.R
# Reads data/raw/heights.tsv and data/raw/habitat.tsv; writes data/derived/plant-visits-long.csv.
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(stringr)
})

heights <- read_tsv("data/heights.tsv", col_types = "cdd")
habitat <- read_tsv("data/raw/habitat.tsv", col_types = "cc")

# The visit sheet uses lower-case plant codes; the habitat sheet upper case.
heights <- mutate(heights, plant = str_to_upper(str_trim(plant)))
habitat <- mutate(habitat, plant = str_to_upper(str_trim(plant)))

visits <- heights |>
  pivot_longer(c(day_0, day_7), names_to = "day", names_prefix = "day_",
               names_transform = as.integer, values_to = "cm") |>
  left_join(habitat, by = "plant", relationship = "many-to-one")

# Every plant has two scheduled visits, and every plant has a habitat.
stopifnot(nrow(visits) == 2 * nrow(heights), !anyNA(visits$habitat))

dir.create("data/derived", recursive = TRUE, showWarnings = FALSE)
write_csv(visits, "data/derived/plant-visits-long.csv", na = "")
message("Wrote data/derived/plant-visits-long.csv: ", nrow(visits), " rows, ",
        sum(!is.na(visits$cm)), " measured heights.")
