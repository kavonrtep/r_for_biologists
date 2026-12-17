# Reference solution for the module 2 assignment (tdna-genotyping). Not shipped to students.
families <- read.delim("data/raw/families.tsv", colClasses = c(family_id = "character"))
scores <- read.csv("data/raw/pcr_scores.csv", skip = 3, na.strings = "-")
str(families); str(scores)

# One family ID has a trailing space ("11 ")
families$family_id <- trimws(families$family_id)
# Family 02 is ess1-1 (exon 2 insertion, like 01, 03 and 04); the allele name was mistyped
families$allele[families$allele == "ess1_1"] <- "ess1-1"
# The spreadsheet stored the family as a number: rebuild the two-character IDs
scores$family_id <- sprintf("%02d", as.integer(scores$family))
# Family 03 was scored twice; the later row is the repeated PCR (data/README.md)
scores <- scores[!duplicated(scores$family_id, fromLast = TRUE), ]

stopifnot(nrow(families) == 12, !anyDuplicated(families$family_id),
          nrow(scores) == 12, !anyDuplicated(scores$family_id),
          setequal(families$family_id, scores$family_id))

row <- match(scores$family_id, families$family_id)
scores$allele <- factor(families$allele[row], levels = c("ess1-1", "ess1-2", "ess1-3"))
scores$genotyped <- families$genotyped[row]
scored <- !is.na(scores$wt)
stopifnot(all(scores$wt[scored] + scores$het[scored] + scores$hom[scored] == scores$genotyped[scored]))

scores$wt_pct  <- 100 * scores$wt  / scores$genotyped
scores$het_pct <- 100 * scores$het / scores$genotyped
scores$hom_pct <- 100 * scores$hom / scores$genotyped
cols <- c("wt_pct", "het_pct", "hom_pct")
segregation <- rbind(
  "ess1-1" = colMeans(scores[scores$allele == "ess1-1", cols], na.rm = TRUE),
  "ess1-2" = colMeans(scores[scores$allele == "ess1-2", cols], na.rm = TRUE),
  "ess1-3" = colMeans(scores[scores$allele == "ess1-3", cols], na.rm = TRUE))
colnames(segregation) <- c("wt", "het", "hom")
print(round(segregation, 1))

dir.create("data/derived", showWarnings = FALSE)
dir.create("results", showWarnings = FALSE)
clean <- scores[, c("family_id", "allele", "genotyped", "wt", "het", "hom", "note")]
write.table(clean, "data/derived/genotypes_clean.tsv", sep = "\t", row.names = FALSE, quote = FALSE)
saveRDS(clean, "data/derived/genotypes_clean.rds")
back <- read.delim("data/derived/genotypes_clean.tsv", colClasses = c(family_id = "character"))
stopifnot(identical(back$family_id, clean$family_id), identical(readRDS("data/derived/genotypes_clean.rds"), clean))
write.csv(segregation, "results/segregation.csv")
