# Draw the front-page motivation figures.
#
# Run from the repository root:
#   Rscript data-raw/front-page/make_figures.R
#
# Reads the committed tables in data-raw/front-page/data/ (rebuilt by
# fetch_data.R) and the course starters, and writes PNGs into
# website/assets/front/. Needs no network access.

suppressPackageStartupMessages({
  library(ggplot2)
  library(Matrix)
})

data_dir <- "data-raw/front-page/data"
out_dir <- "website/assets/front"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Track design colours (website/_track/track.css).
leaf <- "#171f3d"; leaf2 <- "#2f3fb8"; marigold <- "#d9822b"; ink <- "#171f3d"
# Okabe-Ito, distinguishable with the common forms of colour vision deficiency.
okabe <- c("#0072B2", "#D55E00", "#009E73", "#CC79A7", "#E69F00",
           "#56B4E9", "#F0E442", "#999999", "#000000")

theme_front <- function(base_size = 15) {
  theme_minimal(base_size = base_size) +
    theme(text = element_text(colour = ink),
          plot.title = element_text(face = "bold", colour = leaf, size = rel(1.15)),
          plot.subtitle = element_text(colour = "#48517a", size = rel(0.9)),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = "#e1e5f0"),
          strip.text = element_text(face = "bold", colour = leaf),
          plot.background = element_rect(fill = "white", colour = NA),
          plot.margin = margin(12, 14, 10, 12))
}

wrap_text <- function(x, width = 78) paste(strwrap(x, width), collapse = "\n")

save_figure <- function(plot, name, width = 9, height = 5.2) {
  path <- file.path(out_dir, paste0(name, ".png"))
  ggsave(path, plot, width = width, height = height, dpi = 150, bg = "white")
  message(path)
}

# ---- 1. Summaries hide the shape of the data ------------------------------

quartet <- do.call(rbind, lapply(1:4, function(i) {
  data.frame(set = paste("Dataset", i),
             x = datasets::anscombe[[paste0("x", i)]],
             y = datasets::anscombe[[paste0("y", i)]])
}))
stats <- aggregate(cbind(x, y) ~ set, quartet, mean)
stopifnot(all(round(stats$x, 2) == 9), all(round(stats$y, 2) == 7.5))

p1 <- ggplot(quartet, aes(x, y)) +
  geom_smooth(method = "lm", se = FALSE, colour = marigold, linewidth = 0.8, formula = y ~ x) +
  geom_point(size = 2.6, colour = leaf, alpha = 0.9) +
  facet_wrap(~ set, nrow = 1) +
  labs(title = "Four datasets, one summary",
       subtitle = wrap_text("Same mean, same spread, same correlation, same fitted line. Plotting takes one line and tells you which is which."),
       x = NULL, y = NULL) +
  theme_front()
save_figure(p1, "01-see-the-shape", height = 3.6)

# ---- 2. Every observation, not just the average ---------------------------

cells <- read.csv("starters/root-cells/data/root_cells.csv")
counts <- readRDS("starters/root-cells/data/root_counts.rds")
genes <- read.csv("starters/root-cells/data/root_genes.csv")
cells <- cells[match(colnames(counts), cells$cell_id), ]
myb36 <- which(genes$gene_id == "AT5G57620")
cells$myb36 <- as.numeric(counts[myb36, ])
cells$detected <- cells$myb36 > 0

shown <- c("endodermis", "cortex", "epidermis", "xylem")
subset_cells <- cells[cells$lineage %in% shown, ]
subset_cells$lineage <- factor(tools::toTitleCase(subset_cells$lineage),
                               levels = tools::toTitleCase(shown))

p2 <- ggplot(subset_cells, aes(lineage, myb36, colour = detected)) +
  geom_jitter(width = 0.28, height = 0.18, alpha = 0.55, size = 1.5) +
  stat_summary(fun = mean, geom = "crossbar", width = 0.55,
               colour = ink, linewidth = 0.4) +
  scale_colour_manual(values = c(`FALSE` = "#b9bfd0", `TRUE` = okabe[2]),
                      labels = c("not detected", "detected"), name = NULL) +
  labs(title = "Every cell, not just the average",
       subtitle = wrap_text("MYB36 molecules in 880 root cells. The bar is the mean; the points show that in the endodermis most cells express it and in xylem almost none do."),
       x = NULL, y = "molecules detected") +
  theme_front() + theme(legend.position = "top")
