#!/usr/bin/env Rscript
# Check that the assemblies are present and readable.

files <- sort(list.files("data/raw", pattern = "\\.fasta$", full.names = TRUE))
if (length(files) != 4) {
  stop("Expected 4 FASTA files in data/raw, found ", length(files),
       ". Run this script from the project folder.")
}

records <- 0L
bases <- 0
for (path in files) {
  lines <- readLines(path, warn = FALSE)
  header <- startsWith(lines, ">")
  if (!any(header)) stop("No FASTA header found in ", path)
  records <- records + sum(header)
  bases <- bases + sum(nchar(lines[!header]))
}

cat(sprintf("The data are present: %d assemblies, %d records, %s bases.\n",
            length(files), records, format(bases, big.mark = ",")))
