# Genomics and single-cell RNA-seq in modules 8–12

Decided 17 December 2026.

## Context

The students specialise in molecular biology and genomics. Modules 2, 4, 5 and 6 were reworked toward that field on 17 December 2026. Modules 8–12 are still first drafts, and the instructor asked for more genomics and molecular biology there, possibly with single-cell RNA-seq. The core has 12 modules and a separate capstone defense, which fill the 12–13 classes, so a new core module would replace an existing one.

Options considered for single-cell RNA-seq:

- **A.** A light thread in the core (the multivariate part of module 8 and the module 12 app), with the full workflow in a new extension module.
- **B.** An extension module only.
- **C.** A core module, made room for by merging modules 11 (packages) and 12 (Shiny).

## Decision

- **Option A.** Single-cell RNA-seq data are the multivariate case of module 8 (normalisation, scaling, PCA, distances, clustering, marker heatmaps) and the data of the module 12 Shiny app. A new extension **E10 `single-cell`** teaches the full workflow (quality control, normalisation, variable genes, PCA, graph clustering, UMAP at awareness level, markers and annotation, pseudobulk differential expression). E10 follows E1 (bulk RNA-seq).
- **Real public data**: a subset of a published single-cell dataset, preferably an *Arabidopsis* root atlas, with its source, licence and preprocessing recorded. This is an exception to the course's habit of simulated data; the provenance must be documented as the capstone rules require.
- **Module 11** keeps the assembly-statistics package.
- **Module 12** becomes a single-cell explorer app (choose a gene, see its expression on the cluster map and per cluster, filter, download), replacing the assembly filter app.

Proposed with the decision, to be confirmed when each module is built:

- Module 8: qPCR and the module 2 reporter for tests and linear models; per-gene tests on an expression matrix for multiple testing and FDR; a bulk expression PCA with a batch confounded with treatment as the case study; clustering root cells and identifying cell types from markers as the assignment.
- Module 9: GC content around transcription start sites (legacy case study); CRISPR guide design with PAM search on both strands, GC and off-target filters, and a frameshift check with `translate()` as the assignment.
- Module 10: peak annotation relative to genes (legacy case study); annotation of the module 6 EMS variants against a GFF (exon, codon change, gene) as the assignment.

## Consequences

- Module 8 gets denser; its statistics and multivariate parts must be balanced within the time budget.
- The dataset must be small enough for webR or the pages fall back to server-side work: about 1,000–2,000 cells and a few hundred to 2,000 genes, preprocessed into a compact file. Its licence must allow redistribution in the course archives.
- Whether webR can load Biostrings, GenomicRanges, SingleCellExperiment and their dependencies must be checked before the Concepts guides are written; where it cannot, the exercises run on the course server and the pages show static output.
- The concept inventory gains E10 and the module 8 and 12 notes; module 12's question thread changes from assembly statistics to the single-cell explorer.
