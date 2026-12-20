# Tasks

This assignment is optional. Work in **collaborator** mode: an assistant may write code you have specified, but you decide what it must do, check it and explain it. Work on the course server with `conda activate r-course-bioc`. Write your analysis in `scripts/analysis.R` (it must run with `Rscript --vanilla scripts/analysis.R` from this folder) and your answers in `notes.md`. Commit after each task. Allow about 2 hours; if you reach the limit, stop and write in `notes.md` where you stopped.

1. **Genes from the GFF3.** Read `data/genes.gff3` as a tab-separated file with nine columns, skipping `#` lines. Make a table of genes (ID, name, start, end, strand) and a table of exons, each with the name of its gene: an exon's `Parent` is an mRNA, and the mRNA's `Parent` is the gene. Check that every exon found its gene. In `notes.md`: how many genes and exons are there, and which genes are on the minus strand?

2. **Signal tracks.** Read the four bedGraph files, convert their starts to 1-based, and check that every bin is 50 bases wide. Combine them into one long table with columns for assay (ATAC or RNA) and tissue.

3. **The locus figure.** Stack, on one x axis covering the whole region: the gene models with names and strand; ATAC signal for root and leaf on one y scale; RNA signal for root and leaf on one y scale; and −log10(p) of the association, with the lead variant marked. Label the axis in Mb with the chromosome and build. Save it as `results/locus.png`. In `notes.md`: describe in two sentences what the figure shows around the association peak.

4. **The lead variant and its genes.** Find the lead variant. For each gene, compute the distance from the variant to the gene body, and the distance upstream of its transcription start site, taking the strand into account. In `notes.md`: which gene is nearest to the variant? In which gene's promoter (within 2 kb upstream of the start) does it lie?

5. **The evidence.** Report the ATAC signal at the lead variant in root and leaf, and the mean RNA signal over the exons of the two genes from task 4 in root and leaf. In `notes.md`: which gene is the better candidate for an effect on root length, and why? What evidence would you still need before calling it the causal gene?

6. **Zoom and wrap-up.** Make a second figure, 10 kb around the lead variant, with the variant marked in every track; save it as `results/zoom.png`. Optional: draw the same zoom with Gviz. Write in `README.md` the command that rebuilds everything, and add an **AI-use statement**: which tools you used, for which tasks, and how you checked the results.

## Without an assistant

Do every task yourself with the Concepts guide, the case study and the ggplot2 and patchwork documentation. Write in your AI-use statement that you worked without assistance.
