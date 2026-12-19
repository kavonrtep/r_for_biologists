# Fetch the public data behind the front-page motivation figures.
#
# Run from the repository root with network access:
#   Rscript data-raw/front-page/fetch_data.R
#
# It writes small derived tables into data-raw/front-page/data/, which are
# committed so that make_figures.R runs offline. Raw downloads go to a
# temporary folder and are not kept.
#
# Sources, all public:
#   - UniProt reference proteomes (CC BY 4.0), https://rest.uniprot.org/
#   - E. coli K-12 MG1655 genome GCF_000005845.2 (NCBI, public domain)
#   - Nextstrain open global SARS-CoV-2 metadata (CC BY 4.0),
#     https://data.nextstrain.org/files/ncov/open/global/metadata.tsv.xz
#
# Optimal growth temperatures are rounded values from each strain's published
# description; they are listed in organisms.csv with the proteome identifier.

suppressPackageStartupMessages(library(Biostrings))

out <- "data-raw/front-page/data"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
tmp <- tempfile("front-page-"); dir.create(tmp)
stamp <- format(Sys.Date())

# ---- 1. Proteome composition against optimal growth temperature -----------

organisms <- read.csv("data-raw/front-page/organisms.csv")

residues <- strsplit("ACDEFGHIKLMNPQRSTVWY", "")[[1]]
rows <- lapply(seq_len(nrow(organisms)), function(i) {
  id <- organisms$proteome[i]
  dest <- file.path(tmp, paste0(id, ".fasta.gz"))
  url <- paste0("https://rest.uniprot.org/uniprotkb/stream?query=proteome:",
                id, "&format=fasta&compressed=true")
  utils::download.file(url, dest, quiet = TRUE, mode = "wb")
  aa <- readAAStringSet(dest)
  counts <- colSums(alphabetFrequency(aa)[, residues, drop = FALSE])
  data.frame(organism = organisms$organism[i], topt_c = organisms$topt_c[i],
             proteome = id, proteins = length(aa),
             residue = residues, fraction = 100 * counts / sum(counts),
             row.names = NULL)
})
write.csv(do.call(rbind, rows), file.path(out, "proteome_composition.csv"), row.names = FALSE)

# ---- 2. Cumulative GC skew along the E. coli genome ------------------------

genome_url <- paste0("https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/005/845/",
                     "GCF_000005845.2_ASM584v2/GCF_000005845.2_ASM584v2_genomic.fna.gz")
genome_file <- file.path(tmp, "ecoli.fna.gz")
utils::download.file(genome_url, genome_file, quiet = TRUE, mode = "wb")
genome <- readDNAStringSet(genome_file)[[1]]

window <- 10000
starts <- seq(1, length(genome) - window, by = window)
counts <- letterFrequency(Views(genome, start = starts, width = window), c("G", "C"))
skew <- (counts[, "G"] - counts[, "C"]) / (counts[, "G"] + counts[, "C"])
write.csv(data.frame(position_bp = starts + window / 2, cumulative_skew = cumsum(skew)),
          file.path(out, "ecoli_gc_skew.csv"), row.names = FALSE)

# ---- 3. SARS-CoV-2 clades per month ---------------------------------------

meta_file <- file.path(tmp, "ncov_metadata.tsv.xz")
utils::download.file("https://data.nextstrain.org/files/ncov/open/global/metadata.tsv.xz",
                     meta_file, quiet = TRUE, mode = "wb")
meta <- read.delim(xzfile(meta_file), quote = "", colClasses = "character")
complete <- grepl("^\\d{4}-\\d{2}-\\d{2}$", meta$date)
message("Nextstrain build downloaded ", stamp, ": ", nrow(meta), " rows, ",
        sum(!complete), " without a complete date")
clean <- meta[complete & nzchar(meta$Nextstrain_clade), ]
monthly <- as.data.frame(table(month = substr(clean$date, 1, 7),
                               clade = clean$Nextstrain_clade),
                         stringsAsFactors = FALSE)
monthly <- monthly[monthly$Freq > 0, ]
names(monthly)[3] <- "sequences"
monthly$downloaded <- stamp
write.csv(monthly, file.path(out, "sars_clades_monthly.csv"), row.names = FALSE)

unlink(tmp, recursive = TRUE)
message("Derived tables written to ", out)
