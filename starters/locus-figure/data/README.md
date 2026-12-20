# Data

Simulated for the course by `data-raw/e3-genomic-visualization/make_data.R` in the course repository. The region is Chr5:20,000,001–20,080,000; the genes, their identifiers and every value are invented.

| File | Format | Contents |
|---|---|---|
| `genes.gff3` | GFF3: nine tab-separated columns, `#` lines are comments, **1-based** closed coordinates | `gene`, `mRNA` and `exon` features. The `attributes` column holds `ID=`, `Name=` (genes) and `Parent=` (an mRNA's gene, an exon's mRNA) |
| `atac_root.bedGraph`, `atac_leaf.bedGraph` | bedGraph: `chrom`, `start`, `end`, `value`, no header, **0-based** half-open | ATAC-seq signal (chromatin accessibility) in 50-bp bins, in counts per million |
| `rna_root.bedGraph`, `rna_leaf.bedGraph` | as above | RNA-seq coverage in 50-bp bins, in counts per million |
| `association.csv` | CSV | one row per variant: `variant`, `chrom`, `position` (1-based), `ref`, `alt`, `p_value` for association with root length |

The signal tracks are already normalised to counts per million, so root and leaf can be compared directly. Positions refer to TAIR10.
