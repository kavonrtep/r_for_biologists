# Data

**Simulated data.** None of these files holds a real genome. The sequence was drawn at random with a chosen GC content and then cut into pieces to imitate four assemblies of one genome. Nothing you find here is a result about a real organism. Do not edit these files.

How they were made: `data-raw/module-11/make_assemblies.R` in the course repository.

## The four assemblies

All four are assemblies of the same genome, which the group estimates by flow cytometry at about **200,000 bases**. Each file is FASTA, wrapped at 70 characters.

| File | How it was made |
|---|---|
| `raw/asm_hifi.fasta` | Accurate long reads, assembled into contigs. |
| `raw/asm_nanopore.fasta` | Noisier long reads, assembled into contigs. |
| `raw/asm_illumina.fasta` | Short reads, assembled into contigs. |
| `raw/asm_scaffolded.fasta` | The short-read contigs, ordered and oriented into scaffolds with mate-pair data. |

## What an N means, and where

Two different things are written with the letter `N`, and telling them apart is most of this assignment.

- A **gap** is a long run of `N` written by a scaffolder between two contigs it believes are neighbours. The run's length is an estimate of the distance; not one of those bases has been determined. Only `asm_scaffolded.fasta` has gaps.
- An **ambiguous base** is a single `N`, or a very short run, at a position the assembler could not call. It sits inside a contig and is part of it. The two long-read assemblies carry a scattering of these.

A record in a FASTA file is not the same thing as a contig. A scaffold is one record containing several contigs.