save_figure(p2, "02-every-observation")

# ---- 3. One line of code, twenty panels -----------------------------------

composition <- read.csv(file.path(data_dir, "proteome_composition.csv"))

p3 <- ggplot(composition, aes(topt_c, fraction)) +
  geom_point(size = 1.5, colour = leaf2, alpha = 0.85) +
  geom_smooth(method = "lm", se = FALSE, colour = marigold,
              linewidth = 0.6, formula = y ~ x) +
  facet_wrap(~ residue, nrow = 4, scales = "free_y") +
  labs(title = "One line of code, twenty panels",
       subtitle = wrap_text("Each amino acid against the growth temperature of 13 microbes. Some residues rise with temperature, some fall, most do neither."),
       x = "optimal growth temperature (°C)", y = "% of all residues") +
  theme_front(base_size = 13)
save_figure(p3, "03-one-script-many-panels", height = 5.6)

# ---- 4. Proteome composition against growth temperature -------------------

wide <- reshape(composition[, c("organism", "topt_c", "residue", "fraction")],
                idvar = c("organism", "topt_c"), timevar = "residue",
                direction = "wide")
names(wide) <- sub("^fraction\\.", "", names(wide))
wide$ivywrel <- rowSums(wide[, c("I", "V", "Y", "W", "R", "E", "L")])
wide$short_name <- sub("^(\\w)\\w+ ", "\\1. ", wide$organism)
wide <- wide[order(wide$topt_c, wide$ivywrel), ]
# Label one organism per temperature group, so the names never overlap; the
# unlabelled points still show the spread at that temperature.
named <- c("Colwellia psychrerythraea", "Escherichia coli",
           "Geobacillus stearothermophilus", "Thermus thermophilus",
           "Methanocaldococcus jannaschii", "Pyrococcus furiosus")
wide$label <- ifelse(wide$organism %in% named, wide$short_name, "")
wide$label_hjust <- ifelse(wide$topt_c <= 10, 1.12, -0.12)
wide$label_vjust <- 0.4
fit <- cor(wide$topt_c, wide$ivywrel)
message("IVYWREL against Topt: r = ", round(fit, 3), " over ", nrow(wide), " proteomes")

p4 <- ggplot(wide, aes(topt_c, ivywrel)) +
  geom_smooth(method = "lm", se = FALSE, colour = marigold, linewidth = 0.8, formula = y ~ x) +
  geom_point(size = 3.4, colour = leaf, alpha = 0.9) +
  geom_text(aes(label = label, hjust = label_hjust, vjust = label_vjust),
            size = 3.1, colour = "#48517a") +
  scale_x_continuous(limits = c(-22, 142), breaks = seq(0, 100, 25)) +
  labs(title = "Heat-loving proteins look different",
       subtitle = wrap_text(sprintf("Seven residues (I, V, Y, W, R, E, L) against growth temperature in %d microbes, r = %.2f. Counting letters in a FASTA file finds a physical constraint.",
                          nrow(wide), fit)),
       x = "optimal growth temperature (°C)", y = "IVYWREL (% of residues)") +
  theme_front()
save_figure(p4, "04-proteome-temperature")

# ---- 5. The origin of replication, from sequence alone --------------------

skew <- read.csv(file.path(data_dir, "ecoli_gc_skew.csv"))
origin <- skew$position_bp[which.min(skew$cumulative_skew)]
terminus <- skew$position_bp[which.max(skew$cumulative_skew)]
message("Cumulative GC skew: minimum at ", origin, " bp, maximum at ", terminus, " bp")

marks <- data.frame(position_bp = c(terminus, origin),
                    cumulative_skew = c(max(skew$cumulative_skew), min(skew$cumulative_skew)),
                    label = c("terminus", "origin of replication"))

