# Run the reference solutions in tests/fixtures/assignments against fresh copies of the
# starters, and check the numbers that the assignment pages and review notes quote.
#   Rscript --vanilla scripts/check_assignment_refs.R
fixtures <- normalizePath("tests/fixtures/assignments")
starters <- normalizePath("starters")

in_copy <- function(starter, code) {
  dir <- file.path(tempfile("assignment-ref-"), starter)
  dir.create(dir, recursive = TRUE)
  file.copy(list.files(file.path(starters, starter), full.names = TRUE, all.files = TRUE, no.. = TRUE),
            dir, recursive = TRUE)
  old <- setwd(dir)
  on.exit({ setwd(old); unlink(dirname(dir), recursive = TRUE) })
  code()
}
quietly <- function(file) invisible(capture.output(source(file, local = new.env())))

in_copy("tdna-genotyping", function() {
  quietly(file.path(fixtures, "clean_genotypes.R"))
  seg <- as.matrix(read.csv("results/segregation.csv", row.names = 1))
  stopifnot(identical(rownames(seg), c("ess1-1", "ess1-2", "ess1-3")),
            all.equal(unname(round(seg, 1)), rbind(c(32.3, 67.7, 0), c(34.2, 65.8, 0), c(22.9, 50, 27.1))))
  clean <- readRDS("data/derived/genotypes_clean.rds")
  stopifnot(nrow(clean) == 12, sum(is.na(clean$wt)) == 1)
})
cat("Module 2 reference: ess1-1 and ess1-2 give no homozygotes; ess1-3 segregates 22.9 : 50 : 27.1.\n")

in_copy("nanopore-run", function() {
  env <- new.env()
  invisible(capture.output(source(file.path(fixtures, "nanopore_run.R"), local = env)))
  stopifnot(all(file.exists(c("results/hours_base.png", "results/length_time.png", "results/reached_fraction.png",
                              "results/run_figure.pdf", "results/run_figure.png"))),
            isTRUE(all.equal(round(env$slope, 2), -1.78)),
            all.equal(round(env$final$final[match(env$methods, env$final$method)], 3), c(1, 1, 1, 0.435)))
  medians <- tapply(env$reached$hours, env$reached$method, median)[env$methods]
  stopifnot(all.equal(as.vector(round(medians, 1)), c(18.9, 26.4, 50.0, 65.8)))
})
cat("Module 5 reference: 80 reached, 13 not reached, 3 failed; slope -1.78 h per kb; quick prep reaches 43.5%.\n")

in_copy("plastid-ddpcr", function() {
  dir.create("data/raw", recursive = TRUE)
  file.rename(c("wells.csv", "samples.csv"), c("data/raw/wells.csv", "data/raw/samples.csv"))
  suppressMessages(quietly(file.path(fixtures, "copy_number.R")))
  cn <- read.csv("results/copy_number.csv")
  stopifnot(nrow(cn) == 12, all(cn$plants == 3), file.exists("results/copies_by_age.png"),
            round(cn$mean_copies[cn$accession == "Col-0" & cn$age_days == 14]) == 1090)
  change <- sapply(split(cn, cn$accession), function(a)
    round(a$mean_copies[a$age_days == 28] - a$mean_copies[a$age_days == 14]))
  stopifnot(identical(unname(change[c("C24", "Col-0", "Cvi-0", "Ler-0")]), c(-681, -465, -59, -607)))
})
cat("Module 6 reference: 3 wells excluded; Col-0 at 14 days 1090 copies; change to 28 days -681, -465, -59 (Cvi-0), -607.\n")

