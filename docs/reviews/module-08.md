# Module 08 teaching-depth review

Instructor-facing. Status: **review** (17 December 2026). Rebuilt toward molecular biology and genomics following [decision 0006](../decisions/0006-genomics-focus-modules-8-12.md): simulated molecular examples for the statistics, and a real single-cell RNA-seq subset of the *Arabidopsis* root tip for the multivariate part and the assignment.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/08-statistics-reporting.qmd` (rewritten) | Merges the two first-draft lessons; `08-statistics-several-variables.html`, `06-statistics-reporting.html` and `09-complex-analysis.html` redirect to it. "A first look": the same qPCR data give p = 0.006 with wells as replicates and p = 0.16 with plants. |
| Concepts guide | `website/lessons/08-statistics-reporting/concepts.qmd` | About 7,300 words, base R only. One section per inventory row: the experimental unit, description (skewed foci counts), simulation, SE and intervals (coverage simulated), tests and p-values (null histogram), paired designs (*FRK1* after flg22), rank tests, chi-square and Fisher, effect size vs p-value, formulas, linear models (reporter, genotype × ABA, interaction), diagnostics, correlation (MYB36 vs CASP1 across and within cell types), many tests (Bonferroni vs BH), normalisation, distances, hierarchical clustering and heatmaps, k-means, PCA and MDS, broom (aware), reporting, and statistics with an assistant. The multivariate sections use `data/root_slice.csv`: 160 real cells of four cell types and 40 genes (`data-raw/root-atlas/make_concepts_slice.R`). |
| Practice | `website/exercises/statistics-checks.qmd` (new) | 17 graded exercises (9 Core), from counting the replicates to the variance explained; one investigation (batch confounding) and local practice. |
| Case study | `case-study.qmd` | Which genes respond to heat? Simulated RNA-seq, 2,000 genes, 12 samples. Libraries were made in two batches that are partly confounded with heat (A: 4 control + 2 heat; B: 2 control + 4 heat), and the expression columns are in a different order from the sample sheet. PC1 is the batch and PC2 the heat; a model with the batch finds more heat genes than t-tests. |
| Assignment | `assignment.qmd` | Cell types in the root tip, starter `root-cells-0.1.0`, server repository `08-root-cells`. Real data: 1,583 genes × 1,980 cells, metadata rows shuffled. Manual: align, filter by mitochondrial fraction, write tests for the normalisation; agent: PCA and clustering; collaborator: marker tests with BH; tutor: explain a result. The student names clusters from markers. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheet, a checklist for every statistical result, messages and symptoms, self-check list. 22 slides with prediction steps. |

Legacy coverage: L06 (DESeq2 lecture: aligning samples with the annotation, the motivation for variance-stabilising transformations, PCA, MDS, sample distances, heatmaps, adjusted p-values) and L07 (heatmaps and clustering) are covered at the same depth or deeper. The DESeq2 model itself and its VST belong to E1. L08 (Quarto reporting) is covered in module 6 and in the Reporting section. The first drafts' extras were not carried over: the plant-visit report (practised in modules 5 and 6), the DESeq2 count example (E1), the tree-tip example (E2) and the command-line PCA script (module 6); the reasons are in the inventory.

## Reference results

- **Concepts.** qPCR: wells p = 0.006, plants p = 0.16; report 0.73 cycles (95% CI −0.42 to 1.89). *FRK1*: unpaired p = 0.55, paired 0.0035. Many tests: raw 182 calls (82 false), Bonferroni 16, BH 85 (4 false). PCA of the root slice: PC1 36.0%, PC2 13.9%. Raw-count PC1 vs library size r = 0.42; normalised 0.012.
- **Case study.** PCs 42.9, 20.6, 4.9, 4.6%; PC1–batch 0.97, PC2–heat −0.84. HSP101 about 55-fold. BH: t-tests 105 genes, model with batch 131; all 12 known heat genes found. With unmatched columns: 0 genes.
- **Assignment** (`tests/fixtures/assignments/root_cells.R`, checked by `scripts/check_assignment_refs.R`): 109 cells removed at 5% mitochondrial reads, 1,871 kept; PC1 15.5%, PC2 9.5%; Ward on 15 PCs with k = 9 gives clean root cap, endodermis, phloem and xylem clusters; 18 detected markers pass FDR 5%.

## Checks

- `scripts/check_all.sh`: lint, exercise solutions, Concepts and case-study examples, assignment reference.
- The browser test covers the module 8 hub, the Concepts guide, a case-study result, two practice exercises, the root-cells starter download and its setup check, the old addresses, and the narrow layout.

## Not yet tested

- Load time of the Concepts guide in webR on student laptops (base R only, a 30 KB CSV).
- Whether 2 hours is enough for the assignment with OpenCode on real data.
- The server repository `08-root-cells` has not been created yet.

## Questions for the reviewer

1. **Depth.** The Concepts guide is long (about 60 minutes). Are linear models with an interaction at the right level (Read) for this group, or should they be Aware?
2. **Single-cell in the core.** The assignment uses real single-cell data with base R only. Is naming clusters from markers a fair task for module 8, with the full Bioconductor workflow left to E10?
3. **Batch in the case study.** The batch is partly confounded with heat. Is the step from t-tests to `lm(y ~ batch + treatment)` too fast before E1?
