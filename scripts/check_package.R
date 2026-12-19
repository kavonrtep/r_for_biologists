#!/usr/bin/env Rscript
# Build, check and install the module 11 reference package, then call it from
# a session that never loaded its source. This is the step the Concepts guide
# and the assignment promise works, and it needs a real shell, so it cannot be
# verified in the browser.
#
# Run from the repository root:
#   Rscript --vanilla scripts/check_package.R

source_dir <- normalizePath("tests/fixtures/assignments/contigstats")
data_dir <- normalizePath("starters/contig-stats/data/raw")
work <- tempfile("contigstats-check-")
lib <- file.path(work, "library")
dir.create(lib, recursive = TRUE)
invisible(file.copy(source_dir, work, recursive = TRUE))
pkg <- file.path(work, "contigstats")

step <- function(label, args, dir = work) {
  result <- suppressWarnings(system2(file.path(R.home("bin"), "R"), args,
                                     stdout = TRUE, stderr = TRUE))
  status <- attr(result, "status")
  if (!is.null(status) && status != 0) {
    cat(paste(result, collapse = "\n"), "\n")
    stop(label, " failed", call. = FALSE)
  }
  invisible(result)
}

owd <- setwd(work)
on.exit(setwd(owd), add = TRUE)

step("R CMD build", c("CMD", "build", shQuote(pkg)))
tarball <- list.files(work, pattern = "^contigstats_.*\\.tar\\.gz$",
                      full.names = TRUE)
stopifnot(length(tarball) == 1)

output <- step("R CMD check",
               c("CMD", "check", "--no-manual", "--no-build-vignettes",
                 shQuote(tarball)))

# R CMD check reports its own verdict on the last lines; anything but OK,
# including a NOTE, is something the student would have to justify.
status_line <- grep("^Status:", output, value = TRUE)
cat("  ", status_line, "\n")
if (!identical(status_line, "Status: OK")) {
  cat(paste(grep("^(\\*|Status)", output, value = TRUE), collapse = "\n"), "\n")
  stop("R CMD check did not come back clean", call. = FALSE)
}

step("R CMD INSTALL", c("CMD", "INSTALL", paste0("--library=", shQuote(lib)),
                        shQuote(tarball)))

# Use it the way a colleague would: a fresh session, outside the package
# directory, with nothing but the installed library.
code <- sprintf(
  'options(scipen = 6); .libPaths(%s);
   files <- sort(list.files(%s, pattern = "[.]fasta$", full.names = TRUE));
   out <- contigstats::compare_assemblies(files, genome_size = 200000);
   stopifnot(identical(out$assembly, c("asm_hifi", "asm_nanopore",
                                       "asm_illumina", "asm_scaffolded")),
             identical(round(out$n50_bp), c(21967, 9347, 2272, 2272)),
             all(out$total_bp == 180000));
   cat("  installed package reproduces the reference table\\n")',
  shQuote(lib), shQuote(data_dir))
result <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                   c("--vanilla", "-e", shQuote(code)),
                                   stdout = TRUE, stderr = TRUE))
if (!is.null(attr(result, "status"))) {
  cat(paste(result, collapse = "\n"), "\n")
  stop("the installed package failed in a fresh session", call. = FALSE)
}
cat(paste(result, collapse = "\n"), "\n")
setwd(owd)
unlink(work, recursive = TRUE)
cat("Module 11 package: builds, checks clean, installs, and runs from a fresh session.\n")
