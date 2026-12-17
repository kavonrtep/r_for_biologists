# Data dictionary

Both files are invented for teaching.

## raw/families.tsv

Tab-separated, with a header. One row per family: the self-pollinated progeny of one heterozygous parent.

| Column | Meaning |
|---|---|
| family_id | Family identifier, two characters, "01" to "12" |
| allele | T-DNA allele of the parent: ess1-1, ess1-2, ess1-3 |
| insertion | Where the T-DNA sits in the gene, from the insertion-site sequence |
| genotyped | Number of seedlings of the family genotyped by PCR |

## raw/pcr_scores.csv

Comma-separated, exported from a spreadsheet. Three description lines precede the header. One row per family and scoring of the gels, with these columns:

| Column | Meaning |
|---|---|
| family | Family identifier (the spreadsheet stored it as a number) |
| wt | Seedlings with the wild-type band only (homozygous wild type) |
| het | Seedlings with both bands (heterozygous) |
| hom | Seedlings with the T-DNA band only (homozygous mutant) |
| note | Free-text remarks |

A `-` means that the family was not scored. If a family appears more than once, the later row comes from a repeated PCR and replaces the earlier one. After the repeat, every genotyped seedling of a scored family has a call.
