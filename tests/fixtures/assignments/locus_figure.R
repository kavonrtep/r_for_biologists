# Reference solution of the E3 assignment (locus-figure starter), run from the
# starter folder. Writes results/ and leaves the key objects in the environment.
suppressPackageStartupMessages({
  library(ggplot2)
  library(patchwork)
})
dir.create("results", showWarnings = FALSE)

# Task 1: genes and exons from the GFF3.
gff <- read.delim("data/genes.gff3", header = FALSE, comment.char = "#",
                  col.names = c("seqid", "source", "type", "start", "end", "score", "strand", "phase", "attributes"))
attribute <- function(x, key) {
  value <- sub(paste0(".*(^|;)", key, "=([^;]*).*"), "\\2", x)
  ifelse(grepl(paste0("(^|;)", key, "="), x), value, NA)
}
genes <- gff[gff$type == "gene", c("start", "end", "strand")]
genes$id <- attribute(gff$attributes[gff$type == "gene"], "ID")
genes$name <- attribute(gff$attributes[gff$type == "gene"], "Name")
exons <- gff[gff$type == "exon", c("start", "end", "strand")]
exons$id <- sub("\\.1$", "", attribute(gff$attributes[gff$type == "exon"], "Parent"))
exons$name <- genes$name[match(exons$id, genes$id)]
stopifnot(!anyNA(exons$name))
n_genes <- nrow(genes)
n_exons <- nrow(exons)

# Task 2: bedGraphs, 0-based starts.
read_bedgraph <- function(file) {
  bg <- read.delim(file, header = FALSE, col.names = c("chrom", "start", "end", "value"))
  bg$start <- bg$start + 1
  bg
}
tracks <- list(atac_root = "data/atac_root.bedGraph", atac_leaf = "data/atac_leaf.bedGraph",
               rna_root = "data/rna_root.bedGraph", rna_leaf = "data/rna_leaf.bedGraph")
signal <- do.call(rbind, lapply(names(tracks), function(t) {
  bg <- read_bedgraph(tracks[[t]])
  data.frame(start = bg$start, end = bg$end, value = bg$value,
             assay = toupper(sub("_.*", "", t)), tissue = sub(".*_", "", t))
}))
bin_widths <- unique(signal$end - signal$start + 1)
stopifnot(identical(bin_widths, 50))

# Task 4: the lead variant and the genes around it.
assoc <- read.csv("data/association.csv")
lead <- assoc[which.min(assoc$p_value), ]
genes$tss <- ifelse(genes$strand == "+", genes$start, genes$end)
genes$distance_to_body <- pmax(genes$start - lead$position, lead$position - genes$end, 0)
genes$upstream_of_tss <- ifelse(genes$strand == "+", genes$tss - lead$position, lead$position - genes$tss)
nearest_by_body <- genes$name[which.min(genes$distance_to_body)]
promoter_gene <- genes$name[genes$upstream_of_tss > 0 & genes$upstream_of_tss <= 2000]

# Task 5: evidence at the lead variant and in the two genes.
at_lead <- signal[signal$start <= lead$position & signal$end >= lead$position & signal$assay == "ATAC", ]
atac_at_lead <- setNames(at_lead$value, at_lead$tissue)
exon_mean <- function(gene, assay, tissue) {
  e <- exons[exons$name == gene, ]
  s <- signal[signal$assay == assay & signal$tissue == tissue, ]
  mid <- s$start + 24.5
  mean(s$value[Reduce(`|`, lapply(seq_len(nrow(e)), function(i) mid >= e$start[i] & mid <= e$end[i]))])
}
rna <- sapply(c(nearest_by_body, promoter_gene), function(g)
  c(root = exon_mean(g, "RNA", "root"), leaf = exon_mean(g, "RNA", "leaf")))

# Task 3: the locus figure.
region <- c(20000001, 20080000)
genes$x_from <- ifelse(genes$strand == "+", genes$start, genes$end)
genes$x_to <- ifelse(genes$strand == "+", genes$end, genes$start)
gene_track <- ggplot() +
  geom_segment(data = genes, aes(x = x_from, xend = x_to, y = 0.5, yend = 0.5),
               arrow = arrow(length = unit(1.5, "mm")), colour = "grey40") +
  geom_rect(data = exons, aes(xmin = start, xmax = end + 1, ymin = 0.25, ymax = 0.75), fill = "steelblue") +
  geom_text(data = genes, aes(x = (start + end) / 2, y = 1.05, label = name), size = 2.8, fontface = "italic") +
  scale_y_continuous(limits = c(0, 1.3), breaks = NULL) + labs(x = NULL, y = NULL) + theme_minimal()
signal_track <- function(assay) {
  ggplot(signal[signal$assay == assay, ], aes(start, value)) +
    geom_area(fill = if (assay == "ATAC") "darkorange3" else "grey30") +
    facet_wrap(~ tissue, ncol = 1) + labs(x = NULL, y = paste(assay, "CPM")) + theme_minimal()
}
assoc_track <- ggplot(assoc, aes(position, -log10(p_value))) +
  geom_point(size = 0.7, alpha = 0.7) +
  geom_point(data = lead, colour = "firebrick", size = 2) +
  labs(x = "Chr5 position (TAIR10)", y = "-log10(p)") + theme_minimal()
mb <- function(x) paste(x / 1e6, "Mb")
locus <- gene_track / signal_track("ATAC") / signal_track("RNA") / assoc_track +
  plot_layout(heights = c(1, 2, 2, 1.5)) &
  coord_cartesian(xlim = region) &
  scale_x_continuous(labels = mb)
ggsave("results/locus.png", locus, width = 9, height = 8, dpi = 120)

# Task 6: zoom around the lead variant.
zoom <- lead$position + c(-5000, 5000)
mark <- geom_vline(xintercept = lead$position, colour = "firebrick", linetype = "dashed")
zoomed <- gene_track / signal_track("ATAC") / signal_track("RNA") / assoc_track +
  plot_layout(heights = c(1, 2, 2, 1.5)) &
  coord_cartesian(xlim = zoom) & mark &
  scale_x_continuous(labels = scales::label_comma())
ggsave("results/zoom.png", zoomed, width = 9, height = 8, dpi = 120)
