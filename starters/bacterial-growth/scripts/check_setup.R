growth <- read.delim("data/growth.tsv")
stopifnot(
  identical(names(growth), c("minutes", "replicate", "od600")),
  nrow(growth) == 8,
  !anyNA(growth),
  anyDuplicated(growth[c("replicate", "minutes")]) == 0,
  all(growth$od600 >= 0)
)
message("Setup passed. Eight observations are ready.")
