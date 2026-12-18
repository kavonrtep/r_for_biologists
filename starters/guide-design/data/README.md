# Data

**Simulated sequences.** None of these files holds a real sequence: the bases were drawn at random with a chosen GC content, and the guide sites were planted in them. The gene name follows the story of module 7, but the sequence is not *PDS3* and the numbers you obtain are not results about *Arabidopsis*. Do not edit these files.

How they were made: `data-raw/module-09/make_sequences.R` in the course repository.

## pds3_locus.fa

One FASTA record, `PDS3_sim`, 3,000 bp. It holds one uninterrupted coding sequence with 800 bp before it and 1,000 bp after it. A real *PDS3* gene has 14 exons; a locus without introns keeps the reading-frame work in this assignment simple. Exon structure arrives in module 10.

## pds3_cds.csv

Where the coding sequence lies in that record: `locus`, `cds_start`, `cds_end`, `strand`. The coding sequence runs on the plus strand, begins with ATG and ends with a stop codon.

## background_genome.fa

Three records, `scaffold1` to `scaffold3`, 40,000 bp each: the rest of the genome, for off-target searching. It does not contain the locus itself. Some sites in it resemble a guide with one, two or three mismatches.

## guides_tested.csv

The three guides of the module 7 experiment, with the editing they produced there:

| Column | Meaning |
|---|---|
| `guide` | `g1`, `g2` or `g3` |
| `protospacer` | The 20 bases the guide RNA pairs with, written 5' to 3' on the strand the guide matches |
| `pam` | The three bases of the PAM that follow the protospacer on that strand |
| `editing_percent` | Reads with an insertion or deletion at the cut site in module 7, as a percentage |
| `gc_percent` | GC content of the protospacer |

All three sites are present in `pds3_locus.fa`.
