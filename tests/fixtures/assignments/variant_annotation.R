#!/usr/bin/env Rscript
# Reference solution for the module 10 assignment (variant-annotation).
# Run from the root of a copy of the starter:
#   Rscript variant_annotation.R
# It reads data/raw/, prints the numbers the assignment asks for, and leaves
# results/variant_annotation.csv behind.

suppressPackageStartupMessages({
  library(GenomicRanges)
  library(Biostrings)
})

# --- 1. read the annotation -------------------------------------------------

read_gff <- function(path) {
  cols <- c("seqid", "source", "type", "start", "end", "score", "strand",
            "phase", "attributes")
  gff <- read.delim(path, header = FALSE, comment.char = "#",
                    col.names = cols, stringsAsFactors = FALSE)
  attr_value <- function(x, key) {
    pattern <- paste0("(^|;)", key, "=([^;]+)")
    m <- regexpr(pattern, x)
    out <- rep(NA_character_, length(x))
    found <- m > 0
    out[found] <- sub(paste0("^;?", key, "="), "", regmatches(x, m))
    out
  }
  gff$ID <- attr_value(gff$attributes, "ID")
  gff$Parent <- attr_value(gff$attributes, "Parent")
  gff
}

gff <- read_gff("data/raw/annotation.gff3")
genome <- readDNAStringSet("data/raw/genome.fa")
calls <- read.delim("data/raw/calls.tsv", stringsAsFactors = FALSE)
candidates <- read.csv("data/raw/candidates.csv", stringsAsFactors = FALSE)

# GFF is 1-based and closed, so the coordinates go into GRanges unchanged.
as_granges <- function(df, ...) {
  GRanges(df$seqid, IRanges(df$start, df$end), strand = df$strand, ...)
}

genes <- as_granges(gff[gff$type == "gene", ],
                    gene_id = gff$ID[gff$type == "gene"])
seqlengths(genes) <- width(genome)[match(seqlevels(genes), names(genome))]

exon_rows <- gff[gff$type == "exon", ]
exons <- as_granges(exon_rows, gene_id = sub("\\.1$", "", exon_rows$Parent))
cds_rows <- gff[gff$type == "CDS", ]
cds <- as_granges(cds_rows, gene_id = sub("\\.1$", "", cds_rows$Parent),
                  phase = cds_rows$phase)

# --- 2. the variants as 1-bp ranges ----------------------------------------

variants <- GRanges(calls$chrom, IRanges(calls$pos, width = 1),
                    sample = calls$sample, ref = calls$ref, alt = calls$alt)
stopifnot(all(width(variants) == 1))

# The reference base in the call must match the assembly.
ref_in_genome <- as.character(subseq(genome[calls$chrom],
                                     start = calls$pos, width = 1))
stopifnot(identical(unname(ref_in_genome), calls$ref))

# --- 3. place each variant --------------------------------------------------

in_gene <- findOverlaps(variants, genes, ignore.strand = TRUE)
gene_of <- rep(NA_character_, length(variants))
gene_of[queryHits(in_gene)] <- mcols(genes)$gene_id[subjectHits(in_gene)]

in_exon <- overlapsAny(variants, exons, ignore.strand = TRUE)
in_cds <- overlapsAny(variants, cds, ignore.strand = TRUE)

prom <- promoters(genes, upstream = 1000, downstream = 0)
prom <- trim(prom)
in_prom <- overlapsAny(variants, prom, ignore.strand = TRUE)

region <- ifelse(!is.na(gene_of) & in_cds, "coding",
          ifelse(!is.na(gene_of) & in_exon, "UTR",
          ifelse(!is.na(gene_of), "intron",
          ifelse(in_prom, "promoter", "intergenic"))))

# Splice sites: the first or last two bases of an intron.
introns <- setdiff(genes, exons)           # strand-aware, per gene body
splice <- c(resize(introns, 2, fix = "start"), resize(introns, 2, fix = "end"))
at_splice <- overlapsAny(variants, splice, ignore.strand = TRUE) & region == "intron"

