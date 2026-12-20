# Data

Real single-cell RNA-seq data of *Arabidopsis* Col-0 roots, from nine samples of Shahan et al. (2022): five wild type, two *shr-2* and two *scr-4*. The course read each sample's filtered matrix of spliced counts from GEO, labelled every cell by comparison with a reference, and wrote the files below; the script is `data-raw/e10-single-cell/build_data.R` in the course repository.

Shahan R, Hsu C-W, Nolan TM, et al. (2022). A single-cell Arabidopsis root atlas reveals developmental trajectories in wild-type and cell identity mutants. *Developmental Cell* 57: 543–560. [doi:10.1016/j.devcel.2022.01.008](https://doi.org/10.1016/j.devcel.2022.01.008). Data: GEO [GSE152766](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE152766) (samples GSM4626000–GSM4626008), which places no restrictions on their use.

| Sample | GEO | Genotype |
|---|---|---|
| sc_30, sc_31, sc_51, sc_37, sc_40 | GSM4626001, GSM4626002, GSM4626006, GSM4626004, GSM4626005 | wild type (Col-0) |
| sc_52, sc_53 | GSM4626007, GSM4626008 | *shr-2* |
| sc_25, sc_36 | GSM4626000, GSM4626003 | *scr-4* |

## Cell-level files

400 cells drawn at random from each sample, before any filtering, so the low-quality cells stay at their original rate.

| File | Contents |
|---|---|
| `root_mutant_counts.rds` | UMI counts as a sparse `dgCMatrix` (Matrix package): 2,181 genes × 3,600 cells. Rows are TAIR gene IDs, columns `c0001`–`c3600`. |
| `root_mutant_cells.csv` | One row per cell, in the order of the matrix columns: `cell_id`, `sample`, `genotype`, the original `barcode`; quality metrics computed on **all** genes: `total_counts`, `detected_genes`, `pct_mito`, `pct_plastid`; and `ref_lineage` with its `ref_score` (see below). |
| `root_mutant_genes.csv` | One row per gene, in the order of the matrix rows: `gene_id`, `symbol` (first symbol in org.At.tair.db, or the usual name for known markers), `known_marker`, `variable_rank` (rank among the 2,000 most variable genes), `mitochondrial`, `plastid`. |

The genes are the 2,000 most variable (scran `modelGeneVar`, blocked by sample), 23 known root markers and all mitochondrial and plastid genes. Because the matrix has only these genes, its column sums are smaller than `total_counts`: use `total_counts` as the library size.

## Pseudobulk files

Summed counts of **every** cell that has at least 500 detected genes and under 5% mitochondrial UMIs (69,777 of 71,279 cells), for each sample and reference label.

| File | Contents |
|---|---|
| `pseudobulk_counts.rds` | An integer matrix: 22,797 genes (at least 20 counts in total) × 81 columns named `sample.lineage`, for example `sc_30.cortex`. |
| `pseudobulk_samples.csv` | One row per column: `column`, `sample`, `lineage`, `n_cells` (the number of cells summed), `genotype`. |
| `pseudobulk_genes.csv` | One row per gene: `gene_id`, `symbol`. |

## Reference labels

`ref_lineage` is the lineage of the root-tip atlas of Oliva and Lister (2025, [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065), CC BY 4.0; the module 8 data) whose mean expression profile correlates best (Spearman) with the cell, over the 1,492 variable and marker genes both data sets share. `ref_score` is that correlation. The labels are the course's, not the authors': mutant cells with no wild-type equivalent still get the closest wild-type label. Lineages: `cortex`, `endodermis`, `epidermis`, `phloem`, `ppp` (phloem pole pericycle), `procambium`, `rootcap`, `xpp` (xylem pole pericycle), `xylem`.

The samples' processing batches are not recorded in GEO.
