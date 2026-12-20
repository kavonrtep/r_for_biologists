# Which genes respond to cold, and do the known markers behave as expected?
# Module 4 assignment. The full tasks are in TASKS.md and on the course website.
#
# Work through the tasks in order, writing your code under each one. A "Hint" line
# is there if you get stuck; try without it first. After every step that can change
# the number of rows, check that number with stopifnot() against what the design
# says it must be. When you have finished, restart R and run
# Rscript --vanilla scripts/cold.R in a terminal: it must run from top to bottom and
# recreate both files in results/.


# Task 1 (manual): read and inspect ------------------------------------------------
# The import is given, so that your time goes on the transformations.
library(readr)
library(dplyr)
library(tidyr)
library(stringr)

array   <- read_csv("data/raw/cold_array.csv")
samples <- read_csv("data/raw/samples.csv")
probes  <- read_csv("data/raw/probe_annotation.csv")

dim(array); dim(samples); dim(probes)
names(array)[1:8]

# In notes.md, write for each file what one row is and how many rows and columns it
# has. Then count the control probes, whose names start with AFFX.
#
# Hint: str_detect() returns TRUE or FALSE for each name; ^ anchors a pattern at the
# start of the string, and sum() counts the TRUE values.


# Task 2 (manual): tidy the signals and calls --------------------------------------
# Remove the control probes. With pivot_longer(), make a long table of signals
# (probe_id, sample, signal) and a long table of calls (probe_id, sample, call),
# with the _call suffix removed from the call table's sample names. Join the two
# with relationship = "one-to-one" and check the row count: 390 probes x 12 samples.
#
# Hint: ends_with("_call") picks the call columns and !ends_with("_call") the signal
# columns; str_remove() with a pattern anchored at the end ($) strips the suffix.


# Task 3 (manual): split the sample names and join the sample sheet ----------------
# Split sample into condition, time and replicate with separate_wider_delim(),
# keeping the original column, and add a numeric time_h (6 or 24). Check with
# anti_join() in both directions that the sample names match samples.csv, join it
# (many-to-one), and remove the sample with a RIN below 7. Note in notes.md which
# sample it was and how many rows remain.
#
# Hint: an anti_join() that returns zero rows is what you want; check it with
# stopifnot(nrow(...) == 0). str_remove() can take the "h" off "24h".


# Task 4 (manual): look at the calls -----------------------------------------------
# A boxplot of the log2 signal by detection call (remove the # once your long table
# exists; change long to its name if you called it something else):
# boxplot(log2(signal) ~ call, data = long)
# In notes.md: what do the calls mean in terms of signal, and why would a fold change
# between two "absent" values be unreliable?
#
# Hint: compare the height of the P, M and A boxes with the background level.


# Task 5 (manual): filter by detection ---------------------------------------------
# Keep a probe if it is called P in at least 2 replicates of at least one condition
# and time. Keep the rows of the selected probes with semi_join(). How many probes
# remain?
#
# Hint: two summaries: first count the P calls per probe, condition and time, then
# per probe ask whether any() of those counts is at least 2.


# Task 6 (manual): fold changes ----------------------------------------------------
# Add log2_signal. Compute the mean log2 signal per probe, condition and time, with
# the number of replicates behind each mean. Put control and cold side by side with
# pivot_wider() and compute log2fc = cold - control; pivot_wider() again to get one
# row per probe with lfc_6 and lfc_24. Classify each probe with case_when() as "up"
# (lfc_24 at least 1), "down" (at most -1) or "unchanged", and count the classes.
#
# Hint: in the second pivot_wider(), names_from = time_h and names_prefix = "lfc_"
# name the columns for you. Check the replicate numbers: three, except two for cold
# at 24 hours.


# Task 7 (manual): join the annotation ---------------------------------------------
# Find the probes with more than one annotation row, decide how to keep exactly one
# row per probe, justify it in notes.md, join with relationship = "one-to-one" and
# check that the number of rows has not changed.
#
# Hint: count(probes, probe_id) shows the duplicates. Group by probe and summarise,
# combining several gene names into one string with str_c(gene, collapse = ";").


# Task 8 (collaborator): check the markers and plot them ---------------------------
# Show the six markers (CBF1, CBF3, COR15A, COR47, KIN1, RD29A) with lfc_6, lfc_24
# and class. Plot lfc_24 against lfc_6 for all kept probes, markers highlighted in
# another colour and labelled with text(), dashed lines at +-1, saved to
# results/markers.png. An assistant may write the plotting code; check that every
# label sits on the right gene. Finally, list the up-regulated genes whose
# description contains "kinase".
#
# Hint: filter(gene %in% c(...)) picks the markers; png() before the plot and
# dev.off() after it write the file.
dir.create("results", showWarnings = FALSE)


# Task 9 (manual): report ----------------------------------------------------------
# Write the final table (probe_id, gene, description, lfc_6, lfc_24, response; one
# row per probe) to results/cold_response.csv. In notes.md, in 150-250 words: the
# number of probes up and down at 24 hours, how the markers behaved, and what would
# have changed with the degraded sample kept (try it, then restore the filter).
#
# Hint: select() and rename() give the columns their final names; write_csv() writes
# the file.
#
# Then restart R, run Rscript --vanilla scripts/cold.R in a terminal, and:
#   git add scripts/cold.R notes.md results
#   git commit -m "Find cold-responsive genes"
#   git push
