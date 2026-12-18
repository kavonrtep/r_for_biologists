suppressPackageStartupMessages(library(dplyr))
source("R/editing.R")
toy <- data.frame(sample = "T1", lane = c("L1", "L2"),
                  total_reads = c(1000, 3000), indel_reads = c(600, 1200))
stopifnot("toy sample: 1800 of 4000 reads" = isTRUE(all.equal(sample_efficiency(toy)$efficiency, 45)))

counts <- read_counts()
stopifnot(
  "counts are whole numbers" = all(counts$total_reads %% 1 == 0, counts$indel_reads %% 1 == 0),
  "counts are not negative" = all(counts$total_reads >= 0, counts$indel_reads >= 0),
  "indel reads never exceed total reads" = all(counts$indel_reads <= counts$total_reads),
  "23 lanes from 12 samples, one lane excluded" = nrow(counts) == 23 && length(unique(counts$sample)) == 12
)
res <- guide_summary(sample_efficiency(counts), read.csv("data/raw/samples.csv"))
stopifnot("4 guides with 3 transfections each" = nrow(res) == 4 && all(res$n == 3))
print(as.data.frame(res |> mutate(across(where(is.double), \(x) round(x, 1)))))
cat("All tests passed.\n")
