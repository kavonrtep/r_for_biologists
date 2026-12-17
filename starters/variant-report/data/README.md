# Data

## raw/calls.tsv

Tab-separated. One row per variant call: `sample` (code, written in lower case by the variant caller), `chrom` and `pos` (chromosome and position in the TAIR10 reference), `ref` and `alt` (reference and alternative base), `qual` (call quality, Phred scale) and `depth` (number of reads at the position).

## raw/samples.tsv

Tab-separated. One row per sample: `sample` (upper-case code), `line` (what was sequenced) and `status` (`sequenced`, or why there are no data).

Both tables are invented for teaching.
