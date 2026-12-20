# Simulated data for the case study of extension module E3 (genome tracks).
#
# A 15-kb region of Arabidopsis chromosome 3 with three invented genes. The
# middle one, ATPK7, is on the minus strand and has six exons; a CRISPR line
# was made with two guides flanking exon 3 (counted from the 5' end, so the
# third exon from the RIGHT). RNA-seq coverage in 10-bp bins for the wild type
# and the mutant: exon 3 has no coverage in the mutant, every other exon is
# expressed as in the wild type, and the mutant library is 1.8 times deeper.
# Gene names, coordinates and coverage are invented.
#   Rscript --vanilla data-raw/e3-genomic-visualization/make_data.R
options(scipen = 100)   # never write coordinates as 2e+07
set.seed(3141)
out <- "website/lessons/e3-genomic-visualization/data"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
region <- c(start = 1200001, end = 1215000)

# Exons (1-based, closed), listed left to right.
exons <- rbind(
  data.frame(gene = "ATLGT1", strand = "+", start = c(1200401, 1201201, 1202051),
             end = c(1200900, 1201650, 1202800)),
  data.frame(gene = "ATPK7", strand = "-",
             start = c(1204301, 1205201, 1206101, 1206851, 1207901, 1208801),
             end   = c(1204900, 1205480, 1206390, 1206967, 1208150, 1209350)),
  data.frame(gene = "ATMSR2", strand = "+", start = c(1211201, 1212101, 1213301),
             end = c(1211800, 1212900, 1214200))
)
# Exon numbers from the 5' end of each gene.
exons$exon <- ave(exons$start, exons$gene, FUN = seq_along)
minus <- exons$strand == "-"
exons$exon[minus] <- ave(-exons$start[minus], exons$gene[minus], FUN = rank)
exons$width <- exons$end - exons$start + 1
exons <- exons[, c("gene", "strand", "exon", "start", "end", "width")]
write.csv(exons, file.path(out, "exons.csv"), row.names = FALSE)

# Guides in BED (0-based start, half-open), 20 bp each, in the introns around exon 3.
ex3 <- exons[exons$gene == "ATPK7" & exons$exon == 3, ]
guides <- data.frame(chrom = "Chr3",
                     start = c(ex3$start - 151, ex3$end + 120) - 1,
                     end = c(ex3$start - 132, ex3$end + 139),
                     name = c("g_left", "g_right"), score = 0, strand = c("+", "-"))
write.table(guides, file.path(out, "guides.bed"), sep = "\t", quote = FALSE,
            row.names = FALSE, col.names = FALSE)

# Coverage in 10-bp bins: expression level x exon factor x noise; introns ~2%.
bins <- data.frame(start = seq(region["start"], region["end"], by = 10))
bins$end <- bins$start + 9
mid <- bins$start + 4.5
level <- c(ATLGT1 = 55, ATPK7 = 120, ATMSR2 = 3)
exon_factor <- runif(nrow(exons), 0.7, 1.3)   # shared by both samples
coverage_for <- function(mutant) {
  depth <- numeric(nrow(bins))
  for (g in names(level)) {
    e <- exons[exons$gene == g, ]
    f <- exon_factor[exons$gene == g]
    span <- range(c(e$start, e$end))
    in_gene <- mid >= span[1] & mid <= span[2]
    depth[in_gene] <- level[g] * 0.02
    for (i in seq_len(nrow(e))) {
      if (mutant && g == "ATPK7" && e$exon[i] == 3) next
      hit <- mid >= e$start[i] & mid <= e$end[i]
      depth[hit] <- level[g] * f[i]
    }
  }
  round(depth * rgamma(length(depth), shape = 12, rate = 12))
}
wt <- coverage_for(FALSE)
mut <- coverage_for(TRUE) * 1.8
coverage <- data.frame(chrom = "Chr3", start = bins$start, end = bins$end,
                       wild_type = wt, mutant = round(mut))
write.csv(coverage, file.path(out, "coverage.csv"), row.names = FALSE)

libraries <- data.frame(sample = c("wild_type", "mutant"), mapped_reads = c(20.4e6, 36.7e6))
write.csv(libraries, file.path(out, "libraries.csv"), row.names = FALSE)
cat("Exon 3 of ATPK7:", ex3$start, "-", ex3$end, "width", ex3$width, "\n")