p5 <- ggplot(skew, aes(position_bp / 1e6, cumulative_skew)) +
  geom_line(colour = leaf, linewidth = 0.9) +
  geom_point(data = marks, aes(position_bp / 1e6, cumulative_skew),
             colour = marigold, size = 3.2) +
  geom_text(data = marks, aes(position_bp / 1e6, cumulative_skew, label = label),
            vjust = c(-1.3, 2.1), size = 3.8, colour = ink) +
  scale_y_continuous(expand = expansion(mult = 0.14)) +
  labs(title = "Where the genome starts copying itself",
       subtitle = wrap_text("Cumulative GC skew along the E. coli chromosome. The turning points fall on the origin and terminus of replication, found by counting two bases."),
       x = "position in the genome (Mb)", y = "cumulative GC skew") +
  theme_front()
save_figure(p5, "05-gc-skew")

# ---- 6. Nine cell lineages in one root tip --------------------------------

lineage_names <- c(rootcap = "Root cap", epidermis = "Epidermis", cortex = "Cortex",
                   endodermis = "Endodermis", xpp = "Xylem pole pericycle",
                   ppp = "Phloem pole pericycle", procambium = "Procambium",
                   xylem = "Xylem", phloem = "Phloem")
lineage_colours <- c("Root cap" = "#B8860B", "Epidermis" = "#009E73", "Cortex" = "#0072B2",
                     "Endodermis" = "#D55E00", "Xylem pole pericycle" = "#999999",
                     "Phloem pole pericycle" = "#E69F00", "Procambium" = "#56B4E9",
                     "Xylem" = "#000000", "Phloem" = "#CC79A7")
cells$lineage_label <- factor(lineage_names[cells$lineage], levels = names(lineage_colours))
stopifnot(!any(is.na(cells$lineage_label)))

p6a <- ggplot(cells, aes(umap_1, umap_2, colour = lineage_label)) +
  geom_point(size = 0.8, alpha = 0.85) +
  scale_colour_manual(values = lineage_colours, name = NULL) +
  guides(colour = guide_legend(override.aes = list(size = 2.6), ncol = 2)) +
  labs(title = "One root tip, 1,980 cells", x = NULL, y = NULL) +
  theme_front(base_size = 13) +
  theme(axis.text = element_blank(), legend.position = "right",
        legend.text = element_text(size = rel(0.8)))

p6b <- ggplot(cells[order(cells$myb36), ], aes(umap_1, umap_2, colour = myb36)) +
  geom_point(size = 0.8) +
  scale_colour_gradient(low = "#d5dbe8", high = okabe[2], name = "MYB36") +
  labs(title = "MYB36 marks one of them", x = NULL, y = NULL) +
  theme_front(base_size = 13) +
  theme(axis.text = element_blank(), legend.position = "right")

combined <- patchwork::wrap_plots(p6a, p6b, nrow = 1) +
  patchwork::plot_annotation(
    caption = "Real single-cell data. The same two columns drive both plots; only the colour changes.",
    theme = theme(plot.caption = element_text(colour = "#48517a", size = 11, hjust = 0)))
save_figure(combined, "06-single-cell", width = 11, height = 4.6)

# ---- 7. Clades replacing each other ---------------------------------------

monthly <- read.csv(file.path(data_dir, "sars_clades_monthly.csv"))
monthly$date <- as.Date(paste0(monthly$month, "-01"))

# Keep the clades that ever reach 15% of a month's sequences; the rest are
# pooled. Every month needs a row for every clade, or the areas stack wrongly.
totals <- aggregate(sequences ~ date, monthly, sum)
names(totals)[2] <- "month_total"
monthly <- merge(monthly, totals, by = "date")
monthly$share <- 100 * monthly$sequences / monthly$month_total
major <- unique(monthly$clade[monthly$share >= 15 & monthly$month_total >= 20])
monthly$clade_shown <- ifelse(monthly$clade %in% major, monthly$clade, "other clades")

pooled <- aggregate(share ~ date + clade_shown, monthly, sum)
grid <- expand.grid(date = sort(unique(pooled$date)),
                    clade_shown = unique(pooled$clade_shown),
                    stringsAsFactors = FALSE)
plotted <- merge(grid, pooled, by = c("date", "clade_shown"), all.x = TRUE)
plotted$share[is.na(plotted$share)] <- 0

check <- tapply(plotted$share, plotted$date, sum)
stopifnot(all(abs(check - 100) < 1e-6))