in_copy("root-cells", function() {
  env <- new.env()
  invisible(capture.output(sys.source(file.path(fixtures, "root_cells.R"), envir = env)))
  with(env, {
    stopifnot(sum(removed_by_lineage) == 109, ncol(counts) == 1871,
              isTRUE(all.equal(round(100 * variance_explained[1:2], 1), c(15.5, 9.5))),
              length(marker_ids) == 18, all(marker_tests$fdr < 0.05),
              all(file.exists(c("results/clusters.csv", "results/marker_tests.csv", "results/pca_clusters.png"))))
    # Clean clusters: root cap, endodermis, phloem and xylem.
    stopifnot(agreement["1", "rootcap"] == 185, agreement["4", "endodermis"] == 197,
              agreement["8", "phloem"] == 134, agreement["9", "xylem"] == 82)
  })
})
cat("Module 8 reference: 109 cells removed at 5% mitochondrial; 1871 kept; PC1 15.5%, PC2 9.5%; 18 markers pass FDR 5%.\n")
in_copy("guide-design", function() {
  env <- new.env()
  invisible(capture.output(sys.source(file.path(fixtures, "guide_design.R"), envir = env)))
  with(env, {
    stopifnot(nrow(sites) == 160, sum(sites$strand == "+") == 77, sum(sites$strand == "-") == 83,
              sum(!sites$gc_ok) == 41, sum(sites$polyt) == 13, nrow(keep) == 107,
              sum(keep$off1 > 0) == 3, sum(keep$off3 > 0) == 8,
              all(keep$frameshift_truncates), sum(!is.na(keep$stop_del3) & keep$stop_del3 < n_codon - 1) == 3,
              sum(keep$early_cut) == 43, nrow(best) == 43,
              file.exists("results/candidate_guides.csv"))
    # The three guides of module 7: only g2, the worst in the editing data, fails the rules.
    stopifnot(all(tested$found), identical(tested$passes_design, c(TRUE, FALSE, TRUE)),
              identical(unname(tested$off1), c(0L, 1L, 0L)))
  })
})
cat("Module 9 reference: 160 PAM sites, 107 pass GC and TTTT, 3 have a 1-mismatch off-target, 43 pass every rule; g2 is the only tested guide the rules reject.\n")
in_copy("variant-annotation", function() {
  env <- new.env()
  invisible(capture.output(sys.source(file.path(fixtures, "variant_annotation.R"), envir = env)))
  with(env, {
    region_counts <- table(out$region)
    stopifnot(nrow(out) == 38,
              identical(as.integer(region_counts[c("coding", "intergenic", "intron",
                                                   "promoter", "UTR")]),
                        c(17L, 6L, 8L, 3L, 4L)),
              sum(region_counts) == 38)
    effects <- table(out$effect)
    stopifnot(identical(as.integer(effects[c("missense", "splice_site",
                                             "stop_gained", "synonymous")]),
                        c(8L, 3L, 3L, 6L)))
    # EMS damage is G>A or C>T; the only exceptions are in the unmutagenised parent.
    stopifnot(sum(out$ems) == 36, all(out$sample[!out$ems] == "col"))
    verdict <- function(g) unique(na.omit(out$effect[!is.na(out$gene_id) & out$gene_id == g]))
    stopifnot(verdict("TA2G00210") == "stop_gained",   # the real candidate
              verdict("TA3G00320") == "splice_site",   # needs RNA to settle
              verdict("TA3G00210") == "synonymous",    # the red herring
              file.exists("results/variant_annotation.csv"))
  })
})
cat("Module 10 reference: 38 variants, 17 coding (8 missense, 6 synonymous, 3 stop gained), 3 at splice sites, 36 of EMS type; the three candidates are a stop, a splice site and a synonymous change.\n")
in_copy("contig-stats", function() {
  pkgload::load_all(file.path(fixtures, "contigstats"), quiet = TRUE)
  files <- sort(list.files("data/raw", pattern = "\\.fasta$", full.names = TRUE))
  stopifnot(length(files) == 4)

  # Ranked as the FASTA files come, the scaffolded assembly wins; ranked by
  # the contigs that were actually determined, it is last.
  records <- vapply(files, function(p) assembly_summary(record_lengths(p))$n50_bp,
                    numeric(1))
  contigs <- compare_assemblies(files, genome_size = 200000)
  stopifnot(
    names(which.max(records)) == "data/raw/asm_scaffolded.fasta",
    identical(contigs$assembly,
              c("asm_hifi", "asm_nanopore", "asm_illumina", "asm_scaffolded")),
    identical(round(contigs$n50_bp), c(21967, 9347, 2272, 2272)),
    identical(contigs$l50, c(3L, 7L, 32L, 32L)),
    identical(round(contigs$ng50_bp), c(21967, 8321, 2071, 2071)))

  # Every assembly accounts for the same 180,000 determined bases, and only
  # the scaffolded one carries gaps.
  stopifnot(all(contigs$total_bp == 180000),
            identical(contigs$gap_runs > 0, c(FALSE, FALSE, FALSE, TRUE)),
            contigs$gap_bases[4] == 25570)

  # Splitting at gaps must not lose a determined base.
  for (path in files) {
    stopifnot(sum(contig_lengths(path)) ==
                sum(record_lengths(path)) - gap_summary(path)$gap_bases)
  }

  # The scaffolded assembly holds exactly the short-read contigs.
  stopifnot(identical(sort(contig_lengths("data/raw/asm_illumina.fasta")),
                      sort(contig_lengths("data/raw/asm_scaffolded.fasta"))))
})
cat("Module 11 reference: by record N50 the scaffolded assembly leads with 23,367 bp; by contig N50 the HiFi assembly leads with 21,967 bp (L50 3) and the scaffolded one falls to 2,272 bp, holding exactly the 101 short-read contigs.\n")

