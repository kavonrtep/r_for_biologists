# Module 09 teaching-depth review

Instructor-facing. Status: **review** (18 December 2026). The first full Bioconductor module, built toward molecular biology and genomics following [decision 0006](../decisions/0006-genomics-focus-modules-8-12.md): a GC-profile case study reworked from the legacy Biostrings examples, and a CRISPR guide-design assignment that revisits the three guides measured in module 7.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/09-sequence-analysis.qmd` (rewritten) | Replaces the 30-minute draft "Audit sequence composition"; `07-sequence-analysis.html` still redirects here. "A first look": one short CDS translated in two frames, reverse-complemented and reversed — three of the four lines run and are wrong. |
| Concepts guide | `website/lessons/09-sequence-analysis/concepts.qmd` | About 3,500 words, one section per inventory row: Bioconductor and BiocManager, sequence classes and indexing (`length()` vs `width()`, `[` vs `[[`), composition and the denominator for ambiguous bases, k-mers, sliding views, reverse complement, frames and `translate()`, pattern search with mismatches and IUPAC codes, FASTA and header repair, pairwise alignment and BLOSUM, multiple alignments and palindromes, BSgenome and TxDb, S4 accessors, finding help, and the four faults to look for in assistant-written sequence code. Runs Biostrings in webR from `https://bioc.r-universe.dev`. |
| Practice | `website/exercises/sequence-checks.qmd` (new) | 17 graded exercises (9 Core), from `length()` against `width()` to a PAM search with `fixed = FALSE`, an off-target count and a name repair; one investigation (a function with a boundary fault and a strand fault) and local practice. |
| Case study | `case-study.qmd` | GC content around transcription start sites in two simulated genomes. The first genome's FASTA headers are Ensembl-style while its TSS table is UCSC-style; windows must be taken in each gene's own orientation. Undoing the strand step leaves the peak intact and destroys the asymmetry. |
| Assignment | `assignment.qmd` | Design guide RNAs for a simulated *PDS3* locus, starter `guide-design-0.1.0`, server repository `09-guide-design`. Manual: inspect the locus, hand-work two PAM sites, write `pam_sites()` with tests; agent: the candidate table for both strands; manual: GC, TTTT and off-target filters; collaborator: the frameshift check with `translate()`; manual: compare with module 7's editing data; tutor: the report. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheet by theme, a seven-point checklist for any sequence analysis, a messages-and-symptoms table, self-check list. 21 slides with prediction steps. |
| Data | `data-raw/module-09/make_sequences.R`, `case_study_reference.R` | Two genomes (2 × 60,000 bp each, 38 genes with a GC gradient around the TSS), the *PDS3* locus (3,000 bp, CDS 801–2000) and a 120,000 bp background with planted near-matches. All simulated; the script is the record. |

Legacy coverage: L09 (*Biostrings and BSgenome*, Parts 1–3, and the two Biostrings examples) is covered at the same depth or deeper. Added beyond it: the denominator audit for `N`, the strand audit, `translate()` and the reading-frame argument, the guide-design work, and the assistant checklist. The legacy toy GC exercise of the old draft is now one practice exercise rather than a lesson.

## Reference results

- **Case study.** Species 1: baseline GC 0.335, peak 0.431 at the TSS, above half-maximum from −95 to +124. Species 2: baseline 0.463, peak 0.659 at +45, above half-maximum from −75 to +226. Downstream minus upstream GC: 0.123 with the strand, 0.010 ignoring it, while the peak only moves from 0.659 to 0.654. 38 windows per species, 601 bases wide, 552 sliding views of 50 bases.
- **Assignment** (`tests/fixtures/assignments/guide_design.R`, checked by `scripts/check_assignment_refs.R`): 160 PAM sites inside the CDS (77 plus, 83 minus); 41 fail the GC rule, 13 contain TTTT, 107 pass both; 3 have a 1-mismatch off-target and 8 within 3; deleting 1 base truncates all 107, deleting 3 only 3 of them; 43 cut in the first third and pass every rule. Of module 7's guides, g1 (GC 0.50, 0 off-targets) and g3 (0.55, 0) pass and g2 (0.30, 1 off-target) fails — matching the measured editing of 59.7%, 77.4% and 37.9%.

## Checks

- `scripts/check_all.sh`: lint, metadata, the 17 exercise solutions against their checks, the hub example, and the module 9 assignment reference.
- `scripts/check_all.sh full`: render, links and anchors, starter archive, slide overflow.
- The browser test covers the module 9 hub, the Concepts guide loading Biostrings in webR, a case-study result, two practice exercises, the guide-design starter download and its setup check, and the narrow layout. Its waits for webR results are 300 s here rather than the usual 120 s.

## Not yet tested

- How long the Concepts guide takes to become usable in webR on a student laptop. In Chromium on the development machine Biostrings loads in about 28 seconds; a slow network or an older laptop may be much worse, and every page of this module pays it once.
- Whether 2 hours is enough for the assignment, which has eight tasks.
- The server repository `09-guide-design` has not been created yet.

## Questions for the reviewer

1. **webR and Bioconductor.** The Concepts guide, the practice and the case study all load Biostrings in the browser. Is that acceptable, or should the module be taught only on the server, with the browser pages kept to base R?
2. **Depth of the assignment.** The guide-design task is eight steps and mixes four assistance modes. Is task 5 (the frameshift check) one step too many for the stop point, and should it move to *going further*?
3. **Simulated sequence.** Both the genomes and the *PDS3* locus are invented, which lets the teaching problems be planted exactly. Does the gain outweigh using a real *Arabidopsis* chromosome slice, which would need a BSgenome download the browser cannot do?
