# Reference solution for the crispr-editing assignment (not shipped to students).
read_counts <- function(counts_file = "data/raw/amplicon_counts.csv") {
  counts <- read.csv(counts_file)
  # S09 was counted with ampcount 2.0, which writes indel_reads as a percentage of
  # total_reads (non-integer values; about 46 for a guide whose other samples have
  # thousands of indel reads): convert back to read counts.
  s9 <- counts$sample == "S09"
  counts$indel_reads[s9] <- round(counts$indel_reads[s9] / 100 * counts$total_reads[s9])
  # S11 lane L2: more indel reads than total reads, which the pipeline cannot
  # produce. The release notes say such values come from manual editing of an
  # export and that the facility cannot supply the original, so there is nothing
  # to justify a repair: drop the lane and report it. Lane L1 of S11 remains, so
  # the sample is kept; swapping the two columns would fit lane L1 well, but a
  # hypothesis that fits is not a record of what the value was.
  bad <- counts$indel_reads > counts$total_reads
  counts <- counts[!bad, , drop = FALSE]
  attr(counts, "excluded_lanes") <- sum(bad)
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
