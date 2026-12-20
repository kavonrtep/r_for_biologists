# Reference solution of the E2 assignment (gene-family-tree starter), run from
# the starter folder. Writes results/ and leaves the key objects in the environment.
suppressPackageStartupMessages({
  library(ape)
  library(ggtree)
  library(ggplot2)
})
dir.create("results", showWarnings = FALSE)

# Task 1: build and root.
aln <- read.FASTA("data/ntl_alignment.fasta")
n_seq <- length(aln)
n_sites <- ncol(as.matrix(aln))
d <- dist.dna(aln, model = "K80")
unrooted <- nj(d)
tree <- ladderize(root(unrooted, outgroup = "MpNTL", resolve.root = TRUE))
stopifnot(is.rooted(tree))
write.tree(tree, "results/ntl_tree.nwk")

# Task 2: midpoint against outgroup.
mid <- phangorn::midpoint(unrooted)
clade_1 <- c("AtNTL1", "AtNTL2", "SlNTL1", "VvNTL1", "OsNTL1", "ZmNTL1", "SbNTL1")
clade_2 <- c("AtNTL3", "SlNTL2", "VvNTL2", "OsNTL2a", "ZmNTL2a", "SbNTL2a",
             "OsNTL2b", "ZmNTL2b", "SbNTL2b")
mono <- c(outgroup_1 = is.monophyletic(tree, clade_1), outgroup_2 = is.monophyletic(tree, clade_2),
          midpoint_1 = is.monophyletic(mid, clade_1), midpoint_2 = is.monophyletic(mid, clade_2),
          outgroup_early = is.monophyletic(tree, c("MpNTL", "SmNTL")),
          midpoint_early = is.monophyletic(mid, c("MpNTL", "SmNTL")))

# Task 3: orthologs and duplications.
sl2_clade <- extract.clade(tree, getMRCA(tree, c("SlNTL2", "AtNTL3")))$tip.label
at_ortholog_sl2 <- grep("^At", sl2_clade, value = TRUE)
at_dup <- is.monophyletic(tree, c("AtNTL1", "AtNTL2"))
grass_a <- is.monophyletic(tree, c("OsNTL2a", "ZmNTL2a", "SbNTL2a"))
grass_b <- is.monophyletic(tree, c("OsNTL2b", "ZmNTL2b", "SbNTL2b"))

# Task 4: bootstrap.
set.seed(42)
build <- function(x) root(nj(dist.dna(x, model = "K80")), outgroup = "MpNTL", resolve.root = TRUE)
support <- boot.phylo(tree, as.matrix(aln), build, B = 200, quiet = TRUE)
tree$node.label <- support
clade_tips <- vapply(seq_along(support), function(i)
  paste(sort(extract.clade(tree, Ntip(tree) + i)$tip.label), collapse = ","), "")
support_tab <- data.frame(support = support, tips = clade_tips)
support_tab <- support_tab[order(support_tab$support), ]

# Task 5: metadata and figure.
genes <- read.csv("data/ntl_genes.csv")
genes$gene <- sub("\\.1$", "", genes$gene_model)
missing_from_table <- setdiff(tree$tip.label, genes$gene)
stopifnot(length(setdiff(genes$gene, tree$tip.label)) == 0)
info <- genes[, c("gene", setdiff(names(genes), "gene"))]
resp <- as.matrix(genes[, c("root_log2fc", "shoot_log2fc")])
rownames(resp) <- genes$gene
p <- ggtree(tree) %<+% info +
  geom_tiplab(aes(colour = group), size = 3, offset = 0.005) +
  geom_nodelab(aes(label = label), size = 2.3, hjust = 1.3, vjust = -0.5) +
  xlim(0, 0.75)
fig <- gheatmap(p, resp, offset = 0.12, width = 0.25, colnames_angle = 30, font.size = 3) +
  scale_fill_gradient2(low = "steelblue", mid = "white", high = "firebrick", name = "log2 FC")
ggsave("results/ntl_tree.png", fig, width = 8, height = 6, dpi = 150)
