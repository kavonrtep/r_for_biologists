# Simulated gene-family data for extension module E2 (phylogenetics).
#
# An invented plant gene family, "PRL", with one copy in a moss and a lycophyte
# and two angiosperm clades (PRL-A and PRL-B) from a duplication before monocots
# and eudicots split. In Arabidopsis, PRL-B duplicated again, and the young copy
# (AtPRL3) evolved fast: its long branch pulls the midpoint root onto itself.
# DNA sequences (720 bp) are simulated along the true tree under the Jukes-Cantor
# model, so the true tree is known. Family, gene names and sequences are invented.
#   Rscript --vanilla data-raw/e2-phylogenetics/make_data.R
library(ape)
set.seed(2113)
out <- "website/lessons/e2-phylogenetics/data"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

true_newick <- paste0(
  "(PpPRL:0.15,(SmPRL:0.20,(",
  "(((AtPRL1:0.06,PtPRL1:0.05):0.02,SlPRL1:0.06):0.05,(OsPRL1:0.04,ZmPRL1:0.05):0.06):0.10,",
  "((((AtPRL2:0.04,AtPRL3:0.70):0.04,PtPRL2:0.05):0.03,SlPRL2:0.05):0.05,(OsPRL2:0.05,ZmPRL2:0.04):0.05):0.10",
  "):0.12):0.08);")
true_tree <- read.tree(text = true_newick)
write.tree(true_tree, "data-raw/e2-phylogenetics/true_tree.nwk")

simulate_jc <- function(tree, n_sites) {
  tree <- reorder(tree, "cladewise")
  n_nodes <- Ntip(tree) + tree$Nnode
  seqs <- matrix("", n_nodes, n_sites)
  root <- Ntip(tree) + 1
  seqs[root, ] <- sample(c("a", "c", "g", "t"), n_sites, replace = TRUE)
  for (i in seq_len(nrow(tree$edge))) {
    parent <- tree$edge[i, 1]; child <- tree$edge[i, 2]
    p_change <- 0.75 * (1 - exp(-4 / 3 * tree$edge.length[i]))
    s <- seqs[parent, ]
    hit <- runif(n_sites) < p_change
    s[hit] <- vapply(s[hit], function(b) sample(setdiff(c("a", "c", "g", "t"), b), 1), "")
    seqs[child, ] <- s
  }
  aln <- seqs[seq_len(Ntip(tree)), ]
  rownames(aln) <- tree$tip.label
  as.DNAbin(aln)
}
aln <- simulate_jc(true_tree, 720)
# Stored in alphabetical order, as a sequence database would return them.
aln <- aln[order(rownames(aln)), ]
write.FASTA(aln, file.path(out, "prl_alignment.fasta"))

# Metadata: species, clade by name, and expression (TPM) in four organs. The
# PRL-A genes are root-expressed, PRL-B leaf-expressed; AtPRL3 is pollen-only.
tips <- rownames(aln)
species <- c(At = "Arabidopsis thaliana", Pt = "Populus trichocarpa", Sl = "Solanum lycopersicum",
             Os = "Oryza sativa", Zm = "Zea mays", Sm = "Selaginella moellendorffii",
             Pp = "Physcomitrium patens")
group <- c(At = "eudicot", Pt = "eudicot", Sl = "eudicot", Os = "monocot", Zm = "monocot",
           Sm = "lycophyte", Pp = "moss")
code <- substr(tips, 1, 2)
meta <- data.frame(gene = tips, species = unname(species[code]), group = unname(group[code]))
expr_profile <- function(gene) {
  if (gene == "AtPRL3") return(c(root = 0.5, leaf = 0.8, flower = 3, pollen = 210))
  if (grepl("PRL1$", gene)) return(c(root = 85, leaf = 6, flower = 9, pollen = 1))
  if (grepl("PRL2$", gene)) return(c(root = 7, leaf = 64, flower = 20, pollen = 2))
  c(root = 30, leaf = 25, flower = 12, pollen = 3)
}
expr <- t(vapply(tips, expr_profile, numeric(4)))
expr <- round(expr * exp(rnorm(length(expr), 0, 0.25)), 1)
meta <- cbind(meta, expr)
write.csv(meta, file.path(out, "prl_genes.csv"), row.names = FALSE)

