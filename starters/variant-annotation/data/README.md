# Data

**Simulated data.** None of these files holds a real sequence, a real gene or a real mutation. The chromosomes were drawn at random with a chosen GC content, the gene models were built from random codons, and the variants were planted at positions chosen to give a spread of consequences. The samples follow the story of the module 6 screen, but the coordinates are on this teaching assembly, not on a real genome, and nothing you find here is a result about a real organism. Do not edit these files.

How they were made: `data-raw/module-10/make_intervals.R` and `make_variants.R` in the course repository.

## genome.fa

Five FASTA records, `Chr1` to `Chr5`, 700,000 bp in total (160, 150, 140, 130 and 120 kb). This is the group's draft assembly, the one the reads were mapped to.

## annotation.gff3

GFF3, so **one-based and both ends included**. 197 genes, one transcript each, with `gene`, `mRNA`, `exon` and `CDS` rows. Every gene has two to four exons; the coding sequence starts with ATG, ends with a stop codon and has no stop codon inside it. Untranslated regions are part of the exons but not of the CDS, so an exonic variant is not always a coding one.

The ninth column holds `ID=` and `Parent=`. A transcript's ID is the gene's ID with `.1` on the end.

## calls.tsv

38 variant calls, one per row.

| Column | Meaning |
|---|---|
| `sample` | `col` (the unmutagenised parent) or `m01`, `m02`, `m03` (the mutants) |
| `chrom` | Chromosome, spelled as in `genome.fa` and `annotation.gff3` |
| `pos` | Position, one-based, on the plus strand |
| `ref` | The base in the assembly at that position |
| `alt` | The base seen in the sample |
| `qual` | Caller quality score |
| `depth` | Reads covering the position |

EMS causes G-to-A changes, which appear as `G>A` or, when the affected base is on the other strand, as `C>T`. Calls that are neither are not EMS damage: they are differences between the parent and the assembly, or mistakes.

## candidates.csv

The three genes the group wants a verdict on, with the note explaining why each was picked. One of them is a red herring.
