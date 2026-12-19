# Front-page motivation figures

Eight figures for the "Why R?" gallery on the [home page](../../website/index.qmd):
a full-width strip the reader slides through, in the page itself. Every figure is drawn
in R from real data, so that the course's first claim is demonstrated rather than
asserted.

The gallery is a scroll-snap track with arrows and dots
(`../../website/assets/front/gallery.js`, styled in `../../website/course.css`). It
changes no URL, so the browser's back button still leaves the page the way the reader
arrived; without JavaScript the track still scrolls and every figure is reachable.

## How to rebuild them

```bash
Rscript data-raw/front-page/fetch_data.R    # needs network; refreshes data/
Rscript data-raw/front-page/make_figures.R  # offline; writes website/assets/front/
```

`fetch_data.R` downloads the public sources and writes three small derived tables into
`data/`, which are committed so the figures rebuild without network access. The figures
themselves are committed too, so the site builds without R.

## The figures

| File | What it shows | Data |
|---|---|---|
| `01-see-the-shape.png` | Four datasets with identical mean, spread, correlation and fitted line, and four different shapes | Anscombe's quartet, `datasets::anscombe` |
| `02-every-observation.png` | MYB36 molecules in 880 individual root cells, with the mean drawn over them | `starters/root-cells/` |
| `03-one-script-many-panels.png` | Each of the 20 amino acids against growth temperature, 20 panels from one `facet_wrap()` | UniProt proteomes |
| `04-proteome-temperature.png` | The IVYWREL fraction rising with growth temperature (r = 0.95 over 13 proteomes) | UniProt proteomes |
| `05-gc-skew.png` | Cumulative GC skew along the *E. coli* chromosome; its turning points fall on the origin (3.93 Mb) and terminus (1.55 Mb) of replication | NCBI GCF_000005845.2 |
| `06-single-cell.png` | 1,980 root cells on a UMAP, coloured by lineage and by MYB36 | `starters/root-cells/` |
| `07-clade-waves.png` | Monthly share of sequenced SARS-CoV-2 genomes by clade | Nextstrain open metadata |
| `08-variants-on-gene.png` | Two EMS variants in one gene: one in an intron, one truncating the protein | `data-raw/module-10/`, `starters/variant-annotation/` |

## Sources and terms

- **UniProt reference proteomes**, CC BY 4.0. The 13 organisms, their proteome
  identifiers and their optimal growth temperatures are in `organisms.csv`; the
  temperatures are rounded values from each strain's published description.
- ***E. coli* K-12 MG1655**, assembly GCF_000005845.2 from NCBI, public domain.
- **Nextstrain open global SARS-CoV-2 metadata**, CC BY 4.0, built from INSDC
  sequences. The file is rebuilt continuously, so `sars_clades_monthly.csv` records
  the download date; rerunning `fetch_data.R` changes the figure.
- **Root-tip single-cell data**: the course subset of Oliva and Lister (2025),
  [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065), CC BY 4.0.
- **Module 10 variants** are invented teaching data from this repository.

## Notes

- Colours follow the course style, with the Okabe-Ito palette for categories so the
  figures stay readable with the common forms of colour vision deficiency.
- `make_figures.R` checks what it draws: Anscombe's means, that monthly clade shares
  sum to 100%, and that the chosen gene really carries two variants. It prints the
  correlation and the skew turning points, so the numbers quoted in the slides and in
  this file can be confirmed on every rebuild.
- The figures are not rebuilt by `scripts/check_all.sh`: they change only when someone
  runs these scripts, which keeps the published site stable while the public data move.
