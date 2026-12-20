# Which DNA extraction gives the best nanopore libraries?
# Module 5 assignment. The full tasks are in TASKS.md and on the course website.
#
# Work through the tasks in order, writing your code under each one. A "Hint" line
# is there if you get stuck; try without it first. Every figure is written to
# results/ by this script, never saved by hand from the Plots pane. When you have
# finished, restart R and run Rscript --vanilla scripts/nanopore.R in a terminal: it
# must run from top to bottom and recreate every figure.
# Required: tasks 1-4 and 8. Tasks 5-7 are optional.

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
# library(patchwork)   # only for the optional task 7

dir.create("results", showWarnings = FALSE)


# Task 1 (manual): read and check ------------------------------------------------
# Read data/raw/barcodes.csv and data/raw/run_log.csv with read_csv(), and check
# that started, reached and time are date-times ("POSIXct"). Put the methods in the
# order CTAB + beads, column, CTAB, quick prep. Add a column hours, the time from
# the start of the run to 10x coverage; inside mutate(), the assignment page gives:
#   hours = as.numeric(difftime(reached, started, units = "hours"))
# Count the barcodes per method and status, and check the totals of reached, not
# reached and failed with stopifnot().
#
# Hint: a factor with levels = c(...) fixes the order of the methods in every
# figure; count() with two columns gives one row per combination.


# Task 2 (manual): base graphics ---------------------------------------------------
# For the barcodes that reached 10x: a histogram of hours with about 30 bins
# (describe its shape in notes.md), then a box plot of hours by method with every
# barcode on top as a jittered strip chart, with axis titles.
#
# Hint: hist() takes breaks; boxplot(hours ~ method, data = ...) draws the boxes,
# and stripchart() with the same formula, method = "jitter", vertical = TRUE and
# add = TRUE puts the points on top.

png("results/hours_base.png", width = 1600, height = 1200, res = 200)
# your boxplot() and stripchart() calls here
dev.off()


# Task 3 (manual): read length and time -------------------------------------------
# With ggplot2, plot hours against n50_kb, one point per barcode, coloured by
# method, with one straight trend line for all barcodes: geom_smooth(method = "lm").
# Save it with
#   ggsave("results/length_time.png", plot, width = 17, height = 10, units = "cm",
#          dpi = 300)
# where plot is the name you gave it. Give the slope in notes.md, from
# coef(lm(hours ~ n50_kb, data = ...)).
#
# Hint: if you get four lines instead of one, look at where the colour is mapped.


# Task 4 (manual): the libraries that did not reach 10x ----------------------------
# For each method, the fraction of sequenced libraries that had reached 10x by each
# time: keep the barcodes that did not fail, count those that reached 10x at each
# time per method, join the number of sequenced libraries per method (state the
# relationship), sort, and compute fraction = cumsum(n) / libraries within each
# method. Plot it with geom_step() and a dashed vertical line at the end of the
# run, and save it as results/reached_fraction.png at the same size as task 3.
#
# Hint: count(method, reached) on the barcodes that reached 10x gives n;
# count(method, name = "libraries") on the sequenced ones gives the denominators.
# Without arrange() first, cumsum() adds up in the wrong order.


# Task 5 (manual, optional): pores -------------------------------------------------
# Plot the active pores over the run (a) as three coloured lines from a long table
# made with pivot_longer() (check its row count) and (b) as a grey band from
# pores_min to pores_max with pores_mean as a line on top. Label the time axis by
# day with scale_x_datetime(date_breaks = "1 day", date_labels = "%d %b").
#
# Hint: the long table should have three rows for every hour of the run.


# Task 6 (collaborator, optional): one look for all panels ------------------------
# A colour-blind-safe palette with the same named colour for each method in every
# panel (scale_colour_manual() with a named vector), one theme for all panels, and
# axis titles with units. An assistant may write this code; check that each method
# keeps its colour.
#
# Hint: palette.colors(palette = "Okabe-Ito") gives the Okabe-Ito colours;
# setNames() names them by method.


# Task 7 (collaborator, optional): combine and save --------------------------------
# Combine the pore band (A), the cumulative fraction (B) and the read-length panel
# (C) with patchwork, tagged and with collected legends, panels A and B on the same
# time range. Save to results/run_figure.pdf and results/run_figure.png (300 dpi),
# 17 cm wide and about 20 cm high. Remove the # from library(patchwork) at the top.
#
# Hint: plot_annotation(tag_levels = "A") adds the tags; two legends that will not
# merge differ somewhere, often in their title.


# Task 8 (manual): report --------------------------------------------------------
# Not in this script: in notes.md, a figure caption and 150-250 words on the speed
# of each method, read length, the libraries that never reached 10x, and which
# method you would use next. Then restart R, run Rscript --vanilla
# scripts/nanopore.R in a terminal, fix anything that fails, and:
#   git add scripts/nanopore.R notes.md results
#   git commit -m "Compare extraction methods in figures"
#   git push