in_copy("cell-explorer", function() {
  invisible(capture.output(source("scripts/check_setup.R", local = new.env())))
  suppressPackageStartupMessages(library(shiny))
  stopifnot(inherits(shinyAppDir("."), "shiny.appobj"))   # the starter app builds as received
  file.copy(file.path(fixtures, "cell_explorer", c("app.R", "R", "tests")), ".", recursive = TRUE, overwrite = TRUE)
  res <- as.data.frame(testthat::test_dir("tests/testthat", reporter = "silent", stop_on_failure = TRUE))
  stopifnot(sum(res$failed) == 0, sum(res$nb) >= 38)
})
cat("Module 12 reference: MYB36 at <= 5% mitochondrial reads keeps 1871 cells; endodermis 216 cells, 81.9% expressing.\n")

in_copy("airway-dex", function() {
  invisible(capture.output(source("scripts/check_setup.R", local = new.env())))
  env <- new.env()
  suppressMessages(invisible(capture.output(sys.source(file.path(fixtures, "airway_dex.R"), envir = env))))
  stopifnot(env$n_simple == 2713, env$n_blocked == 4030, identical(env$pct, c(41, 26)),
            all(env$known_tab$log2FoldChange > 2.5), all(env$known_tab$padj < 1e-15),
            env$n_twofold == 999, env$n_lfc1 == 243, file.exists("results/dex_results.csv"))
})
cat("E1 reference: 2713 genes with ~ treatment, 4030 with ~ cell_line + treatment; the six confirmed genes up 2.6 to 4.5 log2 units; 999 significant and twofold, 243 by lfcThreshold = 1.\n")

in_copy("gene-family-tree", function() {
  invisible(capture.output(source("scripts/check_setup.R", local = new.env())))
  env <- new.env()
  suppressMessages(invisible(capture.output(sys.source(file.path(fixtures, "gene_family_tree.R"), envir = env))))
  stopifnot(env$n_seq == 18, env$n_sites == 900,
            identical(unname(env$mono), c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE)),
            identical(env$at_ortholog_sl2, "AtNTL3"), env$at_dup, env$grass_a, env$grass_b,
            identical(env$support_tab$support[1:2], c(94, 192)),
            identical(env$support_tab$tips[1:2], c("AtNTL1,AtNTL2,VvNTL1", "AtNTL3,VvNTL2")),
            identical(env$missing_from_table, "SbNTL2b"),
            file.exists("results/ntl_tree.nwk"), file.exists("results/ntl_tree.png"))
})
cat("E2 reference: clades I and II under both roots; AtNTL3 is the ortholog of SlNTL2; least support 94/200 (Arabidopsis with grape, clade I) and 192/200 (clade II); SbNTL2b has no data.\n")

