# Check that the project is complete before you start.
for (pkg in c("DESeq2", "ggplot2", "pheatmap")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package ", pkg, " is not installed. On the course server, run conda activate r-course-bioc first.",
         call. = FALSE)
  }
}
files <- file.path("data", c("counts.csv", "samples.csv", "genes.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
counts <- read.csv(files[1])
samples <- read.csv(files[2])
genes <- read.csv(files[3])
stopifnot(ncol(counts) == nrow(samples) + 1, setequal(names(counts)[-1], samples$run),
          nrow(counts) == nrow(genes))
cat("The data are present:", nrow(counts), "genes,", nrow(samples), "samples.\n")
