#!/usr/bin/env Rscript
# Choose the EMS variants for the module 10 assignment and write calls.tsv.
# Run after make_intervals.R, from the repository root.

suppressPackageStartupMessages({
  library(GenomicRanges)
  library(Biostrings)
})

set.seed(4096)

starter_dir <- "starters/variant-annotation/data/raw"
models <- readRDS("data-raw/module-10/models.rds")
genome <- readDNAStringSet(file.path(starter_dir, "genome.fa"))

# --- the classifier, also the backbone of the reference solution ------------

# Transcript-order CDS pieces for one gene model.
cds_pieces <- function(m) {
  cds <- m$segments[m$segments$type == "cds", ]
  cds                              # already in transcript order
}

# Assemble the coding sequence from the genome, and the genomic position of
# every coding base in transcript order.
cds_map <- function(m, genome) {
  pieces <- cds_pieces(m)
  gpos <- unlist(Map(function(s, e) if (m$strand == "+") s:e else e:s,
                     pieces$start, pieces$end))
  chrom_seq <- genome[[m$chrom]]
  bases <- sapply(gpos, function(p) as.character(chrom_seq[p]))
  if (m$strand == "-") {
    bases <- as.character(complement(DNAString(paste(bases, collapse = ""))))
    bases <- strsplit(bases, "")[[1]]
  }
  list(gpos = gpos, seq = DNAString(paste(bases, collapse = "")))
}

consequence <- function(m, pos, alt, genome) {
  segs <- m$segments
  hit <- which(segs$start <= pos & segs$end >= pos)
  if (!length(hit)) return(list(class = "intergenic"))
  type <- segs$type[hit]
  if (type == "intron") {
    # Splice donor = first two bases of the intron in transcript orientation.
    don <- if (m$strand == "+") segs$start[hit] + 0:1 else segs$end[hit] - 0:1
    acc <- if (m$strand == "+") segs$end[hit] - 1:0 else segs$start[hit] + 1:0
    cls <- if (pos %in% don) "splice_donor" else if (pos %in% acc) "splice_acceptor" else "intron"
    return(list(class = cls))
  }
  if (type %in% c("utr5", "utr3")) return(list(class = type))
  mp <- cds_map(m, genome)
  i <- match(pos, mp$gpos)
  codon_n <- (i - 1L) %/% 3L + 1L
  within <- (i - 1L) %% 3L + 1L
  ref_codon <- subseq(mp$seq, (codon_n - 1L) * 3L + 1L, codon_n * 3L)
  alt_base <- if (m$strand == "+") alt else as.character(complement(DNAString(alt)))
  alt_codon <- ref_codon
  alt_codon[within] <- DNAString(alt_base)
  aa_ref <- as.character(translate(ref_codon))
  aa_alt <- as.character(translate(alt_codon, no.init.codon = TRUE))
  cls <- if (aa_ref == aa_alt) "synonymous"
         else if (aa_alt == "*") "stop_gained"
         else if (aa_ref == "*") "stop_lost"
         else "missense"
  list(class = cls, codon = codon_n, aa_ref = aa_ref, aa_alt = aa_alt,
       ref_codon = as.character(ref_codon), alt_codon = as.character(alt_codon))
}

# --- candidate EMS sites ----------------------------------------------------

ems_alt <- function(ref) if (ref == "G") "A" else "T"

# Sample positions inside genes and score them.
pick <- function(want, n, tries = 40000) {
  out <- list()
  ids <- names(models)
  for (k in seq_len(tries)) {
    if (length(out) >= n) break
    m <- models[[sample(ids, 1)]]
    pos <- sample(m$start:m$end, 1)
    ref <- as.character(genome[[m$chrom]][pos])
    if (!ref %in% c("G", "C")) next
    cs <- consequence(m, pos, ems_alt(ref), genome)
    if (cs$class != want) next
    out[[length(out) + 1L]] <- data.frame(
      chrom = m$chrom, pos = pos, ref = ref, alt = ems_alt(ref),
      gene_id = m$gene_id, class = cs$class, stringsAsFactors = FALSE)
  }
  if (length(out) < n) stop("not enough sites of class ", want)
  do.call(rbind, out)
}

