# Reference solution for the module 5 assignment (nanopore-run). Not shipped to students.
suppressPackageStartupMessages({library(readr); library(dplyr); library(tidyr); library(ggplot2); library(patchwork)})
barcodes <- read_csv("data/raw/barcodes.csv", show_col_types = FALSE)
run_log <- read_csv("data/raw/run_log.csv", show_col_types = FALSE)
stopifnot(inherits(barcodes$reached, "POSIXct"), inherits(run_log$time, "POSIXct"))
methods <- c("CTAB + beads", "column", "CTAB", "quick prep")
barcodes <- barcodes |>
  mutate(method = factor(method, levels = methods),
         hours = as.numeric(difftime(reached, started, units = "hours")))
status_counts <- count(barcodes, method, status)
print(status_counts)
stopifnot(sum(barcodes$status == "reached") == 80, sum(barcodes$status == "not reached") == 13,
          sum(barcodes$status == "failed") == 3)
reached <- filter(barcodes, status == "reached")

dir.create("results", showWarnings = FALSE)
png("results/hours_base.png", width = 1600, height = 1200, res = 200)
boxplot(hours ~ method, data = reached, outline = FALSE, xlab = "", ylab = "Hours to 10x coverage")
stripchart(hours ~ method, data = reached, vertical = TRUE, method = "jitter", pch = 16, add = TRUE)
invisible(dev.off())

slope <- coef(lm(hours ~ n50_kb, data = reached))[["n50_kb"]]
cat("slope", round(slope, 2), "\n")

run_end <- max(run_log$time)
sequenced <- filter(barcodes, status != "failed")
libraries <- count(sequenced, method, name = "libraries")
cumulative <- reached |>
  count(method, reached) |>
  left_join(libraries, by = "method", relationship = "many-to-one") |>
  arrange(method, reached) |>
  mutate(fraction = cumsum(n) / libraries, .by = method)
final <- cumulative |> summarise(final = max(fraction), half = reached[fraction >= 0.5][1], .by = method)
print(final)

long <- run_log |> pivot_longer(c(pores_min, pores_max, pores_mean), names_to = "measure", values_to = "pores")
stopifnot(nrow(long) == 3 * nrow(run_log))

okabe <- setNames(unname(palette.colors(palette = "Okabe-Ito"))[2:5], methods)
xlim <- scale_x_datetime(limits = range(run_log$time), date_breaks = "1 day", date_labels = "%d %b")
pA <- ggplot(run_log, aes(time)) + geom_ribbon(aes(ymin = pores_min, ymax = pores_max), fill = "grey80") +
  geom_line(aes(y = pores_mean)) + xlim + labs(x = NULL, y = "Active pores")
pB <- ggplot(cumulative, aes(reached, fraction, colour = method)) + geom_step() +
  geom_vline(xintercept = run_end, linetype = 2) + xlim + scale_colour_manual(values = okabe) +
  labs(x = NULL, y = "Fraction at 10x", colour = "Extraction")
pC <- ggplot(reached, aes(n50_kb, hours)) + geom_point(aes(colour = method)) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "black") + scale_colour_manual(values = okabe) +
  labs(x = "Read N50 (kb)", y = "Hours to 10x", colour = "Extraction")
ggsave("results/length_time.png", pC, width = 17, height = 10, units = "cm", dpi = 300)
ggsave("results/reached_fraction.png", pB, width = 17, height = 10, units = "cm", dpi = 300)
fig <- (pA / pB / pC) + plot_layout(guides = "collect") + plot_annotation(tag_levels = "A")
ggsave("results/run_figure.pdf", fig, width = 17, height = 20, units = "cm")
ggsave("results/run_figure.png", fig, width = 17, height = 20, units = "cm", dpi = 300)
