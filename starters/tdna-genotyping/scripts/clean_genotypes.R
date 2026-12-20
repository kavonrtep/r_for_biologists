# Which T-DNA alleles of ESS1 give homozygous plants?
# Module 2 assignment. The full tasks are in TASKS.md and on the course website.
#
# Work through the tasks in order, writing your code under each one. A "Hint" line
# is there if you get stuck; try without it first. Never edit the files in data/raw/:
# every fix happens here, in code. When you have finished, restart R and run the
# whole script from the top (or Rscript --vanilla scripts/clean_genotypes.R in a
# terminal): it must recreate every file in data/derived/ and results/.


# Task 1 (manual): look before importing -------------------------------------------
# Print the first lines of data/raw/families.tsv and data/raw/pcr_scores.csv. In
# notes.md, write for each file: the separator, whether there is a header, which
# lines to skip, how missing values are written, and which columns must stay text.
#
# Hint: readLines(file, n = 10) shows the file as it is on disk, before R guesses
# anything. Compare what you see with data/README.md.


# Task 2 (manual): import ----------------------------------------------------------
# Read both files with every relevant setting stated, then check each with str():
# family identifiers must be text and counts must be numbers. Call the tables
# families and scores.
#
# Hint: read.delim() and read.csv() take skip, na.strings and colClasses. If a count
# column comes out as chr, unique() on it shows the value that caused it.


# Task 3 (manual): check and fix the identifiers -----------------------------------
# Family identifiers are two-character text, "01" to "12". Tabulate the alleles in
# the family table, find duplicated families in the scores, and compare the family
# identifiers of the two files with setdiff() in both directions (and nchar()).
# Fix each problem in code, with a comment saying what was wrong and why the fix is
# right; follow data/README.md where it says how. Finish with stopifnot() checks
# that both tables have 12 unique, matching family identifiers.
#
# Hint: table(), duplicated(), setdiff() and nchar() find the problems; you should
# find more than one. The hints on the assignment page cover lost leading zeros and
# keeping the later of two rows.


# Task 4 (manual): combine and calculate -------------------------------------------
# Add the allele and the number genotyped to the scores table. Once both tables
# share family identifiers, match() finds each family's row in the family table
# (remove the # from these two lines when your tables are ready):
# row <- match(scores$family_id, families$family_id)
# scores$allele <- families$allele[row]
#
# Then: make allele a factor with the levels ess1-1, ess1-2, ess1-3; check with
# stopifnot() that wt + het + hom equals the number genotyped in every scored
# family; calculate the percentage of each genotype class in each family; and store
# the mean percentage for each allele and class in a matrix with alleles as rows and
# the classes wt, het, hom as columns. Print it rounded to one decimal.
#
# Hint: the family that was not scored has NA counts, so leave it out of the sum
# check and use na.rm = TRUE in the means. colMeans() gives one allele's row.


# Task 5 (manual): write the results -----------------------------------------------
dir.create("data/derived", showWarnings = FALSE)
dir.create("results", showWarnings = FALSE)
# Write the per-family table to data/derived/genotypes_clean.tsv (tab-separated, no
# row names) and to data/derived/genotypes_clean.rds. Read both back and check with
# stopifnot() that the family identifiers survived unchanged. Write the matrix of
# means to results/segregation.csv, keeping its row names.
#
# Hint: reading the TSV back has the same trap as Task 2: what does R make of "01"
# unless you tell it otherwise?


# Task 6 (tutor): interpret --------------------------------------------------------
# Not in this script: in notes.md, in 150-250 words, say which families you changed
# or excluded and why, which alleles give homozygous plants and what that suggests,
# and one limitation of this experiment.


# Task 7 (manual): rerun, commit and push ------------------------------------------
# Restart R, run this script from the top, then in a terminal:
#   git add scripts/clean_genotypes.R notes.md data/derived results
#   git commit -m "Import, clean and summarise PCR genotypes"
#   git push
