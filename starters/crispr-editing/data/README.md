# Data

## raw/amplicon_counts.csv

One row per sample and sequencing lane: `sample` (S01–S12), `lane` (`L1`, `L2`), `total_reads` (reads covering the target site) and `indel_reads` (of those, reads with an insertion or deletion overlapping the cut site), as reported by the counting pipeline.

## raw/samples.csv

One row per sample: `sample`, `guide` (`NT`: non-targeting control; `g1`, `g2`, `g3`: guides targeting *PDS3* exon 2), `transfection` (1–3, the independent transfection), `counted_with` (the counting pipeline and its version) and `note` (free text written during the experiment).

## How the experiment was done

Each sample is one independent transfection of protoplasts with Cas9 and one guide: three transfections per guide. The DNA of each sample was amplified once, and the library was sequenced on two lanes. The lanes are technical repeats of the same library: **the transfection is the replicate**. The non-targeting guide shows how many reads carry an indel without editing, from PCR and sequencing errors. The data are simulated for this course.
