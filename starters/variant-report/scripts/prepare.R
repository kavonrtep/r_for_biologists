# Filter the variant calls, mark the EMS-type changes and add the line of each sample.
# Run from the project folder: Rscript --vanilla scripts/prepare.R
# Reads data/raw/calls.tsv and data/raw/samples.tsv; writes data/derived/variants.csv.
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(stringr)
})

calls <- read_tsv("data/calls.tsv", col_types = "cciccdd")
samples <- read_tsv("data/raw/samples.tsv", col_types = "ccc")

# The caller writes lower-case sample codes; the sample sheet upper case.
calls <- mutate(calls, sample = str_to_upper(str_trim(sample)))
samples <- mutate(samples, sample = str_to_upper(str_trim(sample)))

# Keep calls with quality of at least 30 and at least 10 reads. EMS changes G to A
# (C to T on the other strand).
variants <- calls |>
  filter(qual >= 30, depth >= 10) |>
  mutate(ems = (ref == "G" & alt == "A") | (ref == "C" & alt == "T")) |>
  left_join(samples, by = "sample", relationship = "many-to-one")

# Every call belongs to a sample in the sheet, and no call appears twice.
stopifnot(!anyNA(variants$line), !anyDuplicated(variants[c("sample", "chrom", "pos")]))

dir.create("data/derived", recursive = TRUE, showWarnings = FALSE)
write_csv(variants, "data/derived/variants.csv")
message("Wrote data/derived/variants.csv: ", nrow(variants), " of ", nrow(calls),
        " calls passed the filters.")
