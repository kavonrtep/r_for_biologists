# Data

Taken from the Bioconductor data package [airway](https://bioconductor.org/packages/airway/) 1.34.0 (Michael Love, LGPL), which holds the counts of the study below. The course kept the genes with at least 10 reads in total over the eight samples (22,369 of 63,677) and wrote three CSV files; the script is `data-raw/e1-rna-seq/make_airway_starter.R` in the course repository.

Himes BE, Jiang X, Wagner P, et al. (2014). RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine function in airway smooth muscle cells. *PLoS ONE* 9(6): e99625. [doi:10.1371/journal.pone.0099625](https://doi.org/10.1371/journal.pone.0099625). Licence CC BY 4.0. Raw data: GEO [GSE52778](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE52778).

| File | One row is | Columns |
|---|---|---|
| `counts.csv` | a gene | `gene_id` (Ensembl, GRCh37 annotation release 75), then one column of read counts per sample, named by its SRA run |
| `samples.csv` | a sample | `run` (SRA run ID, the column name in `counts.csv`), `cell_line` (the donor's cell line), `treatment` (`trt` with dexamethasone, `untrt` without) |
| `genes.csv` | a gene | `gene_id`, `symbol` (HGNC symbol as in Ensembl 75), `biotype`, `chromosome` |

Each donor's cells were split into a treated and an untreated culture, so the two samples of a cell line are paired.
