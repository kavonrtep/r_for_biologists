# Data

Real single-cell RNA-seq data from one sample of pooled root tips of *Arabidopsis thaliana* Col-0, a subset made for this course: 220 cells were taken from each of the nine lineages, so the numbers of cells per lineage reflect the sampling, not the root. Do not edit these files.

## root_counts.rds

Raw counts as a sparse matrix (class `dgCMatrix` from the `Matrix` package; load the package before `readRDS()`): 1,583 genes in rows (TAIR identifiers such as `AT3G54220`), 1,980 cells in columns (`cell0001` to `cell1980`). Each value is the number of RNA molecules (UMIs) of a gene detected in a cell. Most values are zero.

## root_cells.csv

One row per cell, **in a different order from the matrix columns**:

| Column | Meaning |
|---|---|
| `cell_id` | Matches the column names of the matrix |
| `barcode` | The cell's barcode in the original data |
| `lineage`, `cell_type` | The cell lineage and the finer cell type assigned by the authors of the data, by comparison with a reference atlas |
| `label_score` | The authors' confidence in that label, 0 to 1 |
| `umap_1`, `umap_2` | The authors' UMAP coordinates of the cell (for plotting only) |
| `total_counts` | Molecules detected in the cell over **all** 22,179 genes: the library size |
| `detected_genes` | Genes with at least one molecule, over all genes |
| `pct_mito` | Percentage of the cell's molecules from mitochondrial genes; high values often mean a damaged cell |
| `pct_plastid` | Percentage from plastid genes (close to zero in roots) |

## root_genes.csv

One row per gene, in the order of the matrix rows: `gene_id`, `symbol` (gene name; empty for 430 genes, and a few symbols belong to more than one gene), `known_marker` (`TRUE` for 19 genes known from the literature to mark root cell types), `variable_rank` (rank among the most variable genes of the whole sample, empty otherwise) and `mitochondrial` (`TRUE` for the 71 mitochondrial genes).

The known markers include *SMB*, *BRN1* and *FEZ* (root cap), *WER* and *GL2* (non-hair epidermis), *COBL9*, *EXPA7* and *RSL4* (root-hair epidermis), *SCR*, *MYB36* and *CASP1* (endodermis), *SHR*, *TMO5*, *VND6* and *VND7* (stele, xylem), *APL* and *SUC2* (phloem), and *PLT1* and *WOX5* (stem-cell niche).

## Source

Oliva, M. and Lister, R. (2025). *Single-cell atlas of the Arabidopsis root tip – part 2*. Zenodo. [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065). Licence CC BY 4.0. Sample RL4209 (Col-0, roots grown through agar); the course kept 220 random cells from each of the authors' nine lineages and 1,583 genes. How the subset was made: `data-raw/root-atlas/` in the course repository.

All cells come from **one** sample of pooled root tips. The cells are many observations of that sample, not independent biological replicates.
