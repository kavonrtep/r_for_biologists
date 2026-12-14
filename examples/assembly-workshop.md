# Assembly package and Shiny workshop

Open this extracted folder as a new project in Positron. It contains the worked `assemblyQC` source package, the app that calls it, and two synthetic assemblies for the command-line comparison. All lengths are invented and in base pairs. Follow module 10 to add and test a new metric, then use your installed package in module 11.

From a terminal in this folder, run the base R setup check. For the package and Shiny tasks, create the software environment and activate it.

```bash
Rscript --vanilla check_setup.R
conda env create -f environment.yml
conda activate r-course-software
```

You can reuse the environment if you already created it. The analysis and app run offline once the dependencies are installed. Run package tests from `assemblyQC/` with `Rscript -e 'testthat::test_local()'`. Then return to this workshop folder to build or install your package.

```bash
R CMD build assemblyQC
R CMD check --no-manual assemblyQC_0.1.0.tar.gz
R CMD INSTALL assemblyQC_0.1.0.tar.gz
```

Run `shiny::runApp(system.file("shiny", package = "assemblyQC"))` in the R console. With the default lengths and a minimum of 5 bp, the table should report 2 retained contigs and 18 total bases. The CSV should show the same values. To use the command line, open the README in the `assembly-comparison/` directory and follow its worked runs.

[Module 10](https://kavonrtep.github.io/r_for_biologists/lessons/10-r-packages.html) · [Module 11](https://kavonrtep.github.io/r_for_biologists/lessons/11-shiny.html)
