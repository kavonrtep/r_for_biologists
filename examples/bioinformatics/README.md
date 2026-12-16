# Check sequence, interval, and tree assumptions

Create the separate teaching environment with `conda env create -f examples/bioinformatics/environment.yml`. Run `conda run -n r-course-bioinformatics Rscript --vanilla examples/bioinformatics/checks.R` from the repository root.

The checks compare package results with hand-calculated answers from the draft lessons of modules 8–10. The DNA letters and intervals are invented. The all-unknown sequence has no defined GC fraction. Adjacent half-open intervals share zero positions. The toy tree includes arbitrary branch lengths, and the sample table is deliberately shuffled. The script prints the tested package versions for reporting.