in_copy("locus-figure", function() {
  invisible(capture.output(source("scripts/check_setup.R", local = new.env())))
  env <- new.env()
  suppressMessages(invisible(capture.output(sys.source(file.path(fixtures, "locus_figure.R"), envir = env))))
  stopifnot(env$n_genes == 6, env$n_exons == 15, env$lead$position == 20035000,
            identical(env$nearest_by_body, "ATPP2C-L"), identical(env$promoter_gene, "ATLRR4"),
            env$genes$upstream_of_tss[env$genes$name == "ATLRR4"] == 1200,
            env$atac_at_lead[["root"]] > 5 * env$atac_at_lead[["leaf"]],
            env$rna["root", "ATLRR4"] > 50, env$rna["root", "ATPP2C-L"] < 2,
            file.exists("results/locus.png"), file.exists("results/zoom.png"))
})
cat("E3 reference: lead variant at Chr5:20,035,000; nearest gene ATPP2C-L (301 bp), but 1,200 bp upstream of ATLRR4, in a root-only ATAC peak; ATLRR4 is the root-expressed gene.\n")

in_copy("primer-ci", function() {
  setup <- capture.output(source("scripts/check_setup.R", local = new.env()))
  stopifnot(identical(setup, c("The data are present: 8 primers, 4 tests.", "Next: bash scripts/make_history.sh")))
  env <- new.env()
  suppressMessages(invisible(capture.output(sys.source(file.path(fixtures, "primer_ci.R"), envir = env))))
  tm_after <- setNames(env$tm_changed$tm_after, env$tm_changed$name)
  final <- env$final
  stopifnot(identical(env$branches, c("gc-clamp", "main", "salt-correction")),
            identical(env$failed_on_main, "gc_content does not depend on letter case"),
            all(env$report_before$tm[env$report_before$name %in% c("RD29A_R", "PP2A_R")] == 31.3),
            identical(tm_after[c("RD29A_R", "PP2A_R")], c(RD29A_R = 51.8, PP2A_R = 53.8)),
            env$tm_salt_buggy == 98.5,
            identical(env$conflicted, c("R/primers.R", "tests/testthat/test-primers.R")),
            !env$accept_both_parses,
            nrow(final) == 8, setequal(names(final), c("name", "length", "gc", "tm", "tm_salt", "clamp")),
            final$tm_salt[final$name == "DREB2A_F"] == 48.7,
            nrow(env$tests_final) == 6, all(env$tests_final$failed == 0), !any(env$tests_final$error))
})
cat("E4 reference: the letter-case test fails on main (RD29A_R and PP2A_R at 31.3 C, then 51.8 and 53.8 C); tm_salt of DREB2A_F 98.5 C on Ana's branch, 48.7 C fixed; Ben's merge conflicts in two files, and Accept Both breaks the tests; six tests pass at the end.\n")

in_copy("root-mutants", function() {
  setup <- capture.output(source("scripts/check_setup.R", local = new.env()))
  stopifnot(identical(setup, "The data are present: 3600 cells, 2181 genes, 9 samples."))
  env <- new.env()
  suppressMessages(suppressWarnings(invisible(capture.output(
    sys.source(file.path(fixtures, "root_mutants.R"), envir = env)))))
  stopifnot(identical(as.vector(env$discarded), c(40L, 15L, 13L, 34L, 37L, 35L, 15L)),
            identical(env$endo_pct$WT, c(11, 14.1)), identical(env$endo_pct$`scr-4`, c(2.1, 2.2)),
            sum(env$cortex$FDR < 0.05) == 2676, sum(env$endodermis$FDR < 0.05) == 6194,
            round(env$cortex["AT5G57620", "logFC"], 1) == 3.9, env$cortex["AT5G57620", "FDR"] < 0.01,
            round(env$endodermis["AT3G54220", "logFC"], 1) == -3.3,
            env$n_cell_level == 1304, length(env$everywhere) == 31,
            env$sample_cor["sc_25", "sc_36"] == 0.96,
            all(file.exists(c("results/umap.png", "results/composition.png", "results/cortex_scr4_vs_wt.csv"))))
})
cat("E10 reference: endodermis 11-14.1% of wild-type cells, 2.1-2.2% in scr-4; cortex 2676 genes (MYB36 up 3.9 log2), endodermis 6194 (SCR down 3.3); 1304 by the cell-level test; 31 genes in all five large cell types.\n")
