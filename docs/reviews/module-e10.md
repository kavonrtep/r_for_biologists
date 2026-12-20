# Extension E10 teaching-depth review

Instructor-facing. Status: **review** (20 December 2026, ticket B28). Single-cell RNA-seq with Bioconductor, a new module with no legacy source, planned in [decision 0006](../decisions/0006-genomics-focus-modules-8-12.md) as the full workflow behind the single-cell thread of modules 8 and 12. The emphasis is on errors that pass silently: a quality filter that removes a cell type, a UMAP read as a map, a whole-tissue comparison of a mutant that lacks a cell type, cells used as replicates, and a genotype confounded with a batch.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/e10-single-cell.qmd` | Self-study table as in E1–E4. "A first look": endodermis 11–14% of cells in two wild-type samples, 0.0–0.1% in two *shr-2* samples. |
| Concepts guide | `website/lessons/e10-single-cell/concepts.qmd` | One section per inventory row, on the module 8 root-tip subset (1,980 cells, authors' lineage labels). Render-time chunks with scuttle, scran, scater and bluster: the object, QC (255 cells flagged at 3.2% mitochondrial, 77 of them root cap), normalisation, 727 HVGs, PCA, Louvain clusters at k = 5, 15, 50 (22, 14, 10 clusters; ARI 0.57, 0.71, 0.69), two UMAPs, known markers per cluster, `scoreMarkers()`. Browser boxes (base R and Matrix) on the 160-cell module 8 slice: sparse storage, normalisation and PCA before and after, and a pseudoreplication simulation (cell-level test about 80% false positives, plant-level about 5%). |
| Practice | `website/exercises/singlecell-checks.qmd` | 10 graded exercises (6 Core): cell table in count order, size factors and `log2(x + 1)`, a MAD threshold, which type a filter removes, pseudobulk sums, a minimum of 20 cells, composition per sample, the biological part of the variance, a sparse matrix, a confounded design. One investigation (the simulation with other settings) and local tasks on the server. |
| Case study | `case-study.qmd` | *shr-2* against the wild type (5 and 2 samples). Per-sample QC; UMAP by genotype; composition from all 70,000 cells (endodermis 11.0–14.1% against 0.0–0.1%, xylem and phloem pole pericycle to 0.5% or less); the colleague's whole-root edgeR (3,069 genes; CASP1 −9.1 log2); cell-level tests (1,084 genes in the cortex, 34 between two groups of wild-type plants) against pseudobulk (0); pseudobulk within cell types with a 20-cell minimum (cortex 4,681 genes; CASP1 "down" because wild-type cortex holds ambient endodermis RNA); 63 genes significant in all five large cell types, the two *shr-2* samples correlating 0.99 with each other, AT2G15555 only in *shr-2*: a possible batch. |
| Assignment | `assignment.qmd` | Optional, not handed in. Starter `root-mutants-0.1.0` (same six files). *scr-4* against the wild type: endodermis reduced to 2.1–2.2%, not lost; MYB36 up 3.9 log2 units in the *scr-4* cortex and SCR down 3.3 in its endodermis-like cells, consistent with a single layer of mixed identity. |
| Summary | `summary.qmd` | Cheat sheets, checks before believing a result, messages and symptoms, a self-check list. |
| Data | `data-raw/e10-single-cell/` | Built from the GEO per-sample matrices; the README records the samples, the labelling and the checks. |

**No slides**, as in E1–E4.

**Infrastructure.** The site build now needs SingleCellExperiment, scuttle, scater, scran, sparseMatrixStats, bluster, edgeR and uwot (added to `environment.yml`). `sparseMatrixStats` was missing from the course's Bioconductor environment: without it `fixedPCA()` fails on sparse counts. It is added to `website/assets/environments/r-course-bioc.yml`; the classroom server still needs `install-course-environments.sh` and a new lock file.

## Data choices

- **Real data, as decision 0006 asks.** The root-tip subset of module 8 has one sample, so it cannot show a comparison between conditions. The Oliva and Lister drought samples (Zenodo) are 4–9 GB Seurat objects each and do not fit in memory. Shahan et al. (2022) publish small per-sample count matrices with replicate samples of two cell-identity mutants, which is what the module needed.
- **Labels are the course's.** The authors' annotations are only in the 6–45 GB atlas objects. Each cell is labelled by Spearman correlation with the lineage profiles of the root-tip subset. This is taught as reference-based annotation and stated on the pages and in the starter README. The labels reproduce the expected biology (no endodermis in *shr-2*, a reduced one in *scr-4*).
- **Batches are unknown.** GEO does not record which samples were processed together. The case study uses that honestly: genotype may be confounded with a batch, and changes within cell types are reported as candidates.

## Coverage

Every concept of the inventory row (`SingleCellExperiment` structure; QC metrics and doublets; normalisation; HVGs; PCA; graph clustering; UMAP and t-SNE at Aware; markers and annotation; pseudobulk differential expression and why cells are not replicates) is taught at its level. Added: sparse matrices, ambient RNA, composition per sample, and confounding with a batch.

## Reference results

- **Concepts:** see the table above; all numbers are printed by the page itself.
- **Case study:** numbers above, printed by the page.
- **Assignment** (`tests/fixtures/assignments/root_mutants.R`, in `scripts/check_assignment_refs.R`): cells discarded per sample 40, 15, 13, 34, 37, 35, 15; endodermis 11.0–14.1% and 2.1–2.2%; cortex 2,676 genes (MYB36 +3.9), endodermis 6,194 (SCR −3.3); cell-level test 1,304 genes in the cortex; 31 genes in all five large cell types; *scr-4* samples correlate 0.96.

## Open questions for the instructor

1. **Data.** The case study uses Shahan et al. (2022) rather than more of the Oliva and Lister atlas. Acceptable as the "real data" of decision 0006?
2. **Labels.** Course-made labels by correlation with the root-tip subset, rather than the authors' annotation. Acceptable, or should the authors' labels be obtained (their atlas objects need a machine with about 64 GB of memory)?
3. **Server.** Install `sparseMatrixStats` on the server (`install-course-environments.sh`, then export the lock), before students use E10 or module 8's scran steps.
4. No slides (as in E1–E4).

## Checks

- `scripts/check_all.sh`: lint, metadata, the 10 exercise solutions, the hub example, and the assignment reference.
- Concepts guide and case study rendered; every number in the prose compared with the printed output.
