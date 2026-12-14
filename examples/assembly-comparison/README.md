# Compare assembly contiguity from the command line

Both hypothetical assemblies in `data/assemblies.tsv` span 20 bases. They contain invented lengths. Each record belongs to one assembly and one contig. Contig IDs can recur across assemblies. Read the lengths for A and B separately, then calculate N50 and L50 by hand. Which assembly appears more contiguous by those metrics?

From the directory containing `assemblyQC/` and `assembly-comparison/`, activate the [software environment](../assemblyQC/README.md) and install the worked package with `R CMD INSTALL assemblyQC`. Then run the commands below from that same directory. Once the package is installed, both runs work offline.

```bash
cd assembly-comparison
Rscript --vanilla compare.R data/assemblies.tsv all-contigs
Rscript --vanilla compare.R data/assemblies.tsv minimum-5 5
```

Each command creates a new directory with `metrics.csv` and `retained-lengths.png`. The output directory must have an existing parent. Use a fresh name for each run. Input is a tab-separated table with headers `assembly`, `contig`, and `bases`. Each assembly and contig pair must be unique. Lengths and the optional minimum are positive whole numbers of bases. The default minimum is 1, and contigs exactly at the minimum are retained. The command stops if any assembly would lose every contig, so a results table always includes every input assembly.

| Minimum (bp) | Assembly | Contigs | Total (bp) | N50 (bp) | L50 (contigs) |
|---|---|---|---|---|---|
| 1 | A | 3 | 20 | 10 | 1 |
| 1 | B | 4 | 20 | 6 | 2 |
| 5 | A | 2 | 18 | 10 | 1 |
| 5 | B | 3 | 17 | 6 | 2 |

The plot stacks points where lengths are tied. Locate B's two 6 bp contigs and count the points in each row. Which assembly lost more bases after filtering? Compare the change in total length with the change in N50. State what further evidence you would need to assess assembly completeness or correctness.

From this directory, run `Rscript --vanilla check.R` for the acceptance checks. For a capstone, add a third synthetic assembly with a hand-calculated result and explain what changes when the threshold removes its smallest contig.
