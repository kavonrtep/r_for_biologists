source("assemblyQC/R/metrics.R")
summary <- assembly_stats(c(2, 8, 10))
lengths <- read.delim("assembly-comparison/data/assemblies.tsv")
stopifnot(summary$total_bp == 20,
          summary$n50_bp == 10,
          summary$l50 == 1,
          identical(sort(unique(lengths$assembly)), c("A", "B")),
          all(file.exists(c("environment.yml", "assemblyQC/inst/shiny/app.R"))))
cat("Package source, app, and two synthetic assemblies are ready.\n")
