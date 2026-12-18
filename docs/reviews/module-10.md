# Module 10 teaching-depth review

Instructor-facing. Status: **review** (18 December 2026). The second Bioconductor module, built following [decision 0006](../decisions/0006-genomics-focus-modules-8-12.md): a peak-annotation case study reworked from the legacy GenomicRanges lecture and its assignment 8, and a variant-annotation assignment that places the module 6 EMS screen on an annotated assembly.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/10-genomic-ranges.qmd` (rewritten) | Replaces the 30-minute draft "Trace an interval boundary"; `08-genomic-ranges.html` still redirects here. "A first look": one minus-strand gene whose promoter is found two ways, 5 kb apart, with no warning from either line. |
| Concepts guide | `website/lessons/10-genomic-ranges/concepts.qmd` | About 3,600 words, one section per inventory row: the two conventions, `IRanges`/`GRanges`, accessors and `Rle`, subsetting, intra-range operations and the strand, inter-range operations and `coverage()`, overlaps and `Hits`, nearest features, `seqinfo` and `trim`, `GRangesList` and introns, set operations, reading BED and GFF3, extracting sequence, an arrow plot of ranges, finding help, and what to check in assistant-written interval code. Runs GenomicRanges and Biostrings in webR from `https://bioc.r-universe.dev`. |
| Practice | `website/exercises/interval-checks.qmd` (new) | 16 graded exercises (9 Core), from a BED conversion and the width-1 case to `promoters()`, a `Hits` object, `reduce()`, a seqlevels repair, `trim()` and introns from exons; one investigation (a function with a coordinate fault and a strand fault) and local practice. |
| Case study | `case-study.qmd` | 200 simulated ChIP-seq peaks against 536 genes. The peak file is Ensembl-style (`1`) and the annotation UCSC-style (`Chr1`), so the first overlap query returns zero hits; then the strand-aware promoter rule is compared with "2000 bases to the left of each gene". |
| Assignment | `assignment.qmd` | Annotate the module 6 EMS variants, starter `variant-annotation-0.1.0`, server repository `10-variant-annotation`. Manual: check the annotation, place one variant on a codon by hand; agent: the annotation function and the codon consequence; manual: tests, the EMS signature, the three verdicts; tutor: the report. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheet by theme, a seven-point checklist for any interval analysis, a messages-and-symptoms table, self-check list. 22 slides with prediction steps. |
| Data | `data-raw/module-10/make_intervals.R`, `make_variants.R`, `case_study_reference.R` | Case study: five chromosomes totalling 4.6 Mb, 536 genes, 200 peaks (110 planted at TSSs, 40 in gene bodies, 50 intergenic), with one gene near each chromosome end so that promoters need trimming. Assignment: a 700 kb assembly, 197 genes with 2–4 exons, and 38 variants chosen by running the classifier over candidate sites. All simulated; the scripts are the record. |

Legacy coverage: L10 (*GenomicRanges*) and its assignment 8 are covered at the same depth or deeper. Every row of the inventory that was `—` or `◐` is now `✓`. Added beyond the legacy material: the seven-point check, the width-1 BED case, the splice-site flag, the EMS signature check, and the comparison of the two promoter rules as a number.

**One deviation.** `rtracklayer` has no WebAssembly build, so the browser pages read BED and GFF3 with `read.delim()` and convert the coordinates explicitly. For this module that is an improvement — the conversion is the subject — and `rtracklayer::import()`/`export()` are named, shown and left at [Read]{.level-r} for desktop use. The server environment has `rtracklayer` installed.

## Reference results

- **Case study.** 200 peaks, 536 genes, 4.6 Mb in five chromosomes. BED widths match `chromEnd - chromStart`; the wrong conversion inflates all 200 by one base. The sequence-name mismatch gives 0 hits; after the fix, 151 peak-gene overlaps. 5 of 536 promoter windows leave their chromosome (4 below 1, 1 past an end). Strand-aware promoters (2000 up, 200 down): **135** peaks (67.5%); the naive left-of-gene rule: **81** (40.5%), missing 59 and inventing 5. Classes: 135 promoter, 46 gene body, 19 intergenic. Median distance to the nearest TSS 33.5 bases, 135 within 500; 23 peaks change nearest gene if the TSS is taken as the lowest coordinate. Genes cover 1,716,714 bases, 37.3% of the genome, with no gene-gene overlaps. A 5 kb window raises the promoter count to 147; 133 of 536 genes have a peak in their promoter.
- **Assignment** (`tests/fixtures/assignments/variant_annotation.R`, checked by `scripts/check_assignment_refs.R`): 38 calls — 17 coding (8 missense, 6 synonymous, 3 stop gained), 4 UTR, 8 intronic (3 of them at splice sites), 3 promoter, 6 intergenic. 36 are of EMS type; the 2 that are not are both in the parent `col`. The candidates resolve to a gained stop (`TA2G00210`, Q112*, m01), a splice-donor variant (`TA3G00320`, m02) and a synonymous change (`TA3G00210`, A43A, m01 — the red herring). All 197 genes' coding sequences start with ATG, end with a stop, are divisible by three and have no internal stop; mean protein 174 aa.

## Checks

- `scripts/check_all.sh`: lint, metadata, the 16 exercise solutions against their checks, the hub example, and the module 10 assignment reference.
- `scripts/check_all.sh full`: render without warnings, links and anchors, starter archive (`variant-annotation-0.1.0.zip`, 248 KB), slide overflow (22 slides fit).
- Every code box of the Concepts guide, the case study and the practice page was run in a desktop R with GenomicRanges 1.64.0 and its output compared with the prose.
- `scripts/check_site.py` now accepts `.bed` and `.gff3` as public data files.
- The browser test covers the module 10 hub, the Concepts guide loading GenomicRanges in webR, the case-study hit count, two practice exercises, the starter download and its setup check, and the narrow layout. Its waits for webR results are 300 s here rather than the usual 120 s.
- `environment.yml` gained `bioconductor-genomicranges`, so the site build and the reference checks have it in CI.

## Not yet tested

- The assignment has not been worked end to end by a student with OpenCode on the server; the reference solution is mine, and task 3's scope may be larger than two hours allows for someone who has not met `GRangesList`.
- The server's `r-course-bioc` environment has not been checked for `rtracklayer` since module 9 was installed; the summary's further reading assumes it is there.
- Whether the 60-minute estimate for the Concepts guide holds with two large webR packages loading on classroom laptops.

## Questions for the reviewer

1. **Is 536 genes and 200 peaks the right size for the case study?** It is dense enough to be realistic and small enough to run in webR, but the genome fraction in genes (37%) is higher than *Arabidopsis*, which makes the intergenic class small (19 peaks). A sparser genome would give a more even split at the cost of a bigger file.
2. **Task 3 asks the agent for two functions at once.** In module 9 the equivalent task asked for one script in steps. Is the extra scope right here, given that students have had an agent task before, or should `place_variants()` be split from `read_annotation()`?
3. **The red herring.** `TA3G00210` carries only a synonymous change, and the candidate note says it is "a neighbour of the mapping interval". Is that fair, or too easy to spot from the note alone rather than from the data?
