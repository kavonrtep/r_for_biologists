#!/usr/bin/env Rscript
# Reference analysis for the module 10 case study: which peaks are in promoters?
# Run from the repository root. Prints every number quoted in case-study.qmd.

suppressPackageStartupMessages(library(GenomicRanges))

d <- "website/lessons/10-genomic-ranges/data"

# --- 1. read the two files --------------------------------------------------

bed <- read.delim(file.path(d, "peaks.bed"), header = FALSE,
                  col.names = c("chrom", "chromStart", "chromEnd", "name",
                                "score", "strand"), stringsAsFactors = FALSE)
cat("peaks:", nrow(bed), "| first row:",
    bed$chrom[1], bed$chromStart[1], bed$chromEnd[1], "\n")

gff <- read.delim(file.path(d, "genes.gff3"), header = FALSE, comment.char = "#",
                  col.names = c("seqid", "source", "type", "start", "end",
                                "score", "strand", "phase", "attributes"),
                  stringsAsFactors = FALSE)
cat("genes:", nrow(gff), "\n")

sizes <- read.delim(file.path(d, "chrom_sizes.tsv"), stringsAsFactors = FALSE)

# --- 2. BED is 0-based and half-open ---------------------------------------

peaks <- GRanges(bed$chrom, IRanges(bed$chromStart + 1L, bed$chromEnd),
                 name = bed$name, score = bed$score)
cat("peak width: BED", bed$chromEnd[1] - bed$chromStart[1],
    "| GRanges", width(peaks)[1], "\n")
stopifnot(all(width(peaks) == bed$chromEnd - bed$chromStart))
# The wrong conversion, which adds one to both ends:
wrong <- GRanges(bed$chrom, IRanges(bed$chromStart + 1L, bed$chromEnd + 1L))
cat("widths one too large with the wrong conversion:",
    sum(width(wrong) != width(peaks)), "\n")

genes <- GRanges(gff$seqid, IRanges(gff$start, gff$end), strand = gff$strand,
                 gene_id = sub(".*ID=([^;]+).*", "\\1", gff$attributes))

# --- 3. the seqname styles disagree ----------------------------------------

cat("peak seqlevels:", paste(seqlevels(peaks), collapse = " "),
    "| gene seqlevels:", paste(seqlevels(genes), collapse = " "), "\n")
cat("hits before the fix:", length(findOverlaps(peaks, genes, ignore.strand = TRUE)), "\n")
seqlevels(peaks) <- paste0("Chr", seqlevels(peaks))
cat("hits after the fix:", length(findOverlaps(peaks, genes, ignore.strand = TRUE)), "\n")

seqlengths(genes) <- sizes$length[match(seqlevels(genes), sizes$chrom)]
seqlengths(peaks) <- sizes$length[match(seqlevels(peaks), sizes$chrom)]

# --- 4. promoters, with and without the strand -----------------------------

prom <- promoters(genes, upstream = 2000, downstream = 200)
naive <- GRanges(seqnames(genes), IRanges(start(genes) - 2000L, start(genes) + 199L),
                 strand = strand(genes), gene_id = mcols(genes)$gene_id)
oob <- start(prom) < 1 | end(prom) > seqlengths(prom)[as.character(seqnames(prom))]
cat("out of bounds before trim:", sum(oob), "| off the start:", sum(start(prom) < 1), "\n")
cat("minus-strand promoter example: gene",
    mcols(genes)$gene_id[which(strand(genes) == "-")[1]],
    "body", start(genes)[which(strand(genes) == "-")[1]], "-",
    end(genes)[which(strand(genes) == "-")[1]],
    "| promoters()", start(prom)[which(strand(genes) == "-")[1]], "-",
    end(prom)[which(strand(genes) == "-")[1]],
    "| naive", start(naive)[which(strand(genes) == "-")[1]], "-",
    end(naive)[which(strand(genes) == "-")[1]], "\n")
prom <- trim(prom)
cat("after trim, shortest promoter:", min(width(prom)), "\n")

in_prom <- overlapsAny(peaks, prom, ignore.strand = TRUE)
in_naive <- overlapsAny(peaks, trim(naive), ignore.strand = TRUE)
cat("peaks in a promoter, strand-aware:", sum(in_prom),
    "| naive rule:", sum(in_naive),
    "| found only by the naive rule:", sum(in_naive & !in_prom),
    "| missed by the naive rule:", sum(in_prom & !in_naive), "\n")

# --- 5. classify every peak ------------------------------------------------

in_gene <- overlapsAny(peaks, genes, ignore.strand = TRUE)
class <- ifelse(in_prom, "promoter", ifelse(in_gene, "gene body", "intergenic"))
print(table(class))

# --- 6. nearest gene and distance to the TSS -------------------------------

tss <- resize(genes, 1, fix = "start")        # strand-aware
nr <- nearest(peaks, tss, ignore.strand = TRUE)
dist <- distance(peaks, tss[nr], ignore.strand = TRUE)
cat("median distance to the nearest TSS:", median(dist),
    "| within 500 bp:", sum(dist <= 500), "\n")
cat("distance quartiles:", paste(quantile(dist, c(.25, .5, .75)), collapse = " "), "\n")

# What the same calculation says if the TSS is taken as the gene start:
tss_wrong <- resize(genes, 1, fix = "start", ignore.strand = TRUE)
nr_w <- nearest(peaks, tss_wrong, ignore.strand = TRUE)
cat("peaks whose nearest TSS changes when the strand is ignored:",
    sum(nr != nr_w), "\n")

# --- 7. inter-range summaries ----------------------------------------------

cat("reduced gene bases:", sum(width(reduce(genes, ignore.strand = TRUE))),
    "| genome:", sum(sizes$length), "\n")
cat("fraction of the genome in genes:",
    round(sum(width(reduce(genes, ignore.strand = TRUE))) / sum(sizes$length), 3), "\n")
cat("overlapping gene pairs:",
    sum(countOverlaps(genes, genes, ignore.strand = TRUE) > 1), "\n")