# ---------------------------------------------------------------------------
# Assignment data (starter locus-figure): an 80-kb region of chromosome 5 with
# six invented genes, ATAC-seq and RNA-seq signal (counts per million, 50-bp
# bins, bedGraph: 0-based) for root and leaf, and association results for root
# length. The lead variant lies 300 bp past the 3' end of ATPP2C-L (the gene
# nearest by distance) and 1.2 kb upstream of the TSS of ATLRR4, a minus-strand
# gene expressed in roots, inside a root-specific ATAC peak.
set.seed(2718)
starter <- "starters/locus-figure/data"
dir.create(starter, recursive = TRUE, showWarnings = FALSE)
r0 <- 20000001; r1 <- 20080000
gene_def <- list(
  list(name = "ATCYP71", strand = "+", exons = rbind(c(20003001, 20003900), c(20004301, 20004700), c(20005201, 20006000)), root = 30, leaf = 35),
  list(name = "ATNAC9",  strand = "+", exons = rbind(c(20012001, 20012600), c(20013101, 20014200)), root = 2, leaf = 60),
  list(name = "ATLRR4",  strand = "-", exons = rbind(c(20030001, 20031200), c(20031801, 20032300), c(20032901, 20033800)), root = 80, leaf = 3),
  list(name = "ATPP2C-L", strand = "-", exons = rbind(c(20035301, 20036400), c(20037001, 20038500)), root = 1, leaf = 45),
  list(name = "ATEXP3",  strand = "+", exons = rbind(c(20052001, 20053000), c(20053601, 20054400)), root = 40, leaf = 38),
  list(name = "ATUNK1",  strand = "-", exons = rbind(c(20066001, 20067500), c(20068101, 20068900), c(20069501, 20070300)), root = 15, leaf = 12))
lead_pos <- 20035000
gff <- do.call(rbind, lapply(seq_along(gene_def), function(i) {
  g <- gene_def[[i]]; id <- sprintf("AT5G%05d", 51000 + 10 * i)
  ex <- g$exons
  rbind(data.frame(seqid = "Chr5", source = "course", type = "gene", start = min(ex), end = max(ex),
                   score = ".", strand = g$strand, phase = ".", attributes = sprintf("ID=%s;Name=%s", id, g$name)),
        data.frame(seqid = "Chr5", source = "course", type = "mRNA", start = min(ex), end = max(ex),
                   score = ".", strand = g$strand, phase = ".", attributes = sprintf("ID=%s.1;Parent=%s", id, id)),
        data.frame(seqid = "Chr5", source = "course", type = "exon", start = ex[, 1], end = ex[, 2],
                   score = ".", strand = g$strand, phase = ".",
                   attributes = sprintf("ID=%s.1.exon%d;Parent=%s.1", id,
                                        if (g$strand == "+") seq_len(nrow(ex)) else rev(seq_len(nrow(ex))), id)))
}))
con <- file(file.path(starter, "genes.gff3"), "w")
writeLines(c("##gff-version 3", "##sequence-region Chr5 1 26975502"), con)
write.table(gff, con, sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
close(con)

bin_start <- seq(r0, r1, by = 50); bin_mid <- bin_start + 24.5
tss <- sapply(gene_def, function(g) if (g$strand == "+") min(g$exons) else max(g$exons))
rna_signal <- function(tissue) {
  s <- rep(0.02, length(bin_mid))
  for (g in gene_def) for (k in seq_len(nrow(g$exons))) {
    hit <- bin_mid >= g$exons[k, 1] & bin_mid <= g$exons[k, 2]
    s[hit] <- g[[tissue]] * runif(1, 0.8, 1.2)
  }
  round(s * rgamma(length(s), 15, 15), 2)
}
atac_signal <- function(tissue) {
  s <- rep(0.3, length(bin_mid))
  for (i in seq_along(gene_def)) {
    lvl <- 4 + gene_def[[i]][[tissue]] / 6
    s <- s + lvl * exp(-((bin_mid - tss[i]) / 250)^2)
  }
  if (tissue == "root") s <- s + 14 * exp(-((bin_mid - lead_pos) / 200)^2)
  round(s * rgamma(length(s), 20, 20), 2)
}
write_bg <- function(values, file) {
  bg <- data.frame(chrom = "Chr5", start = bin_start - 1, end = bin_start + 49, value = values)
  write.table(bg, file.path(starter, file), sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE)
}
write_bg(atac_signal("root"), "atac_root.bedGraph")
write_bg(atac_signal("leaf"), "atac_leaf.bedGraph")
write_bg(rna_signal("root"), "rna_root.bedGraph")
write_bg(rna_signal("leaf"), "rna_leaf.bedGraph")

snp_pos <- sort(unique(c(lead_pos, round(runif(420, r0, r1)))))
snp_logp <- 8.6 * exp(-abs(snp_pos - lead_pos) / 3500) + rexp(length(snp_pos), 2.2)
snp_logp[snp_pos == lead_pos] <- 11.3
gwas <- data.frame(variant = sprintf("Chr5_%d", snp_pos), chrom = "Chr5", position = snp_pos,
                   ref = sample(c("A", "C", "G", "T"), length(snp_pos), TRUE),
                   p_value = signif(10^-snp_logp, 3))
gwas$alt <- vapply(gwas$ref, function(r) sample(setdiff(c("A", "C", "G", "T"), r), 1), "")
gwas <- gwas[, c("variant", "chrom", "position", "ref", "alt", "p_value")]
write.csv(gwas, file.path(starter, "association.csv"), row.names = FALSE)
cat("Locus: lead variant at", lead_pos, "; ", nrow(gwas), "variants\n")
