# Draft: import the amplicon counts and summarise editing efficiency per guide.
# Written for the course in the style of an agent's first attempt, for the
# route without an agent (TASKS.md). It runs without an error. Review it.

library(dplyr)

counts <- read.csv("data/raw/amplicon_counts.csv")
samples <- read.csv("data/raw/samples.csv")

# Sample S06 is excluded, as noted in samples.csv.
samples <- samples |> filter(sample != "S06")

efficiency <- counts |>
  inner_join(samples, by = "sample") |>
  mutate(efficiency = 100 * indel_reads / total_reads)

summary_table <- efficiency |>
  group_by(guide) |>
  summarise(mean_efficiency = mean(efficiency),
            se = sd(efficiency) / sqrt(n()),
            n = n(),
            .groups = "drop")

dir.create("results", showWarnings = FALSE)
write.csv(summary_table, "results/editing_summary.csv", row.names = FALSE)
print(summary_table)
