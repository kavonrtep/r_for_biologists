# Plant trait ordination

**Collaborator mode, 45 minutes.** Six invented plant records illustrate scaling and sample alignment. Each row represents one plant. Heights are in cm and leaf widths in mm. The habitat labels provide context for plotting. Sample sizes and the artificial data do not support an ecological inference.

From this directory, run `Rscript --vanilla analyse.R data/traits.tsv scores.csv`. The output contains each plant ID, habitat, and two principal component scores. Run `Rscript --vanilla tests/check.R` for the acceptance checks. The checks repeat the analysis after reordering the six rows, align the results by plant ID, and compare habitats and scores. Each PCA axis may reverse sign as a whole. Base R suffices.

As a capstone extension, specify a plan for testing how sensitive the ordination is to changing a measurement unit. Ask a collaborator to suggest an alternative plot. Justify the final choice and explain why axis signs can differ between implementations.