# Intergenic and promoter sites need positions outside the gene bodies.
gene_ranges <- GRanges(sapply(models, `[[`, "chrom"),
                       IRanges(sapply(models, `[[`, "start"),
                               sapply(models, `[[`, "end")),
                       strand = sapply(models, `[[`, "strand"),
                       gene_id = names(models))

pick_outside <- function(n, promoter) {
  out <- list()
  prom <- promoters(gene_ranges, upstream = 1000, downstream = 0)
  while (length(out) < n) {
    chrom <- sample(names(genome), 1)
    pos <- sample(length(genome[[chrom]]), 1)
    ref <- as.character(genome[[chrom]][pos])
    if (!ref %in% c("G", "C")) next
    gr <- GRanges(chrom, IRanges(pos, pos))
    if (overlapsAny(gr, gene_ranges, ignore.strand = TRUE)) next
    in_prom <- overlapsAny(gr, prom, ignore.strand = TRUE)
    if (promoter != in_prom) next
    nearest_gene <- if (in_prom) {
      mcols(gene_ranges)$gene_id[subjectHits(findOverlaps(gr, prom, ignore.strand = TRUE))[1]]
    } else NA_character_
    out[[length(out) + 1L]] <- data.frame(
      chrom = chrom, pos = pos, ref = ref, alt = ems_alt(ref),
      gene_id = ifelse(is.na(nearest_gene), NA_character_, nearest_gene),
      class = if (in_prom) "promoter" else "intergenic", stringsAsFactors = FALSE)
  }
  do.call(rbind, out)
}

sites <- rbind(
  pick("stop_gained", 3),
  pick("missense", 8),
  pick("synonymous", 6),
  pick("splice_donor", 2),
  pick("splice_acceptor", 1),
  pick("intron", 5),
  pick("utr5", 2),
  pick("utr3", 2),
  pick_outside(3, promoter = TRUE),
  pick_outside(4, promoter = FALSE)
)

# Two background variants in the parent, not of the EMS type.
col_sites <- pick_outside(2, promoter = FALSE)
col_sites$alt <- ifelse(col_sites$ref == "G", "T", "A")   # transversions, not EMS
col_sites$class <- "background"

sites$sample <- sample(rep(c("m01", "m02", "m03"), length.out = nrow(sites)))
col_sites$sample <- "col"

calls <- rbind(sites, col_sites)
calls$qual <- sample(18:92, nrow(calls), replace = TRUE)
calls$depth <- sample(6:48, nrow(calls), replace = TRUE)
calls <- calls[order(calls$sample, calls$chrom, calls$pos), ]
rownames(calls) <- NULL

write.table(calls[, c("sample", "chrom", "pos", "ref", "alt", "qual", "depth")],
            file.path(starter_dir, "calls.tsv"), sep = "\t",
            quote = FALSE, row.names = FALSE)

# The three genes the group wants a verdict on.
cand <- c(calls$gene_id[calls$class == "stop_gained"][1],
          calls$gene_id[calls$class == "splice_donor"][1],
          calls$gene_id[calls$class == "synonymous"][1])
write.csv(data.frame(gene_id = cand,
                     note = c("short in the dwarf line, sequenced first",
                              "picked from the mapping interval",
                              "a neighbour of the mapping interval")),
          file.path(starter_dir, "candidates.csv"), row.names = FALSE)

cat("variants:", nrow(calls), "\n")
print(table(calls$class))
cat("\ncandidates:", paste(cand, collapse = ", "), "\n")
write.csv(calls, "data-raw/module-10/calls_truth.csv", row.names = FALSE)
