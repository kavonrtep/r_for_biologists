fold_change <- function(wells, samples, reference = "ACT2", control = "control") {
  wells |>
    left_join(samples, by = "sample") |>
    group_by(sample) |>
    mutate(ref_ct = mean(ct[gene == reference])) |>
    ungroup() |>
    filter(gene != reference) |>
    mutate(dct = ref_ct - ct) |>
    group_by(gene) |>
    mutate(ddct = dct - mean(dct[condition == control])) |>
    ungroup() |>
    mutate(fold = 2^(-ddct))
}
