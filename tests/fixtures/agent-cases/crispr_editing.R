# Reference solution for the crispr-editing assignment (not shipped to students).
read_counts <- function(counts_file = "data/raw/amplicon_counts.csv") {
  counts <- read.csv(counts_file)
  # S09 was counted with ampcount 2.0, which writes indel_reads as a percentage of
  # total_reads (non-integer values; about 46 for a guide whose other samples have
  # thousands of indel reads): convert back to read counts.
  s9 <- counts$sample == "S09"
  counts$indel_reads[s9] <- round(counts$indel_reads[s9] / 100 * counts$total_reads[s9])
  # S11 lane L2: more indel reads than total reads; the two columns were swapped.
  k <- counts$sample == "S11" & counts$lane == "L2"
  counts[k, c("total_reads", "indel_reads")] <- counts[k, c("indel_reads", "total_reads")]
  counts
}

sample_efficiency <- function(counts) {
  counts |>
    dplyr::group_by(sample) |>
    dplyr::summarise(total_reads = sum(total_reads), indel_reads = sum(indel_reads),
                     .groups = "drop") |>
    dplyr::mutate(efficiency = 100 * indel_reads / total_reads)
}

guide_summary <- function(efficiency, samples) {
  efficiency |>
    dplyr::inner_join(samples[, c("sample", "guide")], by = "sample") |>
    dplyr::group_by(guide) |>
    dplyr::summarise(mean_efficiency = mean(efficiency), sd = sd(efficiency),
                     n = dplyr::n(), .groups = "drop") |>
    dplyr::mutate(above_nt = mean_efficiency - mean_efficiency[guide == "NT"])
}
