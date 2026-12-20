# When does each culture cross OD600 = 0.20?
# Module 1 assignment. The full tasks are in TASKS.md and on the course website.
#
# Work through the tasks in order, writing your code under each one. A "Hint" line
# is there if you get stuck; try without it first. When you have finished, restart
# R and run the whole script from the top (or Rscript --vanilla scripts/curves.R in
# a terminal): it must recreate growth.png and print the same times.

if (!file.exists("data/growth.tsv")) {
  stop("R cannot see data/growth.tsv from ", getwd(), ". Open the 01-growth folder ",
       "itself in Positron (File > Open Folder), then run the script again.")
}
growth <- read.delim("data/growth.tsv")
minutes_a <- growth$minutes[growth$replicate == "A"]
od_a      <- growth$od600[growth$replicate == "A"]
minutes_b <- growth$minutes[growth$replicate == "B"]
od_b      <- growth$od600[growth$replicate == "B"]

# Check that each pair has the same length and that the times increase.


# Task 1 (manual): the first crossing of each culture ---------------------------
# For each culture:
# 1. Look at the readings and predict the first time at which the OD is strictly
#    above 0.20. Write your predictions here:
#    Culture A:
#    Culture B:
# 2. Compute that time with indexing, and the sampling time just before it.
# 3. Print both values and compare them with your predictions.
#
# Hint: od_a > 0.20 is a logical vector, one TRUE or FALSE per reading. Use it, or
# which() of it, to index minutes_a; the first element of the result is the answer.


# Task 2 (manual): plot both curves ----------------------------------------------
# Draw both cultures on one plot, with axis labels and units, distinguishable lines
# or symbols, a legend, and a dashed horizontal line at the threshold. Check that
# each curve has four points.
#
# Hint: plot() draws culture A (type = "b" gives points and lines); lines() adds B;
# abline(h = 0.20, lty = 2) draws the threshold; legend() names the two cultures.

png("growth.png", width = 1600, height = 1200, res = 200)
# your plot(), lines(), abline() and legend() calls here
dev.off()


# Task 3 (tutor): interpretation.md -----------------------------------------------
# Not in this script: write interpretation.md (100-200 words) with each culture's
# crossing interval, what the 30-minute sampling leaves uncertain, and whether the
# eight measurements are eight independent observations.


# Task 4 (manual): rerun, commit and push ----------------------------------------
# Restart R, run this script from the top, then in a terminal:
#   git add scripts/curves.R growth.png interpretation.md
#   git commit -m "Find threshold crossings and plot both cultures"
#   git push
