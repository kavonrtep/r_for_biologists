# assemblyQC worked example

Install the course software environment from the repository root with `conda env create -f examples/environment.yml`, then activate `r-course-software`. Install the example with `R CMD INSTALL examples/assemblyQC`. Run the app from an R console:

```r
shiny::runApp(system.file("shiny", package = "assemblyQC"))
```

With lengths 10, 8, 2, the table should report three contigs, 20 total bases, N50 of 10, and L50 of one. Raise the minimum to 5 and check for two contigs and 18 bases in the table and download. At 11, verify the empty-selection message. Change the input to a negative or fractional value and check the validation message. N50 describes contiguity and can change when short contigs are removed.

To regenerate function documentation, run `Rscript -e 'roxygen2::roxygenise("examples/assemblyQC")'`. Build from the repository root with `R CMD build examples/assemblyQC` and check the resulting archive with `R CMD check --no-manual assemblyQC_0.1.0.tar.gz`.