first_seen <- tapply(plotted$date[plotted$share > 0], plotted$clade_shown[plotted$share > 0], min)
ordered <- c(names(sort(first_seen[names(first_seen) != "other clades"])), "other clades")
plotted$clade_shown <- factor(plotted$clade_shown, levels = ordered)
message("Clade panel: ", length(ordered) - 1, " named clades over ",
        length(unique(plotted$date)), " months")

wave_colours <- c(grDevices::hcl.colors(length(ordered) - 1, "Earth"), "#c3c8d6")

p7 <- ggplot(plotted, aes(date, share, fill = clade_shown)) +
  geom_area(colour = "white", linewidth = 0.15) +
  scale_fill_manual(values = setNames(wave_colours, ordered), name = NULL) +
  scale_x_date(date_labels = "%Y", date_breaks = "1 year") +
  scale_y_continuous(expand = c(0, 0)) +
  labs(title = "Evolution, month by month",
       subtitle = wrap_text(paste0("Share of sequenced genomes by clade, Nextstrain open data of ",
                         format(as.Date(monthly$downloaded[1]), "%B %Y"),
                         ". Each wave replaces the one before it."), width = 72),
       x = NULL, y = "% of sequences that month") +
  theme_front() + theme(legend.position = "right", legend.text = element_text(size = rel(0.75)))
save_figure(p7, "07-clade-waves")

# ---- 8. Variants on a gene model ------------------------------------------

gff <- read.delim("starters/variant-annotation/data/raw/annotation.gff3",
                  header = FALSE, comment.char = "#")
names(gff) <- c("chrom", "source", "type", "start", "end", "score", "strand", "phase", "attributes")
truth <- read.csv("data-raw/module-10/calls_truth.csv")

# One gene carrying two EMS variants with different consequences.
gene_id <- "TA2G00340"
gene <- gff[gff$type == "gene" & grepl(paste0("ID=", gene_id), gff$attributes), ]
exons <- gff[gff$type == "exon" & grepl(paste0("Parent=", gene_id), gff$attributes), ]
stopifnot(nrow(gene) == 1, nrow(exons) > 1)

variants <- truth[truth$chrom == gene$chrom &
                    truth$pos >= gene$start & truth$pos <= gene$end, ]
stopifnot(nrow(variants) == 2)
explain <- c(intron = "in an intron: the protein is unchanged",
             stop_gained = "stops the protein early")
variants$label <- paste0(variants$ref, "\u2192", variants$alt, ", ", explain[variants$class])
variants$colour <- ifelse(variants$class == "stop_gained", okabe[2], okabe[3])
message("Gene panel: ", gene_id, " with ", nrow(exons), " exons and ",
        nrow(variants), " variants")

span <- gene$end - gene$start
p8 <- ggplot() +
  geom_segment(aes(x = gene$start, xend = gene$end, y = 0, yend = 0),
               colour = "#8a90a8", linewidth = 0.7) +
  geom_rect(data = exons, aes(xmin = start, xmax = end, ymin = -0.3, ymax = 0.3),
            fill = leaf2, colour = leaf) +
  geom_segment(data = variants, aes(x = pos, xend = pos, y = 0.34, yend = 0.75),
               colour = variants$colour, linewidth = 0.6) +
  geom_point(data = variants, aes(pos, 0.78), colour = variants$colour, size = 4) +
  geom_text(data = variants, aes(pos, 0.92, label = label),
            colour = ink, size = 3.9, hjust = c(1.02, -0.02)) +
  annotate("text", x = gene$start, y = -0.55, hjust = 0, size = 3.6, colour = "#48517a",
           label = paste0(gene_id, ", ", nrow(exons), " exons on the forward strand")) +
  scale_x_continuous(limits = c(gene$start - 0.35 * span, gene$end + 0.35 * span),
                     labels = function(x) format(x, big.mark = ",", trim = TRUE)) +
  scale_y_continuous(limits = c(-0.7, 1.15)) +
  labs(title = "Where a mutation lands decides what it does",
       subtitle = wrap_text("Two EMS mutations in one gene. The coordinates say which falls in an exon, and the sequence says what it does to the protein."),
       x = "position on the chromosome (bp)", y = NULL) +
  theme_front() +
  theme(axis.text.y = element_blank(), panel.grid.major.y = element_blank(),
        panel.grid.minor.x = element_blank())
save_figure(p8, "08-variants-on-gene", height = 4.4)

message("Figures written to ", out_dir)
