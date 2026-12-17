# Arabidopsis root-tip single-cell subset

Real single-cell RNA-seq data for module 08 (multivariate analysis), module 12 (the single-cell explorer app) and extension E10. It is the course's only real dataset; the other modules use simulated data. [Decision 0006](../../docs/decisions/0006-genomics-focus-modules-8-12.md) explains why.

## Source

- **Dataset:** Marina Oliva and Ryan Lister, *Single-cell atlas of the Arabidopsis root tip – part 2*, Zenodo, 2025, [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065). Raw reads: ENA [PRJEB100815](https://www.ebi.ac.uk/ena/browser/view/PRJEB100815).
- **Manuscript:** *An environmentally responsive dichotomy in cell lineages of the root*, by the same group, which describes the samples.
- **File used:** `object_RL4209_col_through_agar.rds` (914 MB, md5 `18390bc2588b26ed45019b30cad4094e`), a Seurat object of one Col-0 root-tip sample (roots grown through agar) with 8,066 cells and 22,179 genes. Each cell carries the authors' predicted lineage and cell type and their reference UMAP coordinates.
- **Licence:** [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The subset is a changed version: cells sampled, genes selected, columns renamed and quality metrics added.

Credit line for pages and archives that use the data:

> Root-tip single-cell data from Oliva and Lister (2025), [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065), CC BY 4.0; subset by the R for Biologists course.

## What the subset contains

[`build_subset.R`](build_subset.R) makes three files, kept in [`website/assets/root-atlas/`](../../website/assets/root-atlas/) so that webR pages and starters can use them:

| File | Contents |
|---|---|
| `root_counts.rds` | Raw UMI counts as a sparse `dgCMatrix` (`Matrix` package): 1,583 genes × 1,980 cells, 23% non-zero. Rows are TAIR gene IDs, columns are `cell0001`–`cell1980`. |
| `root_cells.csv` | One row per cell: `cell_id`, the original `barcode`, the authors' `lineage` and `cell_type` labels and their `label_score`, the authors' UMAP coordinates `umap_1` and `umap_2`, and quality metrics calculated on all 22,179 genes: `total_counts`, `detected_genes`, `pct_mito`, `pct_plastid`. |
| `root_genes.csv` | One row per gene: `gene_id`, `symbol`, `known_marker`, `variable_rank` (rank among the 1,500 most variable genes, empty otherwise) and `mitochondrial`. |

How the subset was chosen:

- **Cells:** 220 at random from each of the authors' 9 lineages (cortex, endodermis, epidermis, phloem, phloem pole pericycle, procambium, root cap, xylem, xylem pole pericycle). Equal numbers keep the rare stele lineages visible; low-quality cells stay at their original rate.
- **Genes:** the 1,500 most variable genes of the whole sample (scran `modelGeneVar`), 19 known cell-type markers from the literature (for example SCR, MYB36, WER, COBL9, APL, VND7, SMB), the 5 strongest data-driven markers of each authors' cell type, and all 71 mitochondrial genes, for quality control.
- **Symbols:** the first TAIR symbol in `org.At.tair.db`, replaced by the usual name for the known markers.

Because the counts cover only the selected genes, column sums of `root_counts.rds` are smaller than `total_counts`. Use `total_counts` as the library size.

## Rebuilding

The build needs SeuratObject, Matrix, SingleCellExperiment, scuttle, scran and org.At.tair.db, which are not in the course environment. With a separate Conda environment:

```bash
mamba create -p ./sc-env -c conda-forge -c bioconda r-base=4.5 r-seuratobject \
  bioconductor-singlecellexperiment bioconductor-scuttle bioconductor-scran \
  bioconductor-org.at.tair.db
curl -L -o RL4209.rds \
  "https://zenodo.org/api/records/17411065/files/object_RL4209_col_through_agar.rds/content"
md5sum RL4209.rds    # 18390bc2588b26ed45019b30cad4094e
./sc-env/bin/Rscript build_subset.R RL4209.rds out
```

The sampling uses `set.seed(2026)`. It was built on 17 December 2026 with SeuratObject 5.4.0, scran 1.40.0 and R 4.5.

## Checks on the subset

These results came from the built files and are what the lessons rely on:

- PCA on raw counts: the first component correlates 0.97 with library size; after library-size normalisation and log transformation, 0.08.
- `prcomp(scale. = TRUE)` fails with "cannot rescale a constant/zero column" if genes that are zero in every cell are included; the variable genes avoid this.
- Ward clustering of the first 15 principal components of 500 variable genes separates root cap, cortex, endodermis and epidermis, but mixes the stele lineages.
- scran graph clustering (Louvain, k = 15) on 800 variable genes also separates the stele lineages (phloem, xylem, procambium, the two pericycle types).
- `perCellQCFilters` flags 232 cells for a high mitochondrial fraction; none for library size or detected genes.
- Known markers are highest in the expected lineage: MYB36 and CASP1 in endodermis, APL and SUC2 in phloem, VND7 in xylem, BRN1 and SMB in root cap, COBL9 and EXPA7 in epidermis.
