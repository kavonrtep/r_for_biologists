check_comparison <- function() {
  work <- tempfile("assembly comparison ")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE))
  input <- "data/assemblies.tsv"

  run <- function(input, name, minimum = character()) {
    output <- file.path(work, name)
    args <- shQuote(c("--vanilla", "compare.R", input, output, minimum))
    status <- suppressWarnings(system2("Rscript", args, stdout = TRUE, stderr = TRUE))
    list(output = output, log = status, code = attr(status, "status"))
  }

  read_results <- function(result) {
    if (!is.null(result$code)) stop(paste(result$log, collapse = "\n"))
    figure <- file.path(result$output, "retained-lengths.png")
    stopifnot(isTRUE(file.size(figure) > 0))
    read.csv(file.path(result$output, "metrics.csv"))
  }

  original <- read_results(run(input, "unfiltered"))
  stopifnot(identical(original$assembly, c("A", "B")),
            identical(original$minimum_bp, c(1L, 1L)),
            identical(original$contigs, c(3L, 4L)),
            identical(original$total_bp, c(20L, 20L)),
            identical(original$n50_bp, c(10L, 6L)),
            identical(original$l50, c(1L, 2L)))

  filtered <- read_results(run(input, "filtered", "5"))
  stopifnot(identical(filtered$assembly, original$assembly),
            identical(filtered$minimum_bp, c(5L, 5L)),
            identical(filtered$contigs, c(2L, 3L)),
            identical(filtered$total_bp, c(18L, 17L)),
            identical(filtered$n50_bp, original$n50_bp),
            identical(filtered$l50, original$l50))

  data <- read.delim(input)
  reordered <- file.path(work, "reordered.tsv")
  write.table(data[nrow(data):1L, ], reordered, sep = "\t", row.names = FALSE, quote = FALSE)
  stopifnot(identical(read_results(run(reordered, "reordered", "5")), filtered))

  data$bases[1] <- 0
  invalid <- file.path(work, "invalid.tsv")
  write.table(data, invalid, sep = "\t", row.names = FALSE, quote = FALSE)
  invalid_result <- run(invalid, "invalid", "5")
  empty_result <- run(input, "empty", "7")
  stopifnot(identical(invalid_result$code, 1L), !file.exists(invalid_result$output),
            any(grepl("positive whole contig lengths", invalid_result$log, fixed = TRUE)),
            identical(empty_result$code, 1L), !file.exists(empty_result$output),
            any(grepl("No contigs meet the minimum in assembly: B", empty_result$log, fixed = TRUE)))
}

check_comparison()
