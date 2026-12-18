# Collapsed preview of a data file for case-study pages, built when the site renders.
# Use in a chunk with `#| echo: false` and `#| output: asis`:
#   preview_csv("data/plants.csv")
# Shows the first rows as a table and as raw text, the file's size, and a download link.
# Values are read as text and empty cells stay empty, so students see the file as it is.

preview_csv <- function(path, n = 6, sep = ",") {
  lines <- readLines(path, warn = FALSE)
  data <- utils::read.table(text = lines, sep = sep, header = TRUE, quote = "\"",
                            colClasses = "character", na.strings = character(),
                            check.names = FALSE, comment.char = "")
  shown <- utils::head(data, n)
  escape <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    gsub(">", "&gt;", x, fixed = TRUE)
  }
  header <- paste0("<th>", escape(names(shown)), "</th>", collapse = "")
  rows <- apply(shown, 1, function(r) paste0("<tr>", paste0("<td>", escape(r), "</td>", collapse = ""), "</tr>"))
  more <- nrow(data) - nrow(shown)
  name <- basename(path)
  cat(sprintf('\n::: {.callout-note .data-preview collapse="true"}\n## Preview of `%s`: %d rows, %d columns\n\n', name, nrow(data), ncol(data)))
  cat("::: {.panel-tabset}\n\n### Table\n\n")
  cat('```{=html}\n<div class="table-responsive"><table class="table table-sm">\n',
      "<thead><tr>", header, "</tr></thead>\n<tbody>\n", paste(rows, collapse = "\n"),
      "\n</tbody></table></div>\n```\n\n", sep = "")
  if (more > 0) cat(sprintf("The first %d rows; %d more in the file. An empty cell is empty in the file too.\n\n", nrow(shown), more))
  cat("### As text\n\n")
  cat("```\n", paste(utils::head(lines, n + 1), collapse = "\n"), if (more > 0) "\n...", "\n```\n\n", sep = "")
  cat("The start of the file as plain text, as R reads it. The first line holds the column names.\n\n")
  cat(":::\n\n")
  cat(sprintf("[Download %s](%s){download=\"%s\"}\n\n:::\n\n", name, path, name))
}

# Collapsed preview of a FASTA file, in the same style:
#   preview_fasta("data/species1_genome.fa")
# Shows the record headers with their lengths, the first lines as text, and a link.
preview_fasta <- function(path, n_lines = 6) {
  lines <- readLines(path, warn = FALSE)
  is_header <- startsWith(lines, ">")
  headers <- sub("^>", "", lines[is_header])
  width <- tapply(nchar(lines[!is_header]), cumsum(is_header)[!is_header], sum)
  escape <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    gsub(">", "&gt;", x, fixed = TRUE)
  }
  rows <- paste0("<tr><td><code>", escape(headers), "</code></td><td>",
                 format(as.vector(width), big.mark = ","), "</td></tr>")
  name <- basename(path)
  cat(sprintf('\n::: {.callout-note .data-preview collapse="true"}\n## Preview of `%s`: %d records, %s bases\n\n',
              name, length(headers), format(sum(width), big.mark = ",")))
  cat("::: {.panel-tabset}\n\n### Records\n\n")
  cat('```{=html}\n<div class="table-responsive"><table class="table table-sm">\n',
      "<thead><tr><th>Header line</th><th>Bases</th></tr></thead>\n<tbody>\n",
      paste(rows, collapse = "\n"), "\n</tbody></table></div>\n```\n\n", sep = "")
  cat("The header line is everything after `>`, and it becomes the name of the sequence in R.\n\n")
  cat("### As text\n\n")
  cat("```\n", paste(utils::head(lines, n_lines), collapse = "\n"), "\n...\n```\n\n", sep = "")
  cat("The start of the file. A record is a header line beginning with `>`, then its sequence on the following lines.\n\n")
  cat(":::\n\n")
  cat(sprintf("[Download %s](%s){download=\"%s\"}\n\n:::\n\n", name, path, name))
}

# Collapsed preview of a tab-separated file that carries no header line, such as
# BED or GFF3. Comment lines (## and #) are shown above the table:
#   preview_delim("data/peaks.bed", c("chrom", "chromStart", "chromEnd", "name", "score", "strand"))
preview_delim <- function(path, col_names, n = 6, sep = "\t") {
  lines <- readLines(path, warn = FALSE)
  comments <- lines[startsWith(lines, "#")]
  body <- lines[!startsWith(lines, "#")]
  body <- body[nzchar(body)]
  data <- utils::read.table(text = body, sep = sep, header = FALSE, quote = "",
                            colClasses = "character", na.strings = character(),
                            check.names = FALSE, comment.char = "")
  names(data) <- col_names
  shown <- utils::head(data, n)
  escape <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    gsub(">", "&gt;", x, fixed = TRUE)
  }
  header <- paste0("<th>", escape(names(shown)), "</th>", collapse = "")
  rows <- apply(shown, 1, function(r) paste0("<tr>", paste0("<td>", escape(r), "</td>", collapse = ""), "</tr>"))
  more <- nrow(data) - nrow(shown)
  name <- basename(path)
  cat(sprintf('\n::: {.callout-note .data-preview collapse="true"}\n## Preview of `%s`: %d rows, %d columns\n\n', name, nrow(data), ncol(data)))
  cat("::: {.panel-tabset}\n\n### Table\n\n")
  cat('```{=html}\n<div class="table-responsive"><table class="table table-sm">\n',
      "<thead><tr>", header, "</tr></thead>\n<tbody>\n", paste(rows, collapse = "\n"),
      "\n</tbody></table></div>\n```\n\n", sep = "")
  cat(sprintf("The first %d rows of %d. The file has no header line: the names above are the ones the format defines.\n\n", nrow(shown), nrow(data)))
  cat("### As text\n\n")
  cat("```\n", paste(utils::head(lines, n + length(comments)), collapse = "\n"),
      if (more > 0) "\n...", "\n```\n\n", sep = "")
  if (length(comments)) {
    cat(sprintf("The %d lines starting with `#` are comments; `read.delim()` skips them when you ask it to.\n\n", length(comments)))
  } else {
    cat("Columns are separated by tabs, and there is no header line to skip.\n\n")
  }
  cat(":::\n\n")
  cat(sprintf("[Download %s](%s){download=\"%s\"}\n\n:::\n\n", name, path, name))
}
