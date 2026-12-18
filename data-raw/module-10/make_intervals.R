#!/usr/bin/env Rscript
# Build the data for module 10 (genomic intervals and annotation).
#
# Case study (website/lessons/10-genomic-ranges/data/):
#   peaks.bed        ChIP-seq peaks, BED6, 0-based half-open, Ensembl seqnames (1..5)
#   genes.gff3       gene models, GFF3, 1-based closed, UCSC-style seqnames (Chr1..Chr5)
#   chrom_sizes.tsv  chromosome lengths, for seqinfo and trim()
#
# Assignment (starters/variant-annotation/data/raw/):
#   genome.fa        five short chromosomes of a teaching assembly
#   annotation.gff3  genes, mRNAs, exons and CDS with phase
#   calls.tsv        EMS variants from the module 6 screen, called on this assembly
#   candidates.csv   the three genes the group wants a verdict on
#
# Run from the repository root with an R that has GenomicRanges and Biostrings.

suppressPackageStartupMessages({
  library(GenomicRanges)
  library(Biostrings)
})

set.seed(1024)

lesson_dir <- "website/lessons/10-genomic-ranges/data"
starter_dir <- "starters/variant-annotation/data/raw"
dir.create(lesson_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(starter_dir, recursive = TRUE, showWarnings = FALSE)

# ---------------------------------------------------------------------------
# Part A: the ChIP-seq case study
# ---------------------------------------------------------------------------

chrom_len <- c(Chr1 = 1200000, Chr2 = 1000000, Chr3 = 900000,
               Chr4 = 800000, Chr5 = 700000)

# Genes: walk along each chromosome leaving random gaps.
make_genes <- function(chrom, len) {
  starts <- integer(0)
  ends <- integer(0)
  pos <- 900L                      # the first gene starts close to the telomere
  repeat {
    width <- sample(900:5500, 1)
    if (pos + width > len - 5000) break
    starts <- c(starts, pos)
    ends <- c(ends, pos + width - 1L)
    pos <- pos + width + sample(1500:9000, 1)
  }
  data.frame(
    chrom = chrom,
    start = starts,
    end = ends,
    strand = sample(c("+", "-"), length(starts), replace = TRUE),
    stringsAsFactors = FALSE
  )
}

genes <- do.call(rbind, Map(make_genes, names(chrom_len), chrom_len))
rownames(genes) <- NULL
genes$gene_id <- sprintf("TG%sG%05d",
                         sub("Chr", "", genes$chrom),
                         ave(seq_len(nrow(genes)), genes$chrom, FUN = seq_along) * 10L)

# The first gene of Chr1 sits 900 bp from the start: a 2 kb promoter runs off the
# chromosome and has to be trimmed. Put it on the plus strand so that happens.
genes$strand[genes$gene_id == "TG1G00010"] <- "+"
# The last gene of Chr5 is close to its end on the minus strand, for the same
# reason at the other end.
last5 <- which(genes$chrom == "Chr5")
last5 <- last5[length(last5)]
genes$strand[last5] <- "-"
genes$end[last5] <- chrom_len[["Chr5"]] - 800L
genes$start[last5] <- genes$end[last5] - 2200L

tss <- ifelse(genes$strand == "+", genes$start, genes$end)

# Peaks. Three groups: at a TSS, inside a gene body, and intergenic.
n_prom <- 110
n_body <- 40
n_inter <- 50

prom_genes <- sample(nrow(genes), n_prom)
prom_centre <- tss[prom_genes] + sample(-250:250, n_prom, replace = TRUE)

body_genes <- sample(setdiff(seq_len(nrow(genes)), prom_genes), n_body)
body_centre <- mapply(function(s, e) sample(seq(s + 400L, e - 200L), 1),
                      genes$start[body_genes] + 500L, genes$end[body_genes])

inter_chrom <- sample(names(chrom_len), n_inter, replace = TRUE)
inter_centre <- mapply(function(cc) sample(seq(20000L, chrom_len[[cc]] - 20000L), 1),
                       inter_chrom)

peaks <- rbind(
  data.frame(chrom = genes$chrom[prom_genes], centre = prom_centre),
  data.frame(chrom = genes$chrom[body_genes], centre = body_centre),
  data.frame(chrom = inter_chrom, centre = inter_centre)
)
peaks$width <- sample(180:620, nrow(peaks), replace = TRUE)
peaks$start <- peaks$centre - peaks$width %/% 2L
peaks$end <- peaks$start + peaks$width - 1L
peaks$start <- pmax(peaks$start, 1L)
peaks$score <- sample(80:980, nrow(peaks), replace = TRUE)

# Sort by position and give each peak a name.
peaks <- peaks[order(peaks$chrom, peaks$start), ]
rownames(peaks) <- NULL
peaks$name <- sprintf("peak_%03d", seq_len(nrow(peaks)))

# BED: 0-based, end excluded, Ensembl seqnames, peaks have no strand.
bed <- data.frame(
  chrom = sub("Chr", "", peaks$chrom),
  chromStart = peaks$start - 1L,
  chromEnd = peaks$end,
  name = peaks$name,
  score = peaks$score,
  strand = "."
)
write.table(bed, file.path(lesson_dir, "peaks.bed"), sep = "\t",
            quote = FALSE, row.names = FALSE, col.names = FALSE)

# GFF3: 1-based, both ends included, UCSC-style seqnames.
gff_lines <- c(
  "##gff-version 3",
  sprintf("##sequence-region %s 1 %d", names(chrom_len), chrom_len),
  sprintf("%s\tteaching\tgene\t%d\t%d\t.\t%s\t.\tID=%s;Name=%s",
          genes$chrom, genes$start, genes$end, genes$strand,
          genes$gene_id, genes$gene_id)
)
writeLines(gff_lines, file.path(lesson_dir, "genes.gff3"))

write.table(data.frame(chrom = names(chrom_len), length = as.integer(chrom_len)),
            file.path(lesson_dir, "chrom_sizes.tsv"), sep = "\t",
            quote = FALSE, row.names = FALSE)

cat("case study:", nrow(genes), "genes,", nrow(peaks), "peaks\n")

# ---------------------------------------------------------------------------
# Part B: the variant annotation assignment
# ---------------------------------------------------------------------------

set.seed(2048)

a_len <- c(Chr1 = 160000, Chr2 = 150000, Chr3 = 140000, Chr4 = 130000, Chr5 = 120000)

random_dna <- function(n, gc = 0.36) {
  probs <- c(A = (1 - gc) / 2, C = gc / 2, G = gc / 2, T = (1 - gc) / 2)
  paste(sample(names(probs), n, replace = TRUE, prob = probs), collapse = "")
}

codon_table <- Biostrings::GENETIC_CODE
sense_codons <- setdiff(names(codon_table), c("TAA", "TAG", "TGA"))
sense_codons <- setdiff(sense_codons, "ATG")

make_cds <- function(n_codons) {
  paste0("ATG",
         paste(sample(sense_codons, n_codons - 2, replace = TRUE), collapse = ""),
         sample(c("TAA", "TAG", "TGA"), 1))
}

# Build one gene: segments in transcript order.
make_gene_model <- function(gene_id, chrom, gene_start, strand) {
  n_exons <- sample(2:4, 1)
  n_codons <- sample(80:260, 1)
  cds <- make_cds(n_codons)
  cds_len <- nchar(cds)
  # Split the CDS into n_exons pieces at positions that need not respect codons.
  cuts <- sort(sample(seq(60, cds_len - 60), n_exons - 1))
  piece_ends <- c(cuts, cds_len)
  piece_starts <- c(1, cuts + 1)
  cds_pieces <- substring(cds, piece_starts, piece_ends)
  introns <- sample(80:320, n_exons - 1, replace = TRUE)
  utr5 <- sample(60:220, 1)
  utr3 <- sample(80:260, 1)

  # Transcript-order segments.
  seg_type <- c("utr5", as.vector(rbind(rep("cds", n_exons),
                                        c(rep("intron", n_exons - 1), ""))))
  seg_type <- seg_type[seg_type != ""]
  seg_len <- c(utr5, as.vector(rbind(nchar(cds_pieces),
                                     c(introns, NA))))
  seg_len <- seg_len[!is.na(seg_len)]
  seg_type <- c(seg_type, "utr3")
  seg_len <- c(seg_len, utr3)

  seq_parts <- character(length(seg_len))
  cds_i <- 0L
  for (i in seq_along(seg_len)) {
    if (seg_type[i] == "cds") {
      cds_i <- cds_i + 1L
      seq_parts[i] <- cds_pieces[cds_i]
    } else {
      seq_parts[i] <- random_dna(seg_len[i])
    }
  }
  tx_seq <- paste(seq_parts, collapse = "")
  total <- nchar(tx_seq)
  offset <- cumsum(c(0, head(seg_len, -1)))     # 0-based, transcript order

  if (strand == "+") {
    seg_start <- gene_start + offset
    seg_end <- seg_start + seg_len - 1L
    gseq <- tx_seq
  } else {
    seg_end <- gene_start + (total - offset) - 1L
    seg_start <- seg_end - seg_len + 1L
    gseq <- as.character(reverseComplement(DNAString(tx_seq)))
  }

  list(
    gene_id = gene_id, chrom = chrom, strand = strand,
    start = gene_start, end = gene_start + total - 1L,
    seq = gseq, cds = cds,
    segments = data.frame(type = seg_type, start = seg_start, end = seg_end,
                          stringsAsFactors = FALSE)
  )
}

genome <- list()
models <- list()
gene_n <- 0L
for (chrom in names(a_len)) {
  len <- a_len[[chrom]]
  seqv <- random_dna(len)
  pos <- sample(1200:2600, 1)
  idx <- 0L
  repeat {
    strand <- sample(c("+", "-"), 1)
    gene_n <- gene_n + 1L
    idx <- idx + 1L
    gid <- sprintf("TA%sG%05d", sub("Chr", "", chrom), idx * 10L)
    m <- make_gene_model(gid, chrom, pos, strand)
    if (m$end > len - 2000) break
    substr(seqv, m$start, m$end) <- m$seq
    models[[gid]] <- m
    pos <- m$end + sample(600:4000, 1)
  }
  genome[[chrom]] <- seqv
}

dna <- DNAStringSet(unlist(genome))
names(dna) <- names(a_len)
writeXStringSet(dna, file.path(starter_dir, "genome.fa"), width = 70)

# GFF3 for the assignment: gene, mRNA, exon and CDS, with phase.
gff <- c("##gff-version 3",
         sprintf("##sequence-region %s 1 %d", names(a_len), a_len))
for (m in models) {
  gid <- m$gene_id
  tid <- paste0(gid, ".1")
  gff <- c(gff,
    sprintf("%s\tteaching\tgene\t%d\t%d\t.\t%s\t.\tID=%s;Name=%s",
            m$chrom, m$start, m$end, m$strand, gid, gid),
    sprintf("%s\tteaching\tmRNA\t%d\t%d\t.\t%s\t.\tID=%s;Parent=%s",
            m$chrom, m$start, m$end, m$strand, tid, gid))
  segs <- m$segments
  segs$ord <- seq_len(nrow(segs))
  # Exons: merge contiguous non-intron segments.
  keep <- segs[segs$type != "intron", ]
  keep <- keep[order(keep$start), ]
  ex_start <- integer(0); ex_end <- integer(0)
  for (i in seq_len(nrow(keep))) {
    if (length(ex_end) && keep$start[i] == ex_end[length(ex_end)] + 1L) {
      ex_end[length(ex_end)] <- keep$end[i]
    } else {
      ex_start <- c(ex_start, keep$start[i]); ex_end <- c(ex_end, keep$end[i])
    }
  }
  gff <- c(gff, sprintf("%s\tteaching\texon\t%d\t%d\t.\t%s\t.\tID=%s.exon%d;Parent=%s",
                        m$chrom, ex_start, ex_end, m$strand, tid,
                        seq_along(ex_start), tid))
  cds <- segs[segs$type == "cds", ]          # transcript order
  cds_len <- cds$end - cds$start + 1L
  phase <- (3L - (cumsum(c(0L, head(cds_len, -1))) %% 3L)) %% 3L
  ord <- if (m$strand == "+") seq_len(nrow(cds)) else rev(seq_len(nrow(cds)))
  gff <- c(gff, sprintf("%s\tteaching\tCDS\t%d\t%d\t.\t%s\t%d\tID=%s.cds;Parent=%s",
                        m$chrom, cds$start[ord], cds$end[ord], m$strand,
                        phase[ord], tid, tid))
}
writeLines(gff, file.path(starter_dir, "annotation.gff3"))

cat("assignment:", length(models), "genes on", length(a_len), "chromosomes\n")
saveRDS(models, "data-raw/module-10/models.rds")
