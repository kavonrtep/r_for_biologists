# Data

Simulated for the course by `data-raw/e2-phylogenetics/make_data.R` in the course repository. The *NTL* family and all gene names are invented; the species are real, and their relationships in the simulation follow the accepted species tree.

| File | Contents |
|---|---|
| `ntl_alignment.fasta` | 18 aligned coding sequences, 900 sites each, without gaps, in alphabetical order of their names |
| `ntl_genes.csv` | one row per gene model: `gene_model`, `species`, `group` (liverwort, lycophyte, monocot or eudicot), `root_log2fc` and `shoot_log2fc` (log2 fold change of expression after nitrate is added, in roots and in shoots) |

Gene names start with a two-letter species code: `At` *Arabidopsis thaliana*, `Sl` *Solanum lycopersicum* (tomato), `Vv` *Vitis vinifera* (grape), `Os` *Oryza sativa* (rice), `Zm` *Zea mays* (maize), `Sb` *Sorghum bicolor* (sorghum), `Sm` *Selaginella moellendorffii* (a lycophyte) and `Mp` *Marchantia polymorpha* (a liverwort). The numbers were given in the order the genes were described, not by their relationships.

The table comes from a different source than the alignment, and its names are gene models, not genes.
