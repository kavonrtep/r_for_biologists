check_example <- function() {
  work <- tempfile("plant count check ")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE))
  counts_file <- "data/counts.tsv"
  samples_file <- "data/samples.tsv"
  run <- function(samples, output) {
    args <- shQuote(c("--vanilla", "analyse.R", counts_file, samples, output))
    suppressWarnings(system2("Rscript", args, stdout = TRUE, stderr = TRUE))
  }
  read_results <- function(samples, filename) {
    output <- file.path(work, filename)
    log <- run(samples, output)
    if (!is.null(attr(log, "status"))) stop(paste(log, collapse = "\n"))
    read.csv(output, row.names = "feature")
  }
  results <- read_results(samples_file, "results.csv")
  features <- read.delim(counts_file)$feature
  stopifnot(identical(rownames(results), features),
            results["F001", "log2FoldChange"] > 1,
            results["F004", "log2FoldChange"] < -1,
            is.na(results["F121", "padj"]),
            isTRUE(all.equal(results$padj, p.adjust(results$pvalue, method = "BH"))))

  samples <- read.delim(samples_file)
  reordered <- file.path(work, "reordered.tsv")
  write.table(samples[nrow(samples):1L, ], reordered, sep = "\t", row.names = FALSE)
  stopifnot(isTRUE(all.equal(results, read_results(reordered, "reordered.csv"))))

  samples$sample[1] <- "unknown"
  mismatched <- file.path(work, "mismatched.tsv")
  write.table(samples, mismatched, sep = "\t", row.names = FALSE)
  output <- file.path(work, "unexpected.csv")
  log <- run(mismatched, output)
  stopifnot(identical(attr(log, "status"), 1L), !file.exists(output),
            any(grepl("must identify the same samples", log, fixed = TRUE)))
}

check_example()