# --- 4. codon consequences --------------------------------------------------

coding_seq <- function(gene_id) {
  g <- cds[mcols(cds)$gene_id == gene_id]
  g <- sort(g, decreasing = as.character(strand(g))[1] == "-")
  pos <- unlist(lapply(seq_along(g), function(i) {
    r <- ranges(g)[i]
    if (as.character(strand(g))[i] == "+") start(r):end(r) else end(r):start(r)
  }))
  chrom <- as.character(seqnames(g))[1]
  bases <- genome[[chrom]][abs(pos)]
  if (as.character(strand(g))[1] == "-") bases <- complement(bases)
  list(seq = bases, gpos = pos)
}

consequence_of <- function(i) {
  gid <- gene_of[i]
  cs <- coding_seq(gid)
  k <- match(start(variants)[i], cs$gpos)
  codon_n <- (k - 1L) %/% 3L + 1L
  within <- (k - 1L) %% 3L + 1L
  ref_codon <- subseq(cs$seq, (codon_n - 1L) * 3L + 1L, codon_n * 3L)
  alt_base <- calls$alt[i]
  if (as.character(strand(genes[mcols(genes)$gene_id == gid]))[1] == "-") {
    alt_base <- as.character(complement(DNAString(alt_base)))
  }
  alt_codon <- ref_codon
  alt_codon[within] <- DNAString(alt_base)
  aa_ref <- as.character(translate(ref_codon))
  aa_alt <- as.character(translate(alt_codon, no.init.codon = TRUE))
  data.frame(codon = codon_n,
             aa_change = paste0(aa_ref, codon_n, aa_alt),
             effect = if (aa_ref == aa_alt) "synonymous"
                      else if (aa_alt == "*") "stop_gained"
                      else if (aa_ref == "*") "stop_lost"
                      else "missense",
             stringsAsFactors = FALSE)
}

effect <- rep(NA_character_, length(variants))
aa_change <- rep(NA_character_, length(variants))
for (i in which(region == "coding")) {
  cc <- consequence_of(i)
  effect[i] <- cc$effect
  aa_change[i] <- cc$aa_change
}
effect[region == "intron" & at_splice] <- "splice_site"

# --- 5. nearest gene for everything outside a gene --------------------------

outside <- which(region %in% c("promoter", "intergenic"))
nr <- nearest(variants[outside], genes, ignore.strand = TRUE)
nearest_gene <- rep(NA_character_, length(variants))
nearest_gene[outside] <- mcols(genes)$gene_id[nr]
dist_to_gene <- rep(NA_integer_, length(variants))
dist_to_gene[outside] <- distance(variants[outside], genes[nr], ignore.strand = TRUE)

# --- 6. the EMS signature ---------------------------------------------------

is_ems <- (calls$ref == "G" & calls$alt == "A") | (calls$ref == "C" & calls$alt == "T")

out <- data.frame(
  sample = calls$sample, chrom = calls$chrom, pos = calls$pos,
  ref = calls$ref, alt = calls$alt, ems = is_ems,
  gene_id = gene_of, region = region, effect = effect, aa_change = aa_change,
  nearest_gene = nearest_gene, distance = dist_to_gene,
  stringsAsFactors = FALSE
)
out <- out[order(out$sample, out$chrom, out$pos), ]

dir.create("results", showWarnings = FALSE)
write.csv(out, "results/variant_annotation.csv", row.names = FALSE)

cat("variants:", nrow(out), "\n")
print(table(out$region))
print(table(out$effect, useNA = "no"))
cat("EMS-type:", sum(out$ems), "of", nrow(out),
    "| non-EMS by sample:", paste(unique(out$sample[!out$ems]), collapse = ", "), "\n")

cat("\nCandidate genes:\n")
for (g in candidates$gene_id) {
  rows <- out[!is.na(out$gene_id) & out$gene_id == g, ]
  cat(" ", g, ":", paste(ifelse(is.na(rows$effect), rows$region, rows$effect),
                         collapse = ", "),
      "| sample:", paste(unique(rows$sample), collapse = ","), "\n")
}
