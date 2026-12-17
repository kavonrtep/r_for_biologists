fold_change <- function(wells, samples, reference = "ACT2", control = "control") {
  wells |>
    group_by(sample, gene) |>
    summarise(ct = mean(ct), .groups = "drop") |>
    left_join(samples, by = "sample") |>
    group_by(sample) |>
    mutate(dct = ct - ct[gene == reference]) |>
    ungroup() |>
    filter(gene != reference) |>
    group_by(gene) |>
    mutate(ddct = dct - mean(dct[condition == control])) |>
    ungroup() |>
    mutate(fold = 2^(-ddct))
}