# Check that the alignment recovers the true topology with NJ and K80.
d <- dist.dna(aln, model = "K80")
nj_tree <- nj(d)
rooted <- root(nj_tree, outgroup = "PpPRL", resolve.root = TRUE)
cat("RF distance NJ vs truth:", dist.topo(unroot(rooted), unroot(true_tree)), "\n")
# The colleague's tree: the same NJ tree, rooted at its midpoint, as a
# program without an outgroup would root it.
colleague <- phangorn::midpoint(nj_tree)
colleague$edge.length <- round(colleague$edge.length, 4)
write.tree(colleague, file.path(out, "prl_colleague_tree.nwk"))
cat("Wrote", length(tips), "sequences of", ncol(as.matrix(aln)), "bp\n")

# ---------------------------------------------------------------------------
# Assignment data (starter gene-family-tree): a second invented family, "NTL",
# a nitrate-responsive transporter-like family. Two angiosperm clades from a
# duplication before monocots and eudicots split; a young duplication in
# Arabidopsis (AtNTL1, AtNTL2) in clade I, and a grass duplication (a, b) in
# clade II. Names follow the order of discovery, not the clades: AtNTL3 is the
# ortholog of SlNTL2. No lineage is much faster, so midpoint and outgroup
# rooting agree. The metadata table uses gene models with an isoform suffix
# (".1") and lacks one gene.
set.seed(4417)
starter <- "starters/gene-family-tree/data"
dir.create(starter, recursive = TRUE, showWarnings = FALSE)
ntl_newick <- paste0(
  "(MpNTL:0.18,(SmNTL:0.16,(",
  "((((AtNTL1:0.03,AtNTL2:0.04):0.05,VvNTL1:0.05):0.004,SlNTL1:0.06):0.05,",
  "(OsNTL1:0.05,(ZmNTL1:0.03,SbNTL1:0.03):0.04):0.05):0.09,",
  "(((AtNTL3:0.07,VvNTL2:0.05):0.006,SlNTL2:0.05):0.05,",
  "((OsNTL2a:0.05,(ZmNTL2a:0.03,SbNTL2a:0.025):0.035):0.04,",
  "(OsNTL2b:0.06,(ZmNTL2b:0.03,SbNTL2b:0.035):0.03):0.04):0.05):0.09",
  "):0.10):0.07);")
ntl_true <- read.tree(text = ntl_newick)
write.tree(ntl_true, "data-raw/e2-phylogenetics/ntl_true_tree.nwk")
ntl_aln <- simulate_jc(ntl_true, 900)
ntl_aln <- ntl_aln[order(rownames(ntl_aln)), ]
write.FASTA(ntl_aln, file.path(starter, "ntl_alignment.fasta"))

ntl_tips <- rownames(ntl_aln)
species2 <- c(species, Vv = "Vitis vinifera", Sb = "Sorghum bicolor", Mp = "Marchantia polymorpha")
group2 <- c(group, Vv = "eudicot", Sb = "monocot", Mp = "liverwort")
code2 <- substr(ntl_tips, 1, 2)
clade_one <- grepl("NTL1$", ntl_tips) | ntl_tips == "AtNTL2"
response <- function(gene, one) {
  if (gene %in% c("MpNTL", "SmNTL")) return(c(root_log2fc = 0.8, shoot_log2fc = 0.3))
  if (one) return(c(root_log2fc = 3.2, shoot_log2fc = 1.1))
  c(root_log2fc = 0.2, shoot_log2fc = 1.6)
}
resp <- t(mapply(response, ntl_tips, clade_one))
resp <- round(resp + rnorm(length(resp), 0, 0.35), 2)
ntl_meta <- data.frame(gene_model = paste0(ntl_tips, ".1"), species = unname(species2[code2]),
                       group = unname(group2[code2]), resp)
ntl_meta <- ntl_meta[ntl_meta$gene_model != "SbNTL2b.1", ]
ntl_meta <- ntl_meta[order(ntl_meta$species, ntl_meta$gene_model), ]
write.csv(ntl_meta, file.path(starter, "ntl_genes.csv"), row.names = FALSE)

ntl_nj <- root(nj(dist.dna(ntl_aln, model = "K80")), "MpNTL", resolve.root = TRUE)
cat("NTL: RF distance NJ vs truth:", dist.topo(unroot(ntl_nj), unroot(ntl_true)), "\n")
cat("NTL: midpoint vs outgroup root, same rooted topology:",
    isTRUE(all.equal(phangorn::midpoint(unroot(ntl_nj)), ntl_nj, use.edge.length = FALSE)), "\n")
