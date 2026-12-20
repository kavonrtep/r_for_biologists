# Capstone: build record

Written 19 December 2026 (B26). Replaces the draft capstone page and briefs, which dated from M3 and still described the course as a set of single-page lessons with invented example data.

## What the capstone is now

| Page | File | Content |
|---|---|---|
| The capstone project | `website/capstone/index.qmd` | What the capstone asks for (a six-row deliverables table), choosing a question, writing a specification (a seven-row table and a worked miniature specification with two tests), data provenance, the milestones, assistance rules, the report, and the four-part defense. Status `review` (was `draft`). |
| Capstone briefs | `website/projects/capstones.qmd` | Four briefs on real public data, each with the question, the data and their terms, a first result to check, the checks to include, what to watch for, and the assumption to defend. |

Both pages are linked from the home page course map, Start here, the assessment page and module 12.

## The four briefs

| Brief | Data | First result, verified locally |
|---|---|---|
| Specificity of known root-cell markers | The module 12 single-cell subset (CC BY 4.0), or the full Zenodo sample | At most 5% mitochondrial reads (1,871 cells), *MYB36* is detected in 177 of 216 endodermis cells (81.9%), score 8.604. The score (best-lineage fraction over the mean of nine) runs from 1 to 9; the 18 defined scores of the known markers run from 3.415 (*SHR*) to 9.000 (*VND6*); *FEZ* is detected in no cell, so its score is undefined; *WOX5* scores 8.661 with its best lineage cortex at 24 of 200 cells (12%), and no lineage label is quiescent centre. Corrected 20 December 2026: the first version claimed a threshold of 0.8 and named *WOX5* as the exception, which the definition cannot give |
| Assembly contiguity within one species | NCBI genome assemblies (public domain) | *S. cerevisiae* GCA_002807125.1: 304 records, scaffold N50 114,510 bp; split at runs of ≥10 N, 367 contigs and contig N50 83,767 bp |
| Proteome composition against growth temperature | UniProt reference proteomes (CC BY 4.0) and TEMPURA (CC BY-NC 3.0) | IVYWREL rises 38.0% → 46.2% from *Colwellia psychrerythraea* (8 °C) to *Pyrococcus furiosus* (100 °C); r = 0.906 over five proteomes, and *Thermus thermophilus* shows the GC confounder (lowest I and K despite 68 °C) |
| SARS-CoV-2 clade succession | Nextstrain open global metadata (CC BY 4.0) | A recent build: 5,123 rows, 2019-12-26 to 2026-11-27, 70 rows with an incomplete date, about four fifths of rows from North America and Europe |

Every download route was tested from this machine on 19 December 2026: the UniProt REST stream, the NCBI Datasets report and FTP, and the Nextstrain metadata file. TEMPURA requires the user to accept a licence in the browser, which the brief says and uses as a provenance exercise. No capstone data are committed to this repository: each brief tells the student to download, document and checksum its data.

## Decisions

- **Real public data, not invented data.** The capstone is the one place in the course where students meet data nobody prepared for them. The briefs therefore name live sources and make provenance a deliverable, which is also why *Data provenance and access terms* was raised from Read to Write in the inventory.
- **No fifth brief on plant traits.** The old ordination and interval briefs used invented example tables in `examples/`; both topics are now taught inside modules 8 and 10, and a capstone that repeats a module exercise is not a capstone. The old growth-threshold brief was the easiest of the four by some way and is gone for the same reason.
- **Comparable difficulty.** Each brief needs an import with a real input contract, one hand-checked result, a confounder that matters biologically, and an assumption worth changing live. The page says to choose by subject, not by difficulty.
- **Milestones live in the week tables.** Weeks 6 to 12 each carry a capstone row in the module hub, charged to the 20-hour capstone allowance rather than the weekly 3 hours, so the schedule shows the capstone instead of only the page describing it.
- **Peer reproduction is out of class** (week 11, with the rehearsal in week 12), because neither class has spare time. The page names what happens when a reproduction fails: the reviewer opens an issue, the student fixes it, and one more run happens before the final session.

## Open questions for the instructor

1. **Reviewer pairing.** The page now says the instructor names each student's reviewer in week 9, and the reviewer confirms access in week 10. Confirm that you will do the pairing.
2. **The defense length** is left to the instructor, as the assessment weights are still a draft. The page says the instructor announces the length and order.
3. **GitHub for the capstone.** The capstone is a private GitHub repository shared with the instructor (decision 0003). Confirm that this works for everyone before week 6, since the server repositories do not cover it.
4. **TEMPURA's licence** (CC BY-NC 3.0) allows sharing with attribution for non-commercial purposes. The brief asks students to record the terms shown at download and check them before making a repository public. (The first version of this record said the data could not be redistributed at all, which overstated the terms.)
5. **The week 8 reply.** The milestones commit you to replying to each *Scope for approval* issue within three days of the request.

## Revision of 20 December 2026

In response to the [review of revision b6a94a0](course-review-2026-12-19-b6a94a0.md) ([response](course-review-2026-12-19-b6a94a0-response.md)): one calendar with evidence due before the next class and 20 hours across weeks 6–12 (2, 2, 2, 4, 4, 2, 4); week 8 separates the request from the reply; reviewers are named in week 9 and confirm access in week 10; a retrieval record can replace committed raw data. The marker brief states the score's range, the undefined case and three things to report per marker, and limits the random comparison to the selected gene set. The assembly brief no longer needs the module 11 package. The proteome brief asks about association, cites Sato et al. (2020) and asks how strains were matched. The clade brief requires one definition of dominance and a rule for incomplete dates.
