# Check that the project is complete before you start.
files <- file.path("data/raw", c("pds3_locus.fa", "pds3_cds.csv",
                                 "background_genome.fa", "guides_tested.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
for (pkg in c("Biostrings", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package ", pkg, " is not installed. In a terminal on the course server, run ",
         "conda activate r-course-bioc", call. = FALSE)
  }
}
suppressPackageStartupMessages(library(Biostrings))
locus <- readDNAStringSet(files[1])
cds <- read.csv(files[2])
background <- readDNAStringSet(files[3])
guides <- read.csv(files[4])
stopifnot(length(locus) == 1, nrow(cds) == 1, nrow(guides) == 3,
          (cds$cds_end - cds$cds_start + 1) %% 3 == 0,
          as.character(subseq(locus[[1]], cds$cds_start, cds$cds_start + 2)) == "ATG",
          all(nchar(guides$protospacer) == 20))
cat("The data are present: ", names(locus), " ", width(locus), " bp, CDS ",
    cds$cds_start, "-", cds$cds_end, ", background ", sum(width(background)), " bp.\n", sep = "")
