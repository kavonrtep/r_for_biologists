# Extension E1 teaching-depth review

Instructor-facing. Status: **review** (20 December 2026, ticket B27). The first extension module: differential expression with DESeq2, rewritten from the legacy lecture L06 (*pasilla*) and assignment 7 (*airway*).

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/e1-rna-seq.qmd` | Self-study: a "how to work through it" table instead of a class week (PRD 6.3: extensions need no class time boxes). "A first look": the same sample sheet read in two orders. |
| Concepts guide | `website/lessons/e1-rna-seq/concepts.qmd` | About 3,800 words of prose, one section per inventory row. Browser examples in base R, ggplot2 and pheatmap on a small simulated salt experiment (1,000 rice genes, 3 + 3 samples): library sizes, sample alignment, the median of ratios computed by hand (equal to DESeq2's size factors), Poisson against negative binomial, the mean–variance plot, model matrices, a confounded design's rank, MA and volcano plots, a heatmap, a join that duplicates. The DESeq2 calls are `{r}` chunks evaluated at render time (DESeq2 1.50). |
| Practice | `website/exercises/rnaseq-checks.qmd` | 9 graded exercises (5 Core) on the steps around DESeq2: `match()`, factor levels, the filter, a size factor by hand, the log₂ scale, `NA` in `padj`, volcano labels, a confounded design, a duplicating join; one investigation (when the median of ratios breaks) and local tasks with DESeq2. |
| Case study | `case-study.qmd` | Cold stress in *Arabidopsis*, 8 samples in 4 chamber runs, 4,000 genes, simulated with a known answer. Render-time DESeq2. Planted: a sample sheet sorted by condition (50 significant genes, 49 false, COR15A not significant), the alphabetical reference (COR15A at −6.14), a chamber-run effect seen on PC2 and blocked (281 → 348 genes; true positives 280 → 336, false 1 → 12), eight real cold markers as the independent check, a duplicated symbol in the annotation. |
| Assignment | `assignment.qmd` | Optional, not handed in. Real data: the airway experiment (Himes et al. 2014), 4 donors × dexamethasone. Starter `airway-dex-0.1.0` (22,369 genes, 2 MB). Collaborator mode. |
| Summary | `summary.qmd` | Cheat sheets, a seven-point checklist, messages and symptoms, self-check list. |
| Data | `data-raw/e1-rna-seq/` | `make_data.R` (case study), `make_concepts_data.R` (salt), `case_study_reference.R` (every number in the case study), `make_airway_starter.R` (from the Bioconductor `airway` 1.34.0 package). |

**No slides.** Extensions are self-study without a class session, so a discussion deck has no audience. Say if you want one.

**Infrastructure change.** The site environment (`environment.yml`) gains `bioconductor-deseq2`, `r-ape`, `bioconductor-treeio` and `bioconductor-ggtree`: DESeq2 for the render-time chunks of E1, ape and ggtree for the browser examples and exercise checks of E2. `scripts/check_examples.py` now also runs the `{webr}` cells of `eN-*` pages.

## Legacy coverage

Every topic of L06 is covered: loading counts and annotation, aligning the sample order, `DESeqDataSetFromMatrix`, filtering, the reference level, `DESeq()`, `results()` with `alpha`, VST, PCA, MA and volcano plots, a technical covariate in the design, heatmaps of top and significant genes with export, annotation with `org.*.eg.db` and a join. Assignment 7's tasks (airway, `~ cell + dex`, PCA, MA, volcano, heatmap, annotation, the five qPCR-confirmed genes) are all in the new assignment. **Dropped, with reasons:** the MDS and `pairs()` plots (PCA shows the same and is taught once); the interactive plotly and heatmaply versions (left at Aware: they add packages without a new idea). **Added:** the median of ratios by hand, the negative binomial and dispersion, confounding, `NA` in `padj`, `lfcThreshold` against filtering on fold change, technical replicates.

## Reference results

- **Case study** (`data-raw/e1-rna-seq/case_study_reference.R`): 4,000 genes, 17 below 10 reads. Misaligned sheet: 50 significant, 1 true. Default reference: `condition_control_vs_cold`, COR15A −6.14. `~ condition`: 281 significant (280 true, 1 false), 78 `NA` padj. `~ run + condition`: 348 (336 true, 12 false; 224 up, 124 down; 278 at least twofold). PCA 71% and 8%. The eight markers: 2.46 (ERD10) to 6.19 (COR15A).
- **Assignment** (`tests/fixtures/assignments/airway_dex.R`, in `scripts/check_assignment_refs.R`): 2,713 genes with `~ treatment`, 4,030 with `~ cell_line + treatment`; PCA 41% and 26%; DUSP1, FKBP5, KLF15, TSC22D3, PER1 and CRISPLD2 all up, 2.6 to 4.5 log₂ units, padj < 10⁻¹⁵; 999 significant and at least twofold, 243 with `lfcThreshold = 1`.

## Open questions for the instructor

1. **Real or simulated data in the case study?** It is simulated so that the cost of each mistake can be counted against the truth; the real airway data are in the assignment. Swap them if you prefer real data throughout.
2. **The assignment is optional and not handed in.** If you want it handed in like the core assignments, it needs a server repository (`E1-airway-dex`) and a hand-in line.
3. **No slides** (see above).

## Checks

- `scripts/check_all.sh`: lint, metadata, the 9 exercise solutions, every browser cell of the Concepts guide, the hub example, and the airway reference.
- Not added: a browser-journey step for E1. The journey covers the core modules; the E1 pages are covered by the render, link and example checks.
- The Concepts guide and case study render without warnings; the PCA, MA and volcano plots were checked in screenshots.
