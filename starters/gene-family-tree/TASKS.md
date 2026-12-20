# Tasks

This assignment is optional. Work in **collaborator** mode: an assistant may write code you have specified, but you decide what it must do, check it and explain it. Work on the course server with `conda activate r-course-bioc`. Write your analysis in `scripts/analysis.R` (it must run with `Rscript --vanilla scripts/analysis.R` from this folder) and your answers in `notes.md`. Commit after each task. Allow about 2 hours; if you reach the limit, stop and write in `notes.md` where you stopped.

1. **Build and root.** Read the alignment and check the number of sequences and sites. Compute Kimura two-parameter distances, build a neighbour-joining tree, and root it with an outgroup you choose; ladderize it, check `is.rooted()`, and save it as `results/ntl_tree.nwk`. In `notes.md`: which outgroup did you choose, and what evidence outside this tree justifies the choice?

2. **Midpoint against outgroup.** Root the unrooted tree with `phangorn::midpoint()` as well. Test with `is.monophyletic()` whether the flowering-plant genes form two clades (call them I and II) under both roots, and whether the liverwort and lycophyte genes form a clade. In `notes.md`: what do the two roots agree on, and where do they differ? Why does midpoint rooting behave better here than in the case study?

3. **Orthologs and paralogs.** Which *Arabidopsis* gene is the ortholog of tomato *SlNTL2*? Find the two duplications younger than the one between clades I and II: in which lineage did each happen, and which genes did each produce? In `notes.md`: why is *AtNTL2* not the ortholog of *SlNTL2*, despite the name?

4. **Support.** Run a bootstrap with 200 replicates (set a seed), with the same distance, tree method and rooting as task 1, and store the support as node labels. List the two least-supported clades. In `notes.md`: why are those two nodes less supported than the rest, and does this weaken your answer to task 3?

5. **The tree with its data.** Read `data/ntl_genes.csv` and match it to the tips. Check the names in both directions with `setdiff()` before joining, fix what you can, and report what you cannot. Draw the tree with ggtree, tip labels coloured by group, support on the nodes, and a heatmap of the two log2 fold changes beside it; save it as `results/ntl_tree.png`. In `notes.md`: which clade responds to nitrate in roots, and what would you predict for the gene without data?

6. **Wrap-up.** Write in `README.md` the command that rebuilds everything, and add an **AI-use statement**: which tools you used, for which tasks, and how you checked the results.

## Without an assistant

Do every task yourself with the Concepts guide, the case study and the ape help pages. Write in your AI-use statement that you worked without assistance.
