# Extension E3 teaching-depth review

Instructor-facing. Status: **review** (20 December 2026, ticket B27). Genome tracks in R, rewritten from the legacy lecture L11 (Gviz, trackViewer). The figures are built mainly with ggplot2 and patchwork, which students know from module 5 and which run in the browser. Gviz and trackViewer are taught at Read, with examples evaluated when the site is built.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/e3-genomic-visualization.qmd` | Self-study table as in E1 and E2. "A first look": exon numbers from the left and from the 5′ end of a minus-strand gene. |
| Concepts guide | `website/lessons/e3-genomic-visualization/concepts.qmd` | One section per inventory row. Browser examples cover axes, features, gene models with strand, coverage and normalisation, `coverage()` on ranges, patchwork stacks (aligned, and deliberately misaligned), zoom and highlight, and a Manhattan-style track with a density. Render-time Gviz uses the case study's data; render-time trackViewer draws a lollipop plot. |
| Practice | `website/exercises/track-checks.qmd` | 8 graded exercises (5 Core): exons by strand, BED widths, normalising, `coord_cartesian` (checked on the plot object), the deleted exon, Mb labels, windows, log with zeros; one investigation (free against fixed x scales) and local Gviz/trackViewer tasks. |
| Case study | `case-study.qmd` | CRISPR deletion of exon 3 of the invented minus-strand gene *ATPK7*. A colleague says the deletion failed and the gene is up-regulated. Students find that the colleague counted exons from the left, place the guides from BED, normalise coverage (raw 1.68 → 0.94), build an aligned figure and a zoom, and quantify per exon. The in-frame (117 bp) consequence is discussed. |
| Assignment | `assignment.qmd` | Optional, not handed in. Starter `locus-figure-0.1.0`: GFF3 genes, four bedGraphs (ATAC and RNA, root and leaf), association results for root length. The lead variant is nearest to *ATPP2C-L* but 1.2 kb upstream of the minus-strand *ATLRR4*, in a root-only ATAC peak, and *ATLRR4* is the root-expressed gene. |
| Summary | `summary.qmd` | Cheat sheets, a seven-point checklist, messages and symptoms, a self-check list. |
| Data | `data-raw/e3-genomic-visualization/make_data.R` | Both data sets; `options(scipen = 100)` keeps coordinates out of scientific notation in the bedGraphs. |

**No slides**, as in E1 and E2.

**Infrastructure.** `environment.yml` and `website/assets/environments/r-course-bioc.yml` gain `bioconductor-gviz` and `bioconductor-trackviewer`, installed in `.conda` without changing R (4.5.3) or any installed package. **The server's Bioconductor environment still needs both packages.** In webR, Gviz fails at namespace load and trackViewer at `dyn.load`, so pages list only ggplot2, patchwork and GenomicRanges.

## Legacy coverage

L11 topics are all covered:

- Gviz axis, annotation, ideogram, gene-region, sequence and data tracks;
- choosing the region and zooming;
- data-track types and display parameters;
- trackViewer.

**Changed:**

- The legacy CpG-island data and the Hi-C/TAD interaction example are not used.
- Interaction plots are at Aware, with the reason recorded in the inventory.
- `IdeogramTrack` is described, not run, because it downloads from UCSC at build time.

**Added:**

- the ggplot2 and patchwork route;
- exon numbering by strand;
- normalisation;
- alignment as an explicit rule;
- densities along a chromosome;
- genome browsers;
- a table of mistakes.

## Reference results

- **Case study:** exon 3 of *ATPK7* at Chr3:1,206,851–1,206,967 (117 bp). The colleague's third exon is exon 4. The guides are 131 bp left and 119 bp right of exon 3. The gene's raw coverage ratio (mutant/wild type) is 1.68, and 0.94 per million (libraries 20.4 and 36.7 million reads). Per exon, exon 3 has a ratio of 0.02 and the others 0.93–1.03 (exon 4: 1.03).
- **Assignment** (`tests/fixtures/assignments/locus_figure.R`, in `scripts/check_assignment_refs.R`):
  - 6 genes and 15 exons; lead variant Chr5:20,035,000, p = 5.0 × 10⁻¹².
  - Nearest gene body *ATPP2C-L* (301 bp); the variant is 1,200 bp upstream of the *ATLRR4* TSS.
  - ATAC at the variant: root 9.9, leaf 0.4 CPM.
  - RNA over exons in root and leaf: *ATLRR4* 69.0 and 2.6; *ATPP2C-L* 0.9 and 38.6.

## Open questions for the instructor

1. **ggplot2 first, Gviz at Read.** The legacy lecture taught Gviz as the main tool. The new order lets students build every track themselves in the browser, and keeps Gviz for reading and for local work. Raise Gviz to Write if you prefer.
2. **Hi-C interaction plots at Aware.** Raise them if a capstone needs them.
3. Assignment optional and not handed in; no slides (as in E1 and E2).

## Checks

- `scripts/check_all.sh`: lint, metadata, the 8 exercise solutions, every browser cell, the hub example, and the assignment reference.
- Browser screenshots: the aligned and misaligned stacks, the zoom with highlight, the chromosome-wide track, the case study's aligned figure, zoom and guide placement. The reference solution's two figures were checked as PNGs.
