args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Usage: Rscript analyse.R input.tsv output.csv")
plants <- read.delim(args[1], colClasses = c(plant = "character"))
traits <- c("height_cm", "leaf_width_mm")
stopifnot(all(c("plant", "habitat", traits) %in% names(plants)),
          !anyNA(plants), !anyDuplicated(plants$plant), nrow(plants) >= 3)
x <- as.matrix(plants[traits])
stopifnot(is.numeric(x), all(is.finite(x)), all(apply(x, 2, sd) > 0))
rownames(x) <- plants$plant
fit <- prcomp(x, scale. = TRUE)
scores <- data.frame(plant = rownames(fit$x), habitat = plants$habitat, fit$x)
write.csv(scores, args[2], row.names = FALSE)
