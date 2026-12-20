# Extension E2 teaching-depth review

Instructor-facing. Status: **review** (20 December 2026, ticket B27). Phylogenetic trees in R with ape and ggtree, rewritten from the legacy lecture L12 and its assignments. The legacy examples used virus sequences; E2 replaces them with two invented plant gene families simulated along known trees, so every answer can be checked.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/e2-phylogenetics.qmd` | Self-study table as in E1. "A first look": one small tree rooted on an outgroup and at the midpoint, with different clades. |
| Concepts guide | `website/lessons/e2-phylogenetics/concepts.qmd` | One section per inventory row; browser examples with ape and ggtree. The midpoint example is a render-time chunk, because phangorn does not load in webR. |
| Practice | `website/exercises/tree-checks.qmd` | 9 graded exercises (5 Core): Newick, node numbers, rooting, extracting a clade, a non-monophyletic group, pruning with a typo, colours by `match()`, a Jukes–Cantor distance, an ortholog; one investigation (midpoint by hand) and local tasks. |
| Case study | `case-study.qmd` | *PRL* family, 13 genes, 720 sites. A colleague's midpoint-rooted tree calls the fast-evolving *AtPRL3* "ancestral". Students test it against the species tree, find that the midpoint lies on the *AtPRL3* branch, rebuild the tree (K80 + NJ), root it on the moss gene, read orthologs (*AtPRL1* for *OsPRL1*) and paralogs, add bootstrap support, and draw expression with `gheatmap()`. They also draw the tip-order trap with base R. |
| Assignment | `assignment.qmd` | Optional, not handed in. Starter `gene-family-tree-0.1.0`: *NTL* family, 18 genes, 900 sites. The tasks cover choosing the outgroup, comparing it with the midpoint root, a name that misleads (*AtNTL3*, not *AtNTL2*, is the ortholog of *SlNTL2*), bootstrap support, a metadata table with `.1` isoform suffixes and one missing gene, and a ggtree figure. |
| Summary | `summary.qmd` | Cheat sheets, an eight-point checklist, messages and symptoms, a self-check list. |
| Data | `data-raw/e2-phylogenetics/make_data.R` | Both families; the true trees follow the accepted species tree (grape and poplar sister to *Arabidopsis*, tomato outside). The script checks that NJ recovers each true topology (RF = 0). |

**No slides**, as in E1.

**Infrastructure.** `environment.yml` and the student and server Bioconductor environment (`website/assets/environments/r-course-bioc.yml`) gain `r-phangorn`. **The server environment still needs it installed.** In webR, ggtree loads only from `bioc.r-universe.dev` plus `cran.r-universe.dev`: with `repo.r-wasm.org`, its tidytree is too old. phangorn fails in webR (`fastmatch.so` does not load), so pages list only ape, ggtree and ggplot2.

## Legacy coverage

L12 topics are all covered:

- reading and writing trees;
- plotting with ape (types, tip colours);
- the `phylo` structure with a numbered diagram;
- rooting, ladderizing, pruning;
- MRCA and clade extraction;
- ggtree layouts, annotation, highlighting;
- metadata with `%<+%` and `as.treedata`/`full_join`;
- time-calibrated trees with `mrsd` and the branch-length units check (raised from Aware to Read);
- `gheatmap`, `pivot_wider` and the alignment pitfalls.

**Changed:** the virus data sets of the lecture and assignments are not used. **Added:**

- reading a tree by shared ancestry;
- building a tree from an alignment;
- distance models;
- the bootstrap;
- midpoint rooting and its failure;
- orthologs and paralogs.

## Reference results

- **Case study:** the colleague's midpoint root lies on the *AtPRL3* branch (longest path *AtPRL3*–*PpPRL* 1.322, half 0.661 = the branch length). K80 distances from *OsPRL1*: 0.252 (*AtPRL1*), 0.483 (*AtPRL2*), 1.235 (*AtPRL3*). With the outgroup root, *PRL1* and *PRL2* are monophyletic; in the colleague's tree, *PRL2* is not. Bootstrap (100, seed 1): every clade 100 except *AtPRL1*+*PtPRL1* at 93, the same in webR and desktop R.
- **Assignment** (`tests/fixtures/assignments/gene_family_tree.R`, in `scripts/check_assignment_refs.R`): clades I and II under both roots; the midpoint root joins *MpNTL* and *SmNTL*, and the outgroup root does not. *AtNTL3* is the ortholog of *SlNTL2*; the duplications are in *Arabidopsis* (*AtNTL1/2*) and in grasses (a/b). Lowest support (200, seed 42): 94 (*AtNTL1*, *AtNTL2*, *VvNTL1*) and 192 (*AtNTL3*, *VvNTL2*). *SbNTL2b* is missing from the table.

## Open questions for the instructor

1. **Invented gene families instead of the legacy virus data.** Simulation gives a known answer and keeps the examples in plant molecular biology. A real family (for example from PLAZA) could replace the assignment's data later.
2. Assignment optional and not handed in, as in E1.
3. No slides.

## Checks

- `scripts/check_all.sh`: lint, metadata, the 9 exercise solutions, every browser cell of the Concepts guide and case study, the hub example, and the assignment reference.
- Browser screenshots: the midpoint example, the `mrsd` time tree, the case study's bootstrap labels and both heatmaps (`gheatmap` and the misordered base-R version).
